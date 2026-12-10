defmodule AccrueAdmin.Layouts do
  @moduledoc """
  Root layout for mounted admin LiveViews.
  """

  use Phoenix.Component

  attr(:inner_content, :any, required: true)
  attr(:page_title, :string, default: "Billing")

  attr(:brand, :map,
    default: %{
      app_name: "Billing",
      logo_url: nil,
      accent_hex: "#5D79F6",
      accent_contrast_hex: "#FFFFFF",
      theme_forced?: false
    }
  )

  attr(:theme, :string, default: "system")
  attr(:csp_nonce, :string, default: nil)
  attr(:brand_css_path, :string, default: nil)
  attr(:assets_css_path, :string, default: nil)
  attr(:assets_js_path, :string, default: nil)

  def root(assigns) do
    profile_marks? =
      assigns.brand[:profile] == :accrue and is_binary(assigns.brand[:profile_mark_light_path]) and
        is_binary(assigns.brand[:profile_mark_dark_path])

    assigns =
      assign(assigns,
        profile_marks?: profile_marks?,
        anti_fouc_script:
          anti_fouc_script(
            if(Map.get(assigns.brand, :theme_forced?, false), do: assigns.theme, else: nil)
          ),
        runtime_theme_style: runtime_theme_style(assigns.brand)
      )

    ~H"""
    <!DOCTYPE html>
    <html
      lang="en"
      class="accrue-admin"
      data-theme={@theme}
      data-admin-profile={@brand[:profile]}
    >
      <head>
        <meta charset="utf-8" />
        <meta name="csrf-token" content={Plug.CSRFProtection.get_csrf_token()} />
        <link
          :if={@profile_marks?}
          id="accrue-admin-profile-favicon-light"
          rel="icon"
          type="image/svg+xml"
          href={@brand.profile_mark_light_path}
          media={profile_favicon_media(:light, @theme)}
          data-admin-profile-favicon="light"
          data-system-media="(prefers-color-scheme: light)"
        />
        <link
          :if={@profile_marks?}
          id="accrue-admin-profile-favicon-dark"
          rel="icon"
          type="image/svg+xml"
          href={@brand.profile_mark_dark_path}
          media={profile_favicon_media(:dark, @theme)}
          data-admin-profile-favicon="dark"
          data-system-media="(prefers-color-scheme: dark)"
        />
        <link :if={!@profile_marks?} rel="icon" href={favicon_data_uri()} type="image/svg+xml" />
        <script nonce={@csp_nonce}><%= Phoenix.HTML.raw(@anti_fouc_script) %></script>
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title><%= @page_title %></title>
        <link :if={@brand_css_path} rel="stylesheet" href={@brand_css_path} />
        <link :if={@assets_css_path} rel="stylesheet" href={@assets_css_path} />
      </head>
      <body class="accrue-admin-shell">
        <%= @inner_content %>
        <div id="ax-overlay-root"></div>
        <style nonce={@csp_nonce}><%= Phoenix.HTML.raw(@runtime_theme_style) %></style>
        <script :if={@assets_js_path} defer src={@assets_js_path}></script>
      </body>
    </html>
    """
  end

  @spec anti_fouc_script() :: String.t()
  def anti_fouc_script, do: anti_fouc_script(nil)

  @spec anti_fouc_script(String.t() | nil) :: String.t()
  def anti_fouc_script(forced_theme) do
    forced_theme_json =
      Jason.encode!(if(forced_theme in ["light", "dark"], do: forced_theme, else: nil))

    """
    (() => {
      const key = "accrue_theme";
      const forcedTheme = #{forced_theme_json};
      const allowed = new Set(["light", "dark", "system"]);
      const safeDecodeTheme = (value) => {
        try {
          return decodeURIComponent(value);
        } catch (_error) {
          return null;
        }
      };
      const fromCookie = document.cookie.split("; ").find((chunk) => chunk.startsWith(`${key}=`));
      const cookieValue = fromCookie ? safeDecodeTheme(fromCookie.split("=").slice(1).join("=")) : null;
      const storedValue = window.localStorage.getItem(key);
      const theme = allowed.has(forcedTheme) ? forcedTheme : allowed.has(cookieValue) ? cookieValue : allowed.has(storedValue) ? storedValue : "system";
      document.documentElement.dataset.theme = theme;
      if (!allowed.has(forcedTheme)) window.localStorage.setItem(key, theme);
      const profileFavicons = typeof document.querySelectorAll === "function"
        ? document.querySelectorAll("link[data-admin-profile-favicon]")
        : [];
      const syncProfileFavicons = (activeTheme) => {
        profileFavicons.forEach((favicon) => {
          favicon.media = activeTheme === "system"
            ? favicon.dataset.systemMedia
            : favicon.dataset.adminProfileFavicon === activeTheme ? "all" : "not all";
        });
      };
      syncProfileFavicons(theme);
      if (profileFavicons.length > 0 && typeof MutationObserver === "function") {
        const themeObserver = new MutationObserver(() => {
          syncProfileFavicons(document.documentElement.dataset.theme);
        });
        themeObserver.observe(document.documentElement, { attributes: true, attributeFilter: ["data-theme"] });
      }
    })();
    """
  end

  # Inline SVG favicon: the Accrue brand mark (ascending stepped bars, moss accent
  # bar) on the brand ink square for small-size legibility. Mirrors
  # brandbook/logo/favicon.svg. Inlined as a data URI (CSP `img-src` allows
  # `data:`) so no extra route or static file is needed.
  @favicon_svg ~s(<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40"><rect width="40" height="40" rx="8" fill="#111418"/><path fill="#FAFBFC" d="M4 31h7v6H4Zm7-7h7v13h-7Zm7-7h7v20h-7Zm7-7h7v27h-7Z"/><path fill="#5E9E84" d="M25 10h7v27h-7Z"/></svg>)
  @favicon_data_uri "data:image/svg+xml;base64," <> Base.encode64(@favicon_svg)

  @spec favicon_data_uri() :: String.t()
  def favicon_data_uri, do: @favicon_data_uri

  defp profile_favicon_media(:light, "light"), do: "all"
  defp profile_favicon_media(:light, "dark"), do: "not all"
  defp profile_favicon_media(:dark, "light"), do: "not all"
  defp profile_favicon_media(:dark, "dark"), do: "all"
  defp profile_favicon_media(:light, _theme), do: "(prefers-color-scheme: light)"
  defp profile_favicon_media(:dark, _theme), do: "(prefers-color-scheme: dark)"

  defp runtime_theme_style(brand) do
    profile_selected? = brand[:profile] == :accrue
    accent_color_explicit? = brand[:accent_color_explicit?] == true

    accent_strong_contrast_hex =
      if profile_selected?,
        do: brand[:accent_contrast_hex],
        else: brand[:accent_strong_contrast_hex] || brand[:accent_contrast_hex] || "#FFFFFF"

    if profile_selected? and not accent_color_explicit? do
      ""
    else
      selector =
        if profile_selected? do
          ~s(html.accrue-admin[data-admin-profile="accrue"])
        else
          "html.accrue-admin"
        end

      """
      #{selector} {
        --ax-accent: #{brand[:accent_hex] || "#5D79F6"};
        --ax-accent-contrast: #{brand[:accent_contrast_hex] || "#FFFFFF"};
        --ax-accent-strong-contrast: #{accent_strong_contrast_hex};
      }
      """
    end
  end
end
