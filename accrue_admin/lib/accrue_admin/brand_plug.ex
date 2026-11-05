defmodule AccrueAdmin.BrandPlug do
  @moduledoc false

  alias Accrue.Config

  import Plug.Conn

  @theme_cookie "accrue_theme"
  @allowed_themes ~w(light dark system)

  @spec theme_cookie_name() :: String.t()
  def theme_cookie_name, do: @theme_cookie

  @spec sanitize_theme(term()) :: String.t()
  def sanitize_theme(theme) when theme in @allowed_themes, do: theme
  def sanitize_theme(_theme), do: "system"

  @spec init(keyword()) :: keyword()
  def init(opts), do: opts

  @spec call(Plug.Conn.t(), keyword()) :: Plug.Conn.t()
  def call(conn, _opts) do
    theme_policy = Config.admin_branding(:theme)
    theme_forced? = theme_policy in [:light, :dark]

    theme =
      if theme_forced? do
        Atom.to_string(theme_policy)
      else
        conn
        |> fetch_cookies()
        |> Map.get(:cookies, %{})
        |> Map.get(@theme_cookie)
        |> sanitize_theme()
      end

    conn
    |> assign(:accrue_admin_theme, theme)
    |> assign(:accrue_admin_brand, build_brand(theme_forced?))
  end

  defp build_brand(theme_forced?) do
    branding = Config.admin_branding()
    accent_hex = branding[:accent_color] || "#5D79F6"

    %{
      profile: Keyword.get(branding, :profile),
      app_name: present_or(branding[:app_name], "Billing"),
      logo_url: present_or_nil(branding[:logo_url]),
      accent_hex: accent_hex,
      accent_contrast_hex: pick_contrast(accent_hex),
      accent_strong_contrast_hex: pick_contrast(accent_strong_hex(accent_hex)),
      accent_color_explicit?: Keyword.get(branding, :accent_color_explicit?, false),
      logo_url_explicit?: Keyword.get(branding, :logo_url_explicit?, false),
      theme_forced?: theme_forced?
    }
  end

  defp present_or_nil(value) when value in [nil, ""], do: nil
  defp present_or_nil(value), do: value

  defp present_or(value, fallback) when value in [nil, ""], do: fallback
  defp present_or(value, _fallback), do: value

  defp pick_contrast(hex) do
    dark_ratio = contrast_ratio("#111418", hex)
    light_ratio = contrast_ratio("#FFFFFF", hex)

    if dark_ratio >= light_ratio, do: "#111418", else: "#FFFFFF"
  end

  defp accent_strong_hex(hex) do
    [red, green, blue] =
      hex
      |> String.trim_leading("#")
      |> expand_hex()
      |> String.codepoints()
      |> Enum.chunk_every(2)
      |> Enum.map(fn [high, low] ->
        <<value::8>> = Base.decode16!(high <> low, case: :mixed)
        value
      end)

    [red, green, blue]
    |> Enum.zip([10, 22, 64])
    |> Enum.map_join(fn {channel, navy_channel} ->
      channel
      |> Kernel.*(0.7)
      |> Kernel.+(navy_channel * 0.3)
      |> round()
      |> Integer.to_string(16)
      |> String.pad_leading(2, "0")
    end)
    |> String.upcase()
    |> then(&("#" <> &1))
  end

  defp contrast_ratio(foreground, background) do
    lighter = max(relative_luminance(foreground), relative_luminance(background))
    darker = min(relative_luminance(foreground), relative_luminance(background))
    (lighter + 0.05) / (darker + 0.05)
  end

  defp relative_luminance("#" <> hex) do
    [r, g, b] =
      hex
      |> expand_hex()
      |> String.codepoints()
      |> Enum.chunk_every(2)
      |> Enum.map(fn [high, low] ->
        <<value::8>> = Base.decode16!(high <> low, case: :mixed)
        channel_luminance(value / 255)
      end)

    0.2126 * r + 0.7152 * g + 0.0722 * b
  end

  defp expand_hex(hex) when byte_size(hex) == 3 do
    hex
    |> String.codepoints()
    |> Enum.map_join(&(&1 <> &1))
  end

  defp expand_hex(hex), do: String.slice(hex, 0, 6)

  defp channel_luminance(channel) when channel <= 0.03928, do: channel / 12.92
  defp channel_luminance(channel), do: :math.pow((channel + 0.055) / 1.055, 2.4)
end
