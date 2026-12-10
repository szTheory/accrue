defmodule AccrueAdmin.Router do
  @moduledoc """
  Router helpers for mounting the `:accrue_admin` package into a host app.
  """

  import Phoenix.LiveView.Router
  import Plug.Conn, only: [get_session: 2]

  @default_on_mount [
    {AccrueAdmin.AuthHook, :ensure_admin}
  ]
  @default_session_keys []
  @owner_scope_session_keys AccrueAdmin.OwnerScope.session_keys()

  @doc """
  Mounts the admin package at `path`.

  ## Options

    * `:session_keys` - explicit host session keys to thread into the admin
      LiveView session
    * `:on_mount` - additional LiveView `on_mount` hooks
    * `:csp_nonce_assign_key` - reserved for later CSP hardening plans
    * `:allow_live_reload` - compile-time gate for dev-only admin routes
  """
  defmacro accrue_admin(path, opts \\ []) do
    opts = Macro.expand_literals(opts, __CALLER__)
    validated = validate_opts!(path, opts)
    mount_path = validated[:mount_path]
    session_keys = validated[:session_keys]
    on_mount = validated[:on_mount]
    dev_routes? = validated[:allow_live_reload]

    profile_asset_routes =
      for %{filename: filename, kind: kind} <- AccrueAdmin.Assets.profile_assets() do
        quote do
          get(unquote("/assets/" <> filename), AccrueAdmin.Assets, unquote(kind))
        end
      end

    quote do
      import Phoenix.LiveView.Router, only: [fetch_live_flash: 2]

      pipeline :accrue_admin_browser do
        plug(:fetch_session)
        plug(:fetch_live_flash)
        plug(:protect_from_forgery)
        plug(AccrueAdmin.CSPPlug)
        plug(AccrueAdmin.BrandPlug)
      end

      scope unquote(mount_path), as: :accrue_admin do
        get("/assets/brand-#{AccrueAdmin.Assets.brand_hash()}", AccrueAdmin.Assets, :brand)
        get("/assets/css-#{AccrueAdmin.Assets.css_hash()}", AccrueAdmin.Assets, :css)
        get("/assets/js-#{AccrueAdmin.Assets.js_hash()}", AccrueAdmin.Assets, :js)
        # Self-hosted Geist variable faces. Fixed filenames (content is stable) so the
        # admin stylesheet can reference them with a relative `url()` that resolves to
        # `<mount>/assets/geist-*.woff2` under any host mount path.
        get("/assets/geist-sans-vf.woff2", AccrueAdmin.Assets, :font_sans)
        get("/assets/geist-mono-vf.woff2", AccrueAdmin.Assets, :font_mono)
        unquote_splicing(profile_asset_routes)

        pipe_through(:accrue_admin_browser)

        # Redirect /charges → /payments for bookmark preservation (IA-06).
        # Must be outside the live_session block so Phoenix controller routing applies.
        get("/charges", AccrueAdmin.RedirectController, :charges_index)
        get("/charges/:id", AccrueAdmin.RedirectController, :charges_show)

        live_session :accrue_admin,
          root_layout: {AccrueAdmin.Layouts, :root},
          on_mount: unquote(on_mount),
          session:
            {AccrueAdmin.Router, :__session__, [unquote(session_keys), unquote(mount_path)]} do
          live("/", AccrueAdmin.Live.DashboardLive, :index)
          live("/customers", AccrueAdmin.Live.CustomersLive, :index)
          live("/customers/:id", AccrueAdmin.Live.CustomerLive, :show)
          live("/subscriptions", AccrueAdmin.Live.SubscriptionsLive, :index)
          live("/subscriptions/:id", AccrueAdmin.Live.SubscriptionLive, :show)
          live("/invoices", AccrueAdmin.Live.InvoicesLive, :index)
          live("/invoices/:id", AccrueAdmin.Live.InvoiceLive, :show)
          live("/payments", AccrueAdmin.Live.ChargesLive, :index)
          live("/payments/:id", AccrueAdmin.Live.ChargeLive, :show)
          live("/coupons", AccrueAdmin.Live.CouponsLive, :index)
          live("/coupons/:id", AccrueAdmin.Live.CouponLive, :show)
          live("/promotion-codes", AccrueAdmin.Live.PromotionCodesLive, :index)
          live("/promotion-codes/:id", AccrueAdmin.Live.PromotionCodeLive, :show)
          live("/connect", AccrueAdmin.Live.ConnectAccountsLive, :index)
          live("/connect/:id", AccrueAdmin.Live.ConnectAccountLive, :show)
          live("/events", AccrueAdmin.Live.EventsLive, :index)
          live("/events/:id", AccrueAdmin.Live.EventLive, :show)
          live("/webhooks", AccrueAdmin.Live.WebhooksLive, :index)
          live("/webhooks/:id", AccrueAdmin.Live.WebhookLive, :show)

          scope "/analytics", AccrueAdmin.Live.Analytics do
            live("/recovery", RecoveryLive, :index)
            live("/recovery/subscriptions/:id", CampaignLive, :show)
          end

          if unquote(dev_routes?) do
            live("/dev/clock", AccrueAdmin.Dev.ClockLive, :index)
            live("/dev/email-preview", AccrueAdmin.Dev.EmailPreviewLive, :index)
            live("/dev/webhook-fixtures", AccrueAdmin.Dev.WebhookFixtureLive, :index)
            live("/dev/components", AccrueAdmin.Dev.ComponentKitchenLive, :index)
            live("/dev/fake-inspect", AccrueAdmin.Dev.FakeInspectLive, :index)
          end
        end
      end
    end
    |> wrap_with_mailglass_dev_routes(dev_routes?, mount_path)
    |> wrap_with_storybook_dev_routes(dev_routes?, mount_path)
  end

  # Mailglass dev-preview dashboard (MG-02 / Phase 88).
  #
  # Mounted as a SIBLING scope (not nested in the :accrue_admin live_session)
  # because mailglass_admin_routes/2 emits its own live_session internally and
  # Phoenix forbids nested live_session blocks.
  #
  # Emitted at MACRO-EXPANSION time only when dev_routes? is true. The
  # `import MailglassAdmin.Router` directive cannot live inside an `if false do`
  # branch because import runs at compile time regardless of the wrapping
  # condition — and `mailglass_admin` is `only: [:dev, :test]` in
  # `accrue_admin/mix.exs`, so it's not available in host :prod compiles.
  defp wrap_with_mailglass_dev_routes(base_ast, true, mount_path) do
    dev_ast =
      quote bind_quoted: [mount_path: mount_path] do
        scope mount_path do
          pipe_through(:accrue_admin_browser)
          import Phoenix.LiveView.Router
          import MailglassAdmin.Router
          mailglass_admin_routes("/dev/mail")
        end
      end

    quote do
      unquote(base_ast)
      unquote(dev_ast)
    end
  end

  defp wrap_with_mailglass_dev_routes(base_ast, _dev_routes?, _mount_path), do: base_ast

  # PhoenixStorybook dev dashboard (STY-01 / Phase 193).
  #
  # Mounted as a SIBLING scope (same pattern as Mailglass above).
  #
  # MANDATORY Code.ensure_loaded? guard inside the true-branch quote block:
  # Unlike Mailglass (which relies on its dep being :only [:dev, :test] to prevent
  # runtime exposure), PhoenixStorybook's `live_storybook/2` macro is injected via
  # `import PhoenixStorybook.Router` which runs at compile time. If a host app does
  # NOT have phoenix_storybook in its deps at all (e.g. the accrue_host example),
  # the import would fail to resolve and `live_storybook` would be an undefined
  # function. Code.ensure_loaded? provides a second compile-time guard that skips
  # the entire block when PhoenixStorybook.Router is not available — ensuring host
  # apps without the dep compile cleanly in both dev and prod. (T-193-07 mitigation)
  defp wrap_with_storybook_dev_routes(base_ast, true, mount_path) do
    storybook_route_path = String.trim_trailing(mount_path, "/") <> "/dev/storybook"

    if Code.ensure_loaded?(PhoenixStorybook.Router) do
      storybook_profile_asset_routes =
        for %{filename: filename, kind: kind} <- AccrueAdmin.Assets.profile_assets() do
          quote do
            get(unquote("/dev/storybook/assets/" <> filename), AccrueAdmin.Assets, unquote(kind))
          end
        end

      dev_ast =
        quote do
          # PhoenixStorybook's own iframe loads these assets from its default
          # root path. Keep them in the same dev-only route block as the book.
          import PhoenixStorybook.Router
          unquote_splicing(storybook_profile_asset_routes)
          storybook_assets()

          # AccrueAdmin.Dev.Storybook configures absolute css_path/js_path values
          # under /dev/storybook, so these committed bundle routes live beside the
          # Storybook root route and stay behind allow_live_reload.
          get(
            "/dev/storybook/assets/storybook-css-#{AccrueAdmin.Assets.storybook_css_hash()}",
            AccrueAdmin.Assets,
            :storybook_css
          )

          get(
            "/dev/storybook/assets/storybook-js-#{AccrueAdmin.Assets.storybook_js_hash()}",
            AccrueAdmin.Assets,
            :storybook_js
          )

          get("/dev/storybook/assets/geist-sans-vf.woff2", AccrueAdmin.Assets, :font_sans)
          get("/dev/storybook/assets/geist-mono-vf.woff2", AccrueAdmin.Assets, :font_mono)

          # PhoenixStorybook builds every sidebar and in-page navigation link from
          # the path passed to live_storybook/2. Pass the complete mounted path at
          # the root scope so those links retain a configurable Admin mount prefix.
          scope "/" do
            pipe_through(:accrue_admin_browser)
            import PhoenixStorybook.Router

            get(
              unquote(storybook_route_path <> "/components/payment_overview"),
              AccrueAdmin.RedirectController,
              :legacy_payment_patterns
            )

            get(
              unquote(storybook_route_path <> "/components/subscription_detail"),
              AccrueAdmin.RedirectController,
              :legacy_subscription_detail_pattern
            )

            get(
              unquote(storybook_route_path <> "/groups/payments/refund_review"),
              AccrueAdmin.RedirectController,
              :legacy_refund_review_pattern
            )

            live_storybook(unquote(storybook_route_path),
              backend_module: AccrueAdmin.Dev.Storybook,
              csp_nonce_assign_key: :accrue_admin_csp_nonce
            )
          end

          unquote(
            if mount_path == "/" do
              quote do
                :ok
              end
            else
              quote do
                # Preserve older root-relative Storybook links by redirecting them
                # to the configured Admin mount. Keep this after the explicit asset
                # routes above so Storybook bundles continue to be served normally.
                scope "/", private: %{accrue_admin_mount_path: unquote(mount_path)} do
                  get("/dev/storybook", AccrueAdmin.RedirectController, :legacy_storybook_root)

                  get("/dev/storybook/*path", AccrueAdmin.RedirectController, :legacy_storybook)
                end
              end
            end
          )
        end

      quote do
        unquote(base_ast)
        unquote(dev_ast)
      end
    else
      base_ast
    end
  end

  defp wrap_with_storybook_dev_routes(base_ast, _dev_routes?, _mount_path), do: base_ast

  @spec __session__(Plug.Conn.t(), [atom() | String.t()], String.t()) :: map()
  def __session__(conn, session_keys, mount_path)
      when is_list(session_keys) and is_binary(mount_path) do
    threaded_keys = Enum.uniq(session_keys ++ @owner_scope_session_keys)
    brand = profile_brand_paths(conn.assigns[:accrue_admin_brand], mount_path)

    host_session =
      Map.new(threaded_keys, fn key ->
        string_key = to_string(key)
        {string_key, get_session(conn, key)}
      end)

    Map.merge(host_session, %{
      "accrue_admin" => %{
        "brand_css_path" => AccrueAdmin.Assets.hashed_path(:brand, mount_path),
        "assets_css_path" => AccrueAdmin.Assets.hashed_path(:css, mount_path),
        "assets_js_path" => AccrueAdmin.Assets.hashed_path(:js, mount_path),
        "mount_path" => AccrueAdmin.Assets.normalize_mount_path(mount_path),
        "brand" => brand,
        "theme" => conn.assigns[:accrue_admin_theme] || "system",
        "csp_nonce" => conn.assigns[:accrue_admin_csp_nonce]
      }
    })
  end

  defp profile_brand_paths(%{profile: :accrue} = brand, mount_path) do
    Map.merge(brand, %{
      profile_mark_light_path:
        AccrueAdmin.Assets.hashed_path(:profile_symbol_32_light, mount_path),
      profile_mark_dark_path: AccrueAdmin.Assets.hashed_path(:profile_symbol_32_dark, mount_path),
      profile_lockup_light_path:
        AccrueAdmin.Assets.hashed_path(:profile_lockup_light, mount_path),
      profile_lockup_dark_path: AccrueAdmin.Assets.hashed_path(:profile_lockup_dark, mount_path)
    })
  end

  defp profile_brand_paths(brand, _mount_path), do: brand

  @spec assets_path(:css | :js, String.t()) :: String.t()
  def assets_path(kind, mount_path) when kind in [:css, :js] and is_binary(mount_path) do
    AccrueAdmin.Assets.hashed_path(kind, mount_path)
  end

  defp validate_opts!(path, opts) when is_binary(path) and is_list(opts) do
    normalized_path = AccrueAdmin.Assets.normalize_mount_path(path)
    session_keys = Keyword.get(opts, :session_keys, @default_session_keys)
    extra_hooks = Keyword.get(opts, :on_mount, [])

    unless is_list(session_keys) and Enum.all?(session_keys, &(is_atom(&1) or is_binary(&1))) do
      raise ArgumentError, ":session_keys must be a list of atoms or strings"
    end

    unless valid_on_mount?(extra_hooks) do
      raise ArgumentError,
            ":on_mount must be a hook or list of hooks accepted by Phoenix.LiveView"
    end

    if Keyword.has_key?(opts, :csp_nonce_assign_key) and not is_atom(opts[:csp_nonce_assign_key]) do
      raise ArgumentError, ":csp_nonce_assign_key must be an atom when provided"
    end

    allow_live_reload =
      case Keyword.get(opts, :allow_live_reload, Mix.env() != :prod) do
        value when is_boolean(value) -> value
        _ -> raise ArgumentError, ":allow_live_reload must be a boolean"
      end

    [
      mount_path: normalized_path,
      session_keys: session_keys,
      on_mount: List.wrap(extra_hooks) ++ @default_on_mount,
      allow_live_reload: allow_live_reload
    ]
  end

  defp validate_opts!(path, _opts) do
    raise ArgumentError,
          "accrue_admin/2 expects the mount path to be a string, got: #{inspect(path)}"
  end

  defp valid_on_mount?(hooks) when is_list(hooks), do: Enum.all?(hooks, &valid_hook?/1)
  defp valid_on_mount?(hook), do: valid_hook?(hook)

  defp valid_hook?(hook) when is_atom(hook), do: true
  defp valid_hook?({mod, arg}) when is_atom(mod), do: is_atom(arg) or is_binary(arg)
  defp valid_hook?(_), do: false
end
