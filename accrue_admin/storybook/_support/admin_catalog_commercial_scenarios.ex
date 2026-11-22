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

    @org_id "dd447398-f742-47a8-9e5f-a3ac434e72d9"
    @coupon_collection "screen.coupon.collection"
    @coupon_detail "screen.coupon.detail"
    @coupon_flow "flow.coupon-review"
    @promotion_collection "screen.promotion-code.collection"
    @promotion_detail "screen.promotion-code.detail"
    @promotion_flow "flow.promotion-code-review"
    @coupon_collection_states ~w(default queue_empty filtered_empty loading boundary long_content duplicate_labels)
    @coupon_detail_states ~w(default no_promotion_codes read_unavailable missing_evidence boundary long_content)
    @promotion_collection_states ~w(default queue_empty filtered_empty loading boundary long_content duplicate_labels)
    @promotion_detail_states ~w(default no_coupon read_unavailable missing_evidence boundary long_content)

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

        {@promotion_collection, state} when state in @promotion_collection_states ->
          %{
            entry_id: entry_id,
            state: state,
            proof_lane: "TestRepo-backed PromotionCodesLive.render/1"
          }

        {@promotion_detail, state} when state in @promotion_detail_states ->
          %{
            entry_id: entry_id,
            state: state,
            proof_lane: "PromotionCodeLive.render/1 static projection"
          }

        {@promotion_flow, "journey"} ->
          %{
            entry_id: entry_id,
            state: state,
            proof_lane: "static ordered promotion-code production compositions"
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
            summary: coupon_summary(),
            flash: %{}
          }

        {@coupon_detail, state} ->
          detail_assigns(state, mount_path, scope)

        {@coupon_flow, "journey"} ->
          %{}

        {@promotion_collection, state} ->
          path = ScopedPath.build(mount_path, "/promotion-codes", scope)

          %{
            brand: default_brand(),
            current_path: path,
            admin_mount_path: mount_path,
            page_title: "Promotion codes",
            theme: "system",
            active_organization_name: scope.organization_display_name,
            current_owner_scope: scope,
            params: promotion_collection_params(state),
            table_path: path,
            summary: promotion_code_summary(),
            flash: %{}
          }

        {@promotion_detail, state} ->
          promotion_code_detail_assigns(state, mount_path, scope)

        {@promotion_flow, "journey"} ->
          %{}
      end
    end

    @doc "Fixture coupon IDs used by the coverage owner's rollback-scoped TestRepo rows."
    def annual_coupon_id, do: "273cb01c-4f41-4286-8039-96dcad937b29"
    def empty_codes_coupon_id, do: "29052d9c-9ba0-4f68-82a8-cf6181f60d0f"
    def boundary_coupon_id, do: "29ba97d5-6b4a-4c5b-8706-9b61c4987597"
    def long_coupon_id, do: "2da93e75-c57a-484f-a1da-07a1967865fb"
    def duplicate_coupon_id, do: "2f821a96-3253-44ce-a077-fcf6634c9943"

    @doc "Fixture promotion-code IDs used by the coverage owner's TestRepo rows."
    def annual_promotion_code_id, do: "3bbc0c5a-3acb-4c54-be1d-0a420e71b5e3"
    def inactive_promotion_code_id, do: "3cb9d588-e6fc-4a5f-8da0-2f1d570ca844"
    def unlinked_promotion_code_id, do: "3cbac876-bb07-4897-88e7-4583018f2b7d"
    def boundary_promotion_code_id, do: "40e4166a-308b-4399-a388-3f1410612a25"
    def long_promotion_code_id, do: "494f7b97-13ba-4f71-852d-369d01398643"
    def duplicate_promotion_code_id, do: "4d4248aa-5021-4f5a-ad2a-16ed5f505dac"
    def duplicate_promotion_code_peer_id, do: "519491d4-c2a6-4339-b600-7e2b3dd58ac9"

    @doc "Returns the synthetic organization context used only for navigation in this story."
    def owner_scope do
      %OwnerScope{
        mode: :organization,
        current_admin: %{id: "da8dd07f-b927-472b-8188-478d122a954c", role: :admin},
        organization_id: @org_id,
        organization_slug: "storybook-commercial",
        organization_display_name: "Cedar Practice Software",
        platform_admin?: false,
        admin_org_ids: [@org_id],
        active_organization_id: @org_id,
        active_organization_slug: "storybook-commercial"
      }
    end

    defp coupon_summary do
      %{
        total_count: TestRepo.aggregate(Coupon, :count, :id),
        valid_count:
          TestRepo.aggregate(from(coupon in Coupon, where: coupon.valid == true), :count, :id),
        invalid_count:
          TestRepo.aggregate(from(coupon in Coupon, where: coupon.valid == false), :count, :id),
        promotion_code_count: TestRepo.aggregate(PromotionCode, :count, :id),
        redeemed_count:
          TestRepo.one(from(coupon in Coupon, select: coalesce(sum(coupon.times_redeemed), 0))) ||
            0
      }
    end

    defp promotion_code_summary do
      now = DateTime.utc_now()

      %{
        total_count: TestRepo.aggregate(PromotionCode, :count, :id),
        active_count:
          TestRepo.aggregate(
            from(code in PromotionCode, where: code.active == true),
            :count,
            :id
          ),
        expiring_count:
          TestRepo.aggregate(
            from(code in PromotionCode,
              where: not is_nil(code.expires_at) and code.expires_at >= ^now
            ),
            :count,
            :id
          ),
        redeemed_count:
          TestRepo.one(from(code in PromotionCode, select: coalesce(sum(code.times_redeemed), 0))) ||
            0
      }
    end

    defp promotion_code_detail_assigns("read_unavailable" = state, mount_path, scope) do
      return = ScopedPath.return_destination(mount_path, nil, scope, nil, "/promotion-codes")

      promotion_code_detail_shell(mount_path, scope)
      |> Map.merge(%{
        promotion_code_id: annual_promotion_code_id(),
        promotion_code: nil,
        related_items: [],
        activity_loaded?: false,
        raw_json_loaded?: false,
        read_unavailable?: true,
        return_path: return.path,
        return_label: return.label,
        scenario_state: state
      })
    end

    defp promotion_code_detail_assigns(state, mount_path, scope) do
      code_id =
        case state do
          "no_coupon" -> unlinked_promotion_code_id()
          "boundary" -> boundary_promotion_code_id()
          "long_content" -> long_promotion_code_id()
          _state -> annual_promotion_code_id()
        end

      promotion_code =
        TestRepo.get!(PromotionCode, code_id)
        |> TestRepo.preload(:coupon)
        |> detail_promotion_code(state)

      return = ScopedPath.return_destination(mount_path, nil, scope, nil, "/promotion-codes")

      path = ScopedPath.build(mount_path, "/promotion-codes/#{promotion_code.id}", scope)

      promotion_code_detail_shell(mount_path, scope)
      |> Map.merge(%{
        current_path: path,
        promotion_code_id: promotion_code.id,
        promotion_code: promotion_code,
        missing_fields: Map.get(promotion_code, :missing_fields, MapSet.new()),
        related_items: promotion_code_related_items(promotion_code, mount_path, scope),
        activity_loaded?: false,
        raw_json_loaded?: false,
        read_unavailable?: false,
        return_path: return.path,
        return_label: return.label,
        scenario_state: state
      })
    end

    defp detail_promotion_code(code, "missing_evidence") do
      Map.merge(code, %{
        processor_id: nil,
        code: nil,
        active: nil,
        max_redemptions: nil,
        times_redeemed: nil,
        expires_at: nil,
        data: %{},
        coupon: nil,
        coupon_id: nil,
        missing_fields:
          MapSet.new([
            :code,
            :processor_id,
            :active,
            :max_redemptions,
            :times_redeemed,
            :expires_at,
            :data,
            :coupon_id
          ])
      })
    end

    defp detail_promotion_code(code, "long_content"), do: code
    defp detail_promotion_code(code, _state), do: code

    defp promotion_code_detail_shell(mount_path, scope) do
      %{
        brand: default_brand(),
        current_path: ScopedPath.build(mount_path, "/promotion-codes", scope),
        admin_mount_path: mount_path,
        page_title: "Promotion code",
        theme: "system",
        active_organization_name: scope.organization_display_name,
        current_owner_scope: scope
      }
    end

    defp promotion_code_related_items(code, mount_path, scope) do
      coupon_items =
        if code.coupon_id && match?(%{id: id} when id == code.coupon_id, code.coupon) do
          label = code.coupon.name || code.coupon.processor_id || code.coupon.id

          [
            %{
              icon: :coupons,
              label: "Coupon",
              value: label,
              href: ScopedPath.build(mount_path, "/coupons/#{code.coupon_id}", scope)
            }
          ]
        else
          []
        end

      coupon_items ++
        [
          %{
            icon: :events,
            label: "Events",
            href:
              ScopedPath.build(mount_path, "/events", scope, %{
                "subject_type" => "PromotionCode",
                "subject_id" => code.id
              })
          }
        ]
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
        case state do
          "no_promotion_codes" ->
            []

          "default" ->
            [TestRepo.get!(PromotionCode, annual_promotion_code_id())]

          _state ->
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
        coupon_missing_fields: coupon_missing_fields(state),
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
        max_redemptions: nil,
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

    defp detail_coupon(coupon, _state), do: coupon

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

    defp promotion_collection_params("default"),
      do: %{"active" => "true", "q" => "ANNUAL15"}

    defp promotion_collection_params("queue_empty"),
      do: %{"active" => "true", "q" => "INACTIVE20"}

    defp promotion_collection_params("filtered_empty"),
      do: %{"view" => "all", "q" => "no-commercial-code-match-顧客"}

    defp promotion_collection_params("loading"),
      do: %{"view" => "all", "phase197_state" => "loading-skeleton"}

    defp promotion_collection_params("boundary"),
      do: %{"view" => "all", "q" => "CAP-REACHED"}

    defp promotion_collection_params("long_content"),
      do: %{"view" => "all", "q" => "phase256-commercial-code"}

    defp promotion_collection_params("duplicate_labels"),
      do: %{"view" => "all", "q" => "CAF"}

    defp detail_shell(mount_path, scope) do
      %{
        brand: default_brand(),
        current_path: ScopedPath.build(mount_path, "/coupons", scope),
        admin_mount_path: mount_path,
        page_title: "Coupon",
        theme: "system",
        coupon_missing_fields: MapSet.new(),
        active_organization_name: scope.organization_display_name,
        current_owner_scope: scope
      }
    end

    defp coupon_missing_fields("missing_evidence") do
      MapSet.new([
        :name,
        :processor_id,
        :amount_off_minor,
        :amount_off_cents,
        :percent_off,
        :valid,
        :max_redemptions,
        :times_redeemed,
        :redeem_by
      ])
    end

    defp coupon_missing_fields(_state), do: MapSet.new()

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
      AccrueAdmin.Storybook.PreviewBrand.brand()
    end
  end
end
