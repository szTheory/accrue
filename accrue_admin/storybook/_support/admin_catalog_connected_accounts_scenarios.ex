if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios do
    @moduledoc "Deterministic local account facts for production-shared Connect stories."

    import Ecto.Query

    alias Accrue.Connect.Account
    alias AccrueAdmin.{OwnerScope, ScopedPath, TestRepo}

    @collection_id "screen.connected-account.collection"
    @detail_id "screen.connected-account.detail"
    @flow_id "flow.connected-account-investigation"
    @organization_id "5e07b9e7-541b-42fd-8e8d-048c08922916"
    @stress_organization_id "584bea71-96b0-4939-b135-61467c4c54b5"
    @account_id "54c6ba10-1a7a-47fd-8f4f-c1ae9ce1b1c4"
    @unknown_account_id "5f935f46-5c2c-4b95-8807-d1cb1bf3088e"
    @boundary_account_id "6578a27b-f9f5-4782-a4be-8c622b7442dd"
    @ownerless_account_id "6c7c1cf4-5d5a-4e2b-ad02-ffb7458a2593"
    @long_account_id "6f0aa424-1b70-4af8-ba7c-ff432b14de6d"
    @duplicate_account_id_a "7b88cc1c-0dfa-4db3-abd3-d8d86715eb11"
    @duplicate_account_id_b "7cb651b6-8fa1-45d2-8bb5-8f872a754fbb"
    @detail_boundary_account_id "96c9fa53-2c9e-4161-8d58-652e98591c76"
    @ready_organization_id "59f1e2c9-9e63-4691-9779-c93cd3fd066f"
    @empty_organization_id "99d7f084-f7de-44db-86a7-19cfaee7b29b"
    @collection_states ~w(default first_run_empty queue_empty filtered_empty loading stale_unknown boundary long_content duplicate_labels)
    @detail_states ~w(default review_override stale_unknown boundary owner_identity_unknown long_content)

    @doc "Describes the selected entry/state without granting authority or triggering effects."
    def attributes(entry_id, state) when is_binary(entry_id) do
      state = to_string(state)

      case {entry_id, state} do
        {@collection_id, state} when state in @collection_states ->
          scenario(
            entry_id,
            state,
            "ConnectAccountsLive.render/1 backed by deterministic TestRepo account facts"
          )

        {@detail_id, state} when state in @detail_states ->
          scenario(
            entry_id,
            state,
            "ConnectAccountLive.render/1 backed by a deterministic TestRepo account fact"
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
      scope = scope_for(entry_id, state)
      mount_path = "/billing"

      case {entry_id, state} do
        {@collection_id, state} -> collection_assigns(mount_path, scope, state)
        {@detail_id, state} -> detail_assigns(mount_path, scope, state)
        {@flow_id, "journey"} -> %{}
      end
    end

    @doc "Stable fixture identity used by the Storybook coverage owner."
    def fixture_owner_id, do: @organization_id
    def stress_fixture_owner_id, do: @stress_organization_id
    def connected_account_id, do: @account_id
    def ready_fixture_owner_id, do: @ready_organization_id

    def fixture_ids do
      %{
        default: @account_id,
        unknown: @unknown_account_id,
        boundary: @boundary_account_id,
        ownerless: @ownerless_account_id,
        long: @long_account_id,
        duplicate_a: @duplicate_account_id_a,
        duplicate_b: @duplicate_account_id_b,
        detail_boundary: @detail_boundary_account_id,
        ready: "8e311de5-9d3d-4c11-b3fa-1b653d9207fb"
      }
    end

    def fixture_long_account_id, do: long_account_id()
    def duplicate_email, do: "duplicate-payouts@harbor-market.example"

    @doc "Synthetic organization context is navigation data only, not authorization evidence."
    def owner_scope(organization_id \\ @organization_id) when is_binary(organization_id) do
      %OwnerScope{
        mode: :organization,
        current_admin: %{id: "90565877-75c3-4ed7-8c7e-2bbfef20dc2c", role: :admin},
        organization_id: organization_id,
        organization_slug: organization_slug(organization_id),
        organization_display_name:
          case organization_id do
            @ready_organization_id -> "Willow Home Services"
            @empty_organization_id -> "Cedar Trail Guides"
            @stress_organization_id -> "Harbor Market"
            _ -> "Harbor Market"
          end,
        platform_admin?: false,
        admin_org_ids: [organization_id],
        active_organization_id: organization_id,
        active_organization_slug: organization_slug(organization_id)
      }
    end

    defp organization_slug(@organization_id), do: "storybook-connected-accounts"

    defp organization_slug(@stress_organization_id),
      do: "storybook-connected-accounts-harbor-market-stress"

    defp organization_slug(@ready_organization_id), do: "storybook-connected-accounts-ready"
    defp organization_slug(@empty_organization_id), do: "storybook-connected-accounts-empty"
    defp organization_slug(id), do: id

    defp global_owner_scope do
      %OwnerScope{
        mode: :global,
        current_admin: %{id: "05788c74-5ea8-45c1-99ac-89a26299dd54", role: :admin},
        organization_id: nil,
        organization_slug: nil,
        organization_display_name: nil,
        platform_admin?: true,
        admin_org_ids: [],
        active_organization_id: nil,
        active_organization_slug: nil
      }
    end

    defp scope_for(@detail_id, "owner_identity_unknown"), do: global_owner_scope()
    defp scope_for(@collection_id, "first_run_empty"), do: owner_scope(@empty_organization_id)
    defp scope_for(@collection_id, "queue_empty"), do: owner_scope(@ready_organization_id)

    defp scope_for(@collection_id, state)
         when state in ["stale_unknown", "boundary", "long_content", "duplicate_labels"],
         do: owner_scope(@stress_organization_id)

    defp scope_for(@detail_id, state)
         when state in ["stale_unknown", "boundary", "long_content"],
         do: owner_scope(@stress_organization_id)

    defp scope_for(_entry_id, _state), do: owner_scope()

    defp collection_assigns(mount_path, scope, state) do
      params = collection_params(state)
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
        summary: connected_account_summary(scope),
        flash: %{}
      }
    end

    defp detail_assigns(mount_path, scope, state) do
      account = TestRepo.get!(Account, detail_account_id(state))
      return_path = ScopedPath.build(mount_path, "/connect", scope, %{"view" => "all"})

      return_destination =
        ScopedPath.return_destination(mount_path, return_path, scope, nil, "/connect")

      %{
        brand: default_brand(),
        current_path: ScopedPath.build(mount_path, "/connect/#{account.id}", scope),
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
        storybook_static_preview?: true,
        drawer_action_type: if(state == "review_override", do: "platform_fee_override"),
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

    defp connected_account_summary(scope) do
      accounts =
        from(account in Account,
          where:
            account.owner_type == "Organization" and account.owner_id == ^scope.organization_id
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

    defp collection_params("default"), do: %{"view" => "all"}
    defp collection_params("first_run_empty"), do: %{"view" => "all"}
    defp collection_params("queue_empty"), do: %{"needs_attention" => "true"}

    defp collection_params("filtered_empty"),
      do: %{"view" => "all", "q" => "no-such-connected-account"}

    defp collection_params("loading"),
      do: %{"view" => "all", "phase197_state" => "loading-skeleton"}

    defp collection_params("boundary"), do: %{"view" => "all", "q" => "acct_storybook_boundary"}

    defp collection_params("stale_unknown"),
      do: %{"view" => "all", "q" => "acct_storybook_unknown"}

    defp collection_params("long_content"), do: %{"view" => "all", "q" => long_account_id()}
    defp collection_params("duplicate_labels"), do: %{"view" => "all", "q" => duplicate_email()}

    defp detail_account_id("stale_unknown"), do: @unknown_account_id
    defp detail_account_id("boundary"), do: @detail_boundary_account_id
    defp detail_account_id("owner_identity_unknown"), do: @ownerless_account_id
    defp detail_account_id("long_content"), do: @long_account_id
    defp detail_account_id(_state), do: @account_id

    defp long_account_id do
      "acct_<script>phase256-connected-account" <> String.duplicate("顧客🧾-", 8) <> "</script>"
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
      AccrueAdmin.Storybook.PreviewBrand.brand()
    end

    defp scenario(entry_id, state, proof_lane),
      do: %{entry_id: entry_id, state: state, proof_lane: proof_lane}
  end
end
