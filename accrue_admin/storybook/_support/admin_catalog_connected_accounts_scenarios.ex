if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios do
    @moduledoc "Deterministic local account facts for production-shared Connect stories."

    import Ecto.Query

    alias Accrue.Connect.Account
    alias AccrueAdmin.{OwnerScope, ScopedPath, TestRepo}

    @collection_id "screen.connected-account.collection"
    @detail_id "screen.connected-account.detail"
    @flow_id "flow.connected-account-investigation"
    @organization_id "storybook-connected-accounts"
    @account_id "00000000-0000-0000-0000-000000002586"

    @doc "Describes the selected entry/state without granting authority or triggering effects."
    def attributes(entry_id, state) when is_binary(entry_id) do
      state = to_string(state)

      case {entry_id, state} do
        {@collection_id, "default"} ->
          scenario(
            entry_id,
            state,
            "ConnectAccountsLive.render/1 backed by a deterministic TestRepo record"
          )

        {@detail_id, "default"} ->
          scenario(
            entry_id,
            state,
            "ConnectAccountLive.render/1 backed by a deterministic TestRepo record"
          )

        {@flow_id, "journey"} ->
          scenario(
            entry_id,
            state,
            "static ordered production compositions; no LiveView events are submitted"
          )

        _ ->
          raise ArgumentError,
                "unsupported connected-account catalog state #{inspect({entry_id, state})}"
      end
    end

    @doc "Builds safe assigns for the existing connected-account production renderers."
    def assigns!(entry_id, state) when is_binary(entry_id) do
      _scenario = attributes(entry_id, state)
      state = to_string(state)
      scope = owner_scope()
      mount_path = "/billing"

      case {entry_id, state} do
        {@collection_id, "default"} -> collection_assigns(mount_path, scope)
        {@detail_id, "default"} -> detail_assigns(mount_path, scope)
        {@flow_id, "journey"} -> %{}
      end
    end

    @doc "Stable fixture identity used by the Storybook coverage owner."
    def fixture_owner_id, do: @organization_id
    def connected_account_id, do: @account_id

    @doc "Synthetic organization context is navigation data only, not authorization evidence."
    def owner_scope do
      %OwnerScope{
        mode: :organization,
        current_admin: %{id: "storybook-connected-account-actor", role: :admin},
        organization_id: @organization_id,
        organization_slug: "storybook-connected-accounts",
        organization_display_name: "Storybook connected-account scope",
        platform_admin?: false,
        admin_org_ids: [@organization_id],
        active_organization_id: @organization_id,
        active_organization_slug: "storybook-connected-accounts"
      }
    end

    defp collection_assigns(mount_path, scope) do
      params = %{"view" => "all"}
      path = ScopedPath.build(mount_path, "/connect", scope, params)

      %{
        brand: default_brand(),
        current_path: path,
        admin_mount_path: mount_path,
        page_title: AccrueAdmin.Copy.connect_accounts_page_title(),
        theme: "system",
        active_organization_name: scope.organization_display_name,
        current_owner_scope: scope,
        params: params,
        table_path: path,
        summary: connected_account_summary(),
        flash: %{}
      }
    end

    defp detail_assigns(mount_path, scope) do
      account = TestRepo.get!(Account, @account_id)
      return_path = ScopedPath.build(mount_path, "/connect", scope, %{"view" => "all"})

      return_destination =
        ScopedPath.return_destination(mount_path, return_path, scope, nil, "/connect")

      %{
        brand: default_brand(),
        current_path: ScopedPath.build(mount_path, "/connect", scope),
        admin_mount_path: mount_path,
        page_title: AccrueAdmin.Copy.connect_account_page_title(),
        theme: "system",
        active_organization_name: scope.organization_display_name,
        current_owner_scope: scope,
        account: account,
        related_items: [
          %{
            icon: :events,
            label: "Events",
            href:
              ScopedPath.build(mount_path, "/events", scope, %{
                "subject_type" => "ConnectAccount",
                "subject_id" => account.id
              })
          }
        ],
        timeline_events: [],
        timeline_events_loaded?: false,
        raw_json_loaded?: false,
        drawer_action_type: nil,
        pending_override: nil,
        return_destination: return_destination,
        flashes: [],
        default_fee_config: default_fee_config(),
        override_preview: override_preview(account),
        step_up_pending: false,
        step_up_challenge: nil,
        step_up_error: nil
      }
    end

    defp connected_account_summary do
      accounts =
        from(account in Account,
          where: account.owner_type == "Organization" and account.owner_id == ^@organization_id
        )

      %{
        total_count: TestRepo.aggregate(accounts, :count, :id),
        charges_enabled_count:
          accounts
          |> where([account], fragment("?->>'charges_enabled' = 'true'", account.data))
          |> TestRepo.aggregate(:count, :id),
        override_count:
          accounts
          |> where([account], fragment("?->'platform_fee_override' IS NOT NULL", account.data))
          |> TestRepo.aggregate(:count, :id)
      }
    end

    defp default_fee_config do
      Accrue.Config.get!(:connect)
      |> Keyword.get(:platform_fee, [])
    end

    defp override_preview(account) do
      form = override_form(account)
      gross = Accrue.Money.new(10_000, :usd)
      override = platform_fee_override(account)

      opts =
        case Map.get(override, "percent") do
          percent when is_binary(percent) and percent != "" -> [percent: Decimal.new(percent)]
          _ -> []
        end

      fee_label =
        case Accrue.Connect.platform_fee(gross, opts) do
          {:ok, fee} -> Accrue.Money.to_string(fee)
          {:error, _reason} -> AccrueAdmin.Copy.connect_account_preview_fee_unable()
        end

      %{form: form, error: nil, fee_label: fee_label, override_payload: override}
    end

    defp override_form(account) do
      override = platform_fee_override(account)

      %{
        "percent" => override["percent"] || "",
        "fixed_cents" => override["fixed_cents"] || "",
        "min_cents" => override["min_cents"] || "",
        "max_cents" => override["max_cents"] || "",
        "preview_amount_minor" => "10000",
        "preview_currency" => "usd"
      }
    end

    defp platform_fee_override(account) do
      account.data
      |> Kernel.||(%{})
      |> Map.get("platform_fee_override", %{})
      |> case do
        value when is_map(value) -> value
        _ -> %{}
      end
    end

    defp default_brand do
      %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
    end

    defp scenario(entry_id, state, proof_lane),
      do: %{entry_id: entry_id, state: state, proof_lane: proof_lane}
  end
end
