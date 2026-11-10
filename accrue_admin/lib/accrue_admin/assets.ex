defmodule AccrueAdmin.Assets do
  @moduledoc """
  Serves the committed admin CSS and JS bundles from package-owned routes.
  """

  @behaviour Plug

  import Plug.Conn

  @brand_file Application.app_dir(:accrue, "priv/static/brand.css")
  @css_file Application.app_dir(:accrue_admin, "priv/static/accrue_admin.css")
  @js_file Application.app_dir(:accrue_admin, "priv/static/accrue_admin.js")
  @font_sans_file Application.app_dir(:accrue_admin, "priv/static/fonts/geist-sans-vf.woff2")
  @font_mono_file Application.app_dir(:accrue_admin, "priv/static/fonts/geist-mono-vf.woff2")
  @profile_symbol_32_light_file Application.app_dir(
                                  :accrue_admin,
                                  "priv/static/brand/accrue-symbol-32-light.svg"
                                )
  @profile_symbol_32_dark_file Application.app_dir(
                                 :accrue_admin,
                                 "priv/static/brand/accrue-symbol-32-dark.svg"
                               )
  @profile_lockup_light_file Application.app_dir(
                               :accrue_admin,
                               "priv/static/brand/accrue-lockup-light.svg"
                             )
  @profile_lockup_dark_file Application.app_dir(
                              :accrue_admin,
                              "priv/static/brand/accrue-lockup-dark.svg"
                            )
  @profile_font_public_sans_file Application.app_dir(
                                   :accrue_admin,
                                   "priv/static/fonts/PublicSans-normal-400-700.woff2"
                                 )
  @profile_font_besley_file Application.app_dir(
                              :accrue_admin,
                              "priv/static/fonts/Besley-normal-400-900.woff2"
                            )
  @profile_font_plex_mono_file Application.app_dir(
                                 :accrue_admin,
                                 "priv/static/fonts/IBMPlexMono-normal-400.woff2"
                               )

  @storybook_css_file Application.app_dir(:accrue_admin, "priv/static/storybook.css")
  @storybook_js_file Application.app_dir(:accrue_admin, "priv/static/storybook.js")

  @external_resource @brand_file
  @external_resource @css_file
  @external_resource @js_file
  @external_resource @font_sans_file
  @external_resource @font_mono_file
  @external_resource @profile_symbol_32_light_file
  @external_resource @profile_symbol_32_dark_file
  @external_resource @profile_lockup_light_file
  @external_resource @profile_lockup_dark_file
  @external_resource @profile_font_public_sans_file
  @external_resource @profile_font_besley_file
  @external_resource @profile_font_plex_mono_file
  @external_resource @storybook_css_file
  @external_resource @storybook_js_file

  @brand_body File.read!(@brand_file)
  @css_body File.read!(@css_file)
  @js_body File.read!(@js_file)
  @font_sans_body File.read!(@font_sans_file)
  @font_mono_body File.read!(@font_mono_file)
  @profile_asset_specs [
    %{
      kind: :profile_symbol_32_light,
      filename: "accrue-symbol-32-light.svg",
      package_path: "priv/static/brand/accrue-symbol-32-light.svg",
      content_type: "image/svg+xml"
    },
    %{
      kind: :profile_symbol_32_dark,
      filename: "accrue-symbol-32-dark.svg",
      package_path: "priv/static/brand/accrue-symbol-32-dark.svg",
      content_type: "image/svg+xml"
    },
    %{
      kind: :profile_lockup_light,
      filename: "accrue-lockup-light.svg",
      package_path: "priv/static/brand/accrue-lockup-light.svg",
      content_type: "image/svg+xml"
    },
    %{
      kind: :profile_lockup_dark,
      filename: "accrue-lockup-dark.svg",
      package_path: "priv/static/brand/accrue-lockup-dark.svg",
      content_type: "image/svg+xml"
    },
    %{
      kind: :profile_font_public_sans,
      filename: "PublicSans-normal-400-700.woff2",
      package_path: "priv/static/fonts/PublicSans-normal-400-700.woff2",
      content_type: "font/woff2"
    },
    %{
      kind: :profile_font_besley,
      filename: "Besley-normal-400-900.woff2",
      package_path: "priv/static/fonts/Besley-normal-400-900.woff2",
      content_type: "font/woff2"
    },
    %{
      kind: :profile_font_plex_mono,
      filename: "IBMPlexMono-normal-400.woff2",
      package_path: "priv/static/fonts/IBMPlexMono-normal-400.woff2",
      content_type: "font/woff2"
    }
  ]

  @profile_assets Enum.map(@profile_asset_specs, fn spec ->
                    body = File.read!(Application.app_dir(:accrue_admin, spec.package_path))
                    hash = :md5 |> :crypto.hash(body) |> Base.encode16(case: :lower)
                    Map.merge(spec, %{body: body, hash: hash})
                  end)

  @profile_asset_kinds Enum.map(@profile_assets, & &1.kind)
  @asset_kinds [
                 :brand,
                 :css,
                 :js,
                 :font_sans,
                 :font_mono,
                 :storybook_css,
                 :storybook_js
               ] ++ @profile_asset_kinds

  @storybook_css_body File.read!(@storybook_css_file)
  @storybook_js_body File.read!(@storybook_js_file)

  @brand_hash :md5 |> :crypto.hash(@brand_body) |> Base.encode16(case: :lower)
  @css_hash :md5 |> :crypto.hash(@css_body) |> Base.encode16(case: :lower)
  @js_hash :md5 |> :crypto.hash(@js_body) |> Base.encode16(case: :lower)
  @font_sans_hash :md5 |> :crypto.hash(@font_sans_body) |> Base.encode16(case: :lower)
  @font_mono_hash :md5 |> :crypto.hash(@font_mono_body) |> Base.encode16(case: :lower)
  @storybook_css_hash :md5 |> :crypto.hash(@storybook_css_body) |> Base.encode16(case: :lower)
  @storybook_js_hash :md5 |> :crypto.hash(@storybook_js_body) |> Base.encode16(case: :lower)

  # Variable WOFF2 faces (Geist Sans/Mono, OFL). Referenced via a relative `url()`
  # from the admin stylesheet, so they resolve to `<mount>/assets/geist-*.woff2`
  # regardless of host mount path — no runtime mount-path threading required.
  @type kind ::
          :brand
          | :css
          | :js
          | :font_sans
          | :font_mono
          | :storybook_css
          | :storybook_js
          | :profile_symbol_32_light
          | :profile_symbol_32_dark
          | :profile_lockup_light
          | :profile_lockup_dark
          | :profile_font_public_sans
          | :profile_font_besley
          | :profile_font_plex_mono

  @spec init(kind()) :: kind()
  def init(kind) when kind in @asset_kinds, do: kind

  @spec call(Plug.Conn.t(), kind()) :: Plug.Conn.t()
  def call(conn, kind) when kind in @asset_kinds do
    {body, content_type, etag} = asset(kind)

    conn
    |> put_resp_header("cache-control", "public, max-age=31536000, immutable")
    |> put_resp_header("etag", ~s("#{etag}"))
    |> put_resp_content_type(content_type)
    |> send_resp(200, body)
  end

  @spec css_hash() :: String.t()
  def css_hash, do: @css_hash

  @spec js_hash() :: String.t()
  def js_hash, do: @js_hash

  @spec brand_hash() :: String.t()
  def brand_hash, do: @brand_hash

  @spec storybook_css_hash() :: String.t()
  def storybook_css_hash, do: @storybook_css_hash

  @spec storybook_js_hash() :: String.t()
  def storybook_js_hash, do: @storybook_js_hash

  @spec hashed_path(kind()) :: String.t()
  def hashed_path(kind), do: hashed_path(kind, "")

  @spec hashed_path(kind(), String.t()) :: String.t()
  def hashed_path(kind, mount_path) when kind in [:brand, :css, :js] and is_binary(mount_path) do
    normalized_mount = normalize_mount_path(mount_path)
    mount_prefix = if normalized_mount == "/", do: "", else: normalized_mount

    suffix =
      case kind do
        :brand -> "brand-#{@brand_hash}"
        :css -> "css-#{@css_hash}"
        :js -> "js-#{@js_hash}"
      end

    mount_prefix <> "/assets/" <> suffix
  end

  def hashed_path(kind, mount_path) when kind in @profile_asset_kinds and is_binary(mount_path) do
    asset = Enum.find(@profile_assets, &(&1.kind == kind))
    normalized_mount = normalize_mount_path(mount_path)
    mount_prefix = if normalized_mount == "/", do: "", else: normalized_mount

    mount_prefix <> "/assets/" <> asset.filename <> "?v=" <> asset.hash
  end

  def hashed_path(kind, mount_path)
      when kind in [:storybook_css, :storybook_js] and is_binary(mount_path) do
    normalized = normalize_mount_path(mount_path)
    mount_prefix = if normalized == "/", do: "", else: normalized

    suffix =
      case kind do
        :storybook_css -> "storybook-css-#{@storybook_css_hash}"
        :storybook_js -> "storybook-js-#{@storybook_js_hash}"
      end

    mount_prefix <> "/assets/" <> suffix
  end

  @spec normalize_mount_path(String.t()) :: String.t()
  def normalize_mount_path(path) when is_binary(path) do
    path
    |> String.trim()
    |> case do
      "" -> "/"
      "/" -> "/"
      value -> "/" <> String.trim_leading(value, "/")
    end
    |> String.trim_trailing("/")
    |> case do
      "" -> "/"
      value -> value
    end
  end

  @spec asset(kind()) :: {binary(), binary(), String.t()}
  def asset(:brand), do: {@brand_body, "text/css", @brand_hash}
  def asset(:css), do: {@css_body, "text/css", @css_hash}
  def asset(:js), do: {@js_body, "application/javascript", @js_hash}
  def asset(:font_sans), do: {@font_sans_body, "font/woff2", @font_sans_hash}
  def asset(:font_mono), do: {@font_mono_body, "font/woff2", @font_mono_hash}
  def asset(:storybook_css), do: {@storybook_css_body, "text/css", @storybook_css_hash}
  def asset(:storybook_js), do: {@storybook_js_body, "application/javascript", @storybook_js_hash}

  def asset(kind) when kind in @profile_asset_kinds do
    asset = Enum.find(@profile_assets, &(&1.kind == kind))
    {asset.body, asset.content_type, asset.hash}
  end

  @spec profile_assets() :: [map()]
  def profile_assets do
    Enum.map(@profile_assets, &Map.delete(&1, :body))
  end
end
