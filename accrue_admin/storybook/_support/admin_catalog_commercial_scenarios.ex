if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogCommercialScenarios do
    @moduledoc """
    Strict static fixture adapters for the commercial AdminCatalog fragment.

    Coupon and promotion-code collection rows live in the rollback-scoped TestRepo
    fixtures installed by StorybookCoverageTest. Detail state changes are in-memory
    projections passed to the existing production renderers; no LiveView is mounted
    and no browser or provider event is submitted.
    """

    import Ecto.Query

    alias Accrue.Billing.{Coupon, PromotionCode}
    alias AccrueAdmin.OwnerScope
    alias AccrueAdmin.ScopedPath
    alias AccrueAdmin.TestRepo

    @org_id "storybook-commercial-org"
    @coupon_collection "screen.coupon.collection"
    @coupon_detail "screen.coupon.detail"
    @coupon_flow "flow.coupon-review"
    @coupon_collection_states ~w(default queue_empty filtered_empty loading boundary long_content duplicate_labels)
    @coupon_detail_states ~w(default no_promotion_codes read_unavailable missing_evidence boundary long_content)

    @doc "Validates a supported entry/state pair without creating atoms from input."
    def attributes(entry_id, state) when is_binary(entry_id) do
      state = to_string(state)

      case {entry_id, state} do
        {@coupon_collection, state} when state in @coupon_collection_states ->
          %{entry_id: entry_id, state: state, proof_lane: "TestRepo-backed CouponsLive.render/1"}

        {@coupon_detail, state} when state in @coupon_detail_states ->
          %{entry_id: entry_id, state: state, proof_lane: "CouponLive.render/1 static projection"}

        {@coupon_flow, "journey"} ->
          %{
            entry_id: entry_id,
            state: state,
            proof_lane: "static ordered coupon production compositions"
          }

        _ ->
          raise ArgumentError,
                "unsupported commercial catalog state #{inspect({entry_id, state})}"
      end
    end

    @doc "Builds deterministic assigns for the production coupon renderer."
    def assigns!(entry_id, state) when is_binary(entry_id) do
      _validated = attributes(entry_id, state)
      scope = owner_scope()
      mount_path = "/billing"

      case {entry_id, to_string(state)} do
        {@coupon_collection, state} ->
          path = ScopedPath.build(mount_path, "/coupons", scope)

          %{
            brand: default_brand(),
            current_path: path,
            admin_mount_path: mount_path,
            page_title: "Coupons",
            theme: "system",
            active_organization_name: scope.organization_display_name,
            current_owner_scope: scope,
            params: collection_params(state),
            table_path: path,
            promotion_codes_path: ScopedPath.build(mount_path, "/promotion-codes", scope),
            summary: %{
              total_count: 6,
              valid_count: 0,
              invalid_count: 6,
              promotion_code_count: 1,
              redeemed_count: 3
            },
            flash: %{}
          }

        {@coupon_detail, state} ->
          detail_assigns(state, mount_path, scope)

        {@coupon_flow, "journey"} ->
          %{}
      end
    end

    @doc "Fixture coupon IDs used by the coverage owner's rollback-scoped TestRepo rows."
    def annual_coupon_id, do: "00000000-0000-0000-0000-000000002573"
    def empty_codes_coupon_id, do: "00000000-0000-0000-0000-000000002574"
    def boundary_coupon_id, do: "00000000-0000-0000-0000-000000002575"
    def long_coupon_id, do: "00000000-0000-0000-0000-000000002576"
    def duplicate_coupon_id, do: "00000000-0000-0000-0000-000000002577"

    @doc "Returns the synthetic organization context used only for navigation in this story."
    def owner_scope do
      %OwnerScope{
        mode: :organization,
        current_admin: %{id: "storybook-commercial-actor", role: :admin},
        organization_id: @org_id,
        organization_slug: "storybook-commercial",
        organization_display_name: "Storybook commercial scope",
        platform_admin?: false,
        admin_org_ids: [@org_id],
        active_organization_id: @org_id,
        active_organization_slug: "storybook-commercial"
      }
    end

    defp detail_assigns("read_unavailable" = state, mount_path, scope) do
      return = ScopedPath.return_destination(mount_path, nil, scope, nil, "/coupons")

      detail_shell(mount_path, scope)
      |> Map.merge(%{
        coupon_id: annual_coupon_id(),
        coupon: nil,
        promotion_codes: [],
        related_items: [],
        activity_loaded?: false,
        raw_json_loaded?: false,
        read_unavailable?: true,
        return_path: return.path,
        return_label: return.label,
        scenario_state: state
      })
    end

    defp detail_assigns(state, mount_path, scope) do
      coupon_id =
        if state == "no_promotion_codes", do: empty_codes_coupon_id(), else: annual_coupon_id()

      coupon = TestRepo.get!(Coupon, coupon_id) |> detail_coupon(state)

      codes =
        if state == "no_promotion_codes" do
          []
        else
          TestRepo.all(
            from(code in PromotionCode,
              where: code.coupon_id == ^coupon.id,
              order_by: [desc: code.inserted_at, desc: code.id]
            )
          )
        end

      return = ScopedPath.return_destination(mount_path, nil, scope, nil, "/coupons")
      path = ScopedPath.build(mount_path, "/coupons/#{coupon.id}", scope)

      detail_shell(mount_path, scope)
      |> Map.merge(%{
        current_path: path,
        coupon_id: coupon.id,
        coupon: coupon,
        promotion_codes: codes,
        related_items: related_items(coupon, mount_path, scope),
        activity_loaded?: false,
        raw_json_loaded?: false,
        read_unavailable?: false,
        return_path: return.path,
        return_label: return.label,
        scenario_state: state
      })
    end

    defp detail_coupon(coupon, "missing_evidence") do
      Map.merge(coupon, %{
        name: nil,
        processor_id: nil,
        amount_off_minor: nil,
        amount_off_cents: nil,
        percent_off: nil,
        valid: nil,
        times_redeemed: nil,
        redeem_by: nil
      })
    end

    defp detail_coupon(coupon, "boundary") do
      Map.merge(coupon, %{
        name: "One minor unit",
        amount_off_minor: 1,
        amount_off_cents: nil,
        percent_off: nil,
        currency: "usd",
        max_redemptions: 0,
        times_redeemed: 0,
        valid: true
      })
    end

    defp detail_coupon(coupon, "long_content") do
      Map.merge(coupon, %{
        name:
          "<script>phase256-commercial-coupon 顧客🧾" <> String.duplicate("契約🧾", 18) <> "</script>",
        processor_id: "coupon_" <> String.duplicate("long-顧客🧾-", 14),
        valid: true
      })
    end

    defp detail_coupon(coupon, _state), do: Map.put(coupon, :valid, true)

    defp collection_params("queue_empty"),
      do: %{"valid" => "true", "q" => "coupon_storybook_boundary"}

    defp collection_params("filtered_empty"),
      do: %{"view" => "all", "q" => "no-commercial-coupon-match-顧客"}

    defp collection_params("loading"),
      do: %{"view" => "all", "phase197_state" => "loading-skeleton"}

    defp collection_params("boundary"), do: %{"view" => "all", "q" => "One minor unit"}

    defp collection_params("long_content"),
      do: %{"view" => "all", "q" => "phase256-commercial-coupon"}

    defp collection_params("duplicate_labels"),
      do: %{"view" => "all", "q" => "Duplicate display label"}

    defp collection_params("default"), do: %{"view" => "all", "q" => "Annual discount"}

    defp detail_shell(mount_path, scope) do
      %{
        brand: default_brand(),
        current_path: ScopedPath.build(mount_path, "/coupons", scope),
        admin_mount_path: mount_path,
        page_title: "Coupon",
        theme: "system",
        active_organization_name: scope.organization_display_name,
        current_owner_scope: scope
      }
    end

    defp related_items(coupon, mount_path, scope) do
      [
        %{
          icon: :promotions,
          label: "Promotion codes",
          href:
            ScopedPath.build(mount_path, "/promotion-codes", scope, %{"coupon_id" => coupon.id})
        },
        %{
          icon: :events,
          label: "Events",
          href:
            ScopedPath.build(mount_path, "/events", scope, %{
              "subject_type" => "Coupon",
              "subject_id" => coupon.id
            })
        }
      ]
    end

    defp default_brand do
      %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
    end
  end
end
