if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios do
    @moduledoc """
    Strict adapters for catalog-owned customer and subscription collection states.

    Detail-page state contracts remain owned by CustomerPageScenarios and
    SubscriptionPageScenarios. Collection facts use a synthetic organization scope;
    tests provide the matching rollback-scoped Repo fixtures.
    """

    alias AccrueAdmin.OwnerScope
    alias AccrueAdmin.Queries.Customers
    alias AccrueAdmin.ScopedPath
    alias AccrueAdmin.Storybook.CustomerPageScenarios
    alias AccrueAdmin.Storybook.SubscriptionPageScenarios

    @org_id "2f552ed5-7e29-4052-9900-7031f3d4ea1d"
    @directory_org_id "3b47a176-67dc-4d6d-b484-120b04e784f9"
    @ordinary_customer %{
      id: "00660654-9a85-43ce-967f-a9fb0510b410",
      owner_type: "Organization",
      owner_id: @org_id,
      processor: "stripe",
      processor_id: "cus_R7qM4nL8xK2pV6",
      name: "Riverside Dental",
      email: "billing@riverside-dental.example"
    }
    @ordinary_subscription %{
      id: "00eec6be-de64-472f-bdd0-0bb637cf08ac",
      customer_id: "00660654-9a85-43ce-967f-a9fb0510b410",
      processor: "stripe",
      processor_id: "sub_P4mV8kL2qR6nT9",
      status: :past_due,
      cancel_at_period_end: false,
      current_period_start: ~U[2026-11-01 00:00:00Z],
      current_period_end: ~U[2026-12-01 00:00:00Z],
      items: [
        %{
          id: "df07339b-f365-4b3c-9889-9096bd930e0f",
          subscription_id: "00eec6be-de64-472f-bdd0-0bb637cf08ac",
          processor: "stripe",
          processor_id: "si_R7mK4nV9pL2qT6",
          price_id: "price_1Qv7Km4Np8Lt2Rc6",
          quantity: 4,
          current_period_start: ~U[2026-11-01 00:00:00Z],
          current_period_end: ~U[2026-12-01 00:00:00Z]
        },
        %{
          id: "e1f4755d-c121-4cce-a69a-6a0c3fbf0707",
          subscription_id: "00eec6be-de64-472f-bdd0-0bb637cf08ac",
          processor: "stripe",
          processor_id: "si_R7pL2mK8qV4nT6",
          price_id: "price_1Qv7Km4Np8Lt2Rc9",
          quantity: 1,
          current_period_start: ~U[2026-11-01 00:00:00Z],
          current_period_end: ~U[2026-12-01 00:00:00Z]
        }
      ]
    }
    @ordinary_related_subscriptions [
      %{
        id: "15ad4118-6bca-45f4-9bee-3034cf0ad30b",
        customer_id: "00660654-9a85-43ce-967f-a9fb0510b410",
        processor: "stripe",
        processor_id: "sub_T7nR4mK9pV2qL6",
        status: :active,
        cancel_at_period_end: true,
        current_period_start: ~U[2026-11-15 00:00:00Z],
        current_period_end: ~U[2026-12-15 00:00:00Z],
        items: [
          %{
            id: "6df65980-35a8-4ec5-bc3e-c77e82b02a8a",
            subscription_id: "15ad4118-6bca-45f4-9bee-3034cf0ad30b",
            processor: "stripe",
            processor_id: "si_T7nR4mK9pV2qL6",
            price_id: "price_1Qv7Km4Np8Lt2Rc7",
            quantity: 4,
            current_period_start: ~U[2026-11-15 00:00:00Z],
            current_period_end: ~U[2026-12-15 00:00:00Z]
          }
        ]
      },
      %{
        id: "720e36b8-ddc1-4db0-9d9c-7d7ac3898c73",
        customer_id: "00660654-9a85-43ce-967f-a9fb0510b410",
        processor: "stripe",
        processor_id: "sub_H2kL8pN4vR6mT9",
        status: :active,
        cancel_at_period_end: false,
        current_period_start: ~U[2026-11-22 00:00:00Z],
        current_period_end: ~U[2026-12-22 00:00:00Z],
        items: [
          %{
            id: "c5a6f58b-e0a8-41db-ae23-41723f434551",
            subscription_id: "720e36b8-ddc1-4db0-9d9c-7d7ac3898c73",
            processor: "stripe",
            processor_id: "si_H2kL8pN4vR6mT9",
            price_id: "price_1Qv7Km4Np8Lt2Rc8",
            quantity: 1,
            current_period_start: ~U[2026-11-22 00:00:00Z],
            current_period_end: ~U[2026-12-22 00:00:00Z]
          }
        ]
      }
    ]
    @customer_collection_states [
      "browse",
      "overview",
      "busy",
      "by_payment_provider",
      "default",
      "filtered_empty",
      "read_failure",
      "loading",
      "long_content",
      "duplicate_labels"
    ]
    @subscription_collection_states [
      "default",
      "all",
      "filtered_empty",
      "loading",
      "long_content",
      "duplicate_labels"
    ]
    @customer_states ~w(launch empty_records incomplete_evidence evidence_unavailable action_failed long_content)
    @subscription_states ~w(active scheduled_cancellation incomplete_evidence review_cancel_now awaiting_step_up dispatching result_confirmed result_pending result_failed result_unconfirmed)

    @doc "Returns a validated static attribute map for a catalog record and state."
    def attributes(entry_id, state) when is_binary(entry_id) do
      state = to_string(state)

      case {entry_id, state} do
        {"screen.customer.collection", state} when state in @customer_collection_states ->
          %{
            entry_id: entry_id,
            state: state,
            proof_lane: "static Repo-backed production collection render"
          }

        {"screen.customer.detail", state} when state in @customer_states ->
          CustomerPageScenarios.attributes(String.to_existing_atom(state))

        {"screen.subscription.collection", state} when state in @subscription_collection_states ->
          %{
            entry_id: entry_id,
            state: state,
            proof_lane: "static Repo-backed production collection render"
          }

        {"screen.subscription.detail", state} when state in @subscription_states ->
          state |> String.to_existing_atom() |> subscription_attributes()

        {"flow.customer-subscription-investigation", "journey"} ->
          %{
            entry_id: entry_id,
            state: state,
            proof_lane: "static ordered production compositions"
          }

        _ ->
          raise ArgumentError,
                "unsupported customer billing catalog state #{inspect({entry_id, state})}"
      end
    end

    @doc "Builds assigns only for catalog-owned collection states; detail facts stay with existing providers."
    def assigns!(entry_id, state) when is_binary(entry_id) do
      state = to_string(state)
      _validated = attributes(entry_id, state)
      scope = owner_scope()

      case {entry_id, state} do
        {"screen.customer.collection", state} ->
          scope =
            case state do
              "busy" ->
                %OwnerScope{
                  mode: :global,
                  platform_admin?: true,
                  current_admin: scope.current_admin,
                  admin_org_ids: []
                }

              state when state in ["overview", "by_payment_provider", "read_failure"] ->
                directory_scope()

              _ ->
                scope
            end

          params =
            case state do
              "browse" -> %{"provider" => "stripe"}
              "default" -> %{"q" => ordinary_investigation_fixture().customer.email}
              "by_payment_provider" -> %{"provider" => "braintree"}
              "filtered_empty" -> %{"q" => "jamie@riverside-dental.example"}
              "loading" -> %{"phase197_state" => "loading-skeleton"}
              "long_content" -> %{"q" => "phase257-customer"}
              "duplicate_labels" -> %{"q" => "Riverside Dental"}
              _ -> %{}
            end

          base_assigns("Customers", "/customers", scope, params)
          |> Map.merge(%{
            table_path: ScopedPath.build("/billing", "/customers", scope),
            summary: %{customer_count: customer_total(state)},
            filter_counts: customer_filter_counts(state),
            available_providers: customer_providers(state),
            owner_type_options: [{"", "All"}, {"Organization", "Organization"}],
            owner_type_type: :segmented,
            storybook_query_module: customer_query_module(state)
          })

        {"screen.subscription.collection", state} ->
          params =
            case state do
              "all" -> %{"view" => "all"}
              "filtered_empty" -> %{"view" => "all", "q" => "jamie@riverside-dental.example"}
              "loading" -> %{"view" => "all", "phase196_state" => "loading-skeleton"}
              "long_content" -> %{"view" => "all", "q" => "phase257-subscription"}
              "duplicate_labels" -> %{"view" => "all", "q" => "Riverside Dental"}
              _ -> %{"status" => "past_due,canceling"}
            end

          base_assigns("Subscriptions", "/subscriptions", scope, params)
          |> Map.merge(%{
            table_path: ScopedPath.build("/billing", "/subscriptions", scope),
            summary: %{
              active_count: 4,
              canceling_count: 1,
              paused_count: 0,
              past_due_count: 1,
              total_count: 5
            }
          })

        {"screen.customer.detail", _state} ->
          CustomerPageScenarios.assigns!(
            CustomerPageScenarios.attributes(String.to_existing_atom(state))
          )

        {"screen.subscription.detail", state} ->
          SubscriptionPageScenarios.assigns!(
            subscription_attributes(String.to_existing_atom(state))
          )

        {"flow.customer-subscription-investigation", "journey"} ->
          %{}
      end
    end

    @doc "Returns the trusted Riverside all-subscriptions projection used by the investigation return."
    def investigation_queue_projection do
      customer = ordinary_investigation_fixture().customer
      scope = owner_scope()

      params = %{
        "view" => "all",
        "q" => customer.email,
        "customer_id" => customer.id
      }

      %{
        entry_id: "screen.subscription.collection",
        state: "all",
        tab: "subscriptions_customer_return",
        params: params,
        path: ScopedPath.build("/billing", "/subscriptions", scope, params)
      }
    end

    @doc "Builds the production all-subscriptions assigns for the fixed Riverside return projection."
    def assigns!(entry_id, state, projection) when is_binary(entry_id) and is_map(projection) do
      expected = investigation_queue_projection()

      if entry_id == expected.entry_id and to_string(state) == expected.state and
           projection == expected do
        assigns!(entry_id, state)
        |> Map.merge(%{
          current_path: expected.path,
          params: expected.params,
          summary: %{
            active_count: 2,
            canceling_count: 1,
            paused_count: 0,
            past_due_count: 1,
            total_count: 3
          }
        })
      else
        raise ArgumentError, "unsupported customer investigation queue projection"
      end
    end

    @doc "Returns the bounded synthetic collection scope used by this adapter and its fixtures."
    def owner_scope do
      %OwnerScope{
        mode: :organization,
        current_admin: %{id: "0968dc8e-ae9c-4295-860a-fd96113018fd", role: :admin},
        organization_id: @org_id,
        organization_slug: "storybook-customer-billing",
        organization_display_name: "Riverside Dental",
        platform_admin?: false,
        admin_org_ids: [@org_id],
        active_organization_id: @org_id,
        active_organization_slug: "storybook-customer-billing"
      }
    end

    def fixture_owner_id, do: @org_id

    @doc "Returns the canonical ordinary customer and linked subscription used by the investigation."
    def ordinary_investigation_fixture do
      %{
        customer: @ordinary_customer,
        subscription: @ordinary_subscription,
        related_subscriptions: @ordinary_related_subscriptions
      }
    end

    def directory_customers do
      for {id, processor, processor_id, name, email} <- [
            {"6e8ce9d1-6fa6-4efb-907c-ad64b5ee246d", "stripe", "cus_W6pK9xL4nR8tV2",
             "Cedar Grove Dental", "billing@cedar-grove-dental.example"},
            {"39b99206-2ad1-4961-b42e-5b3b26d29ccb", "braintree", "oakwood7k4n2",
             "Oakwood Orthodontics", "accounts@oakwood-orthodontics.example"}
          ] do
        %{
          id: id,
          owner_type: "Organization",
          owner_id: @directory_org_id,
          processor: processor,
          processor_id: processor_id,
          name: name,
          email: email
        }
      end
    end

    def busy_customers do
      [
        "Alder Creek Dental",
        "Ashford Family Dentistry",
        "Bayview Orthodontics",
        "Briarwood Dental Arts",
        "Brookline Pediatric Dentistry",
        "Canyon Creek Dental",
        "Cedar Point Periodontics",
        "Cloverfield Dental Studio",
        "Eastgate Family Dentistry",
        "Fairview Oral Surgery",
        "Harbor Dental Partners",
        "Hillside Dental Care",
        "Juniper Family Dentistry",
        "Lakewood Orthodontics",
        "Maple Street Dental",
        "Meadowbrook Dental Group",
        "Northfield Dental Arts",
        "Orchard Park Dentistry",
        "Parkside Pediatric Dentistry",
        "Pine Ridge Prosthodontics",
        "Redwood Family Dental",
        "Seaview Dental Studio",
        "Summit Oral Health",
        "Westhaven Dental Group"
      ]
      |> Enum.with_index(1)
      |> Enum.map(fn {name, index} ->
        slug = name |> String.downcase() |> String.replace(" ", "-")

        reference =
          :sha256 |> :crypto.hash(name) |> Base.url_encode64(padding: false) |> binary_part(0, 16)

        facts = %{
          owner_type: "Organization",
          owner_id: slug,
          processor: "stripe",
          processor_id: "cus_" <> reference,
          name: name,
          email: "billing@" <> slug <> ".example"
        }

        {facts, rem(index, 5) != 0}
      end)
    end

    defp directory_scope do
      %{
        owner_scope()
        | organization_id: @directory_org_id,
          organization_slug: "cedar-dental-group",
          organization_display_name: "Cedar Dental Group",
          admin_org_ids: [@directory_org_id],
          active_organization_id: @directory_org_id,
          active_organization_slug: "cedar-dental-group"
      }
    end

    defmodule UnavailableCustomers do
      @moduledoc false
      defdelegate decode_filter(params), to: Customers
      defdelegate encode_filter(filter), to: Customers

      def list(_opts), do: {:error, %DBConnection.ConnectionError{}}
    end

    defmodule BusyCustomers do
      @moduledoc false
      import Ecto.Query
      alias Accrue.Billing.Customer
      alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios

      defdelegate decode_filter(params), to: Customers
      defdelegate encode_filter(filter), to: Customers

      def list(opts) do
        references =
          Enum.map(AdminCatalogCustomerBillingScenarios.busy_customers(), fn {facts, _} ->
            facts.processor_id
          end)

        Customers.list_from(
          from(customer in Customer, where: customer.processor_id in ^references),
          opts
        )
      end
    end

    defp customer_query_module("read_failure"), do: UnavailableCustomers
    defp customer_query_module("busy"), do: BusyCustomers
    defp customer_query_module(_state), do: nil

    defp customer_total("busy"), do: length(busy_customers())

    defp customer_total(state) when state in ["overview", "by_payment_provider", "read_failure"],
      do: length(directory_customers())

    defp customer_total(state) when state in ["browse", "default"], do: 1
    defp customer_total(_state), do: 3

    defp customer_filter_counts("busy") do
      {on_file, missing} = Enum.split_with(busy_customers(), fn {_, saved?} -> saved? end)
      %{on_file: length(on_file), missing: length(missing)}
    end

    defp customer_filter_counts(state) when state in ["overview", "read_failure"],
      do: %{on_file: 0, missing: length(directory_customers())}

    defp customer_filter_counts("by_payment_provider"), do: %{on_file: 0, missing: 1}
    defp customer_filter_counts("default"), do: %{on_file: 0, missing: 1}
    defp customer_filter_counts("filtered_empty"), do: %{on_file: 0, missing: 0}

    defp customer_filter_counts("browse"), do: %{on_file: 0, missing: 1}

    defp customer_filter_counts("loading"),
      do: %{on_file: 0, missing: 3}

    defp customer_filter_counts("long_content"), do: %{on_file: 0, missing: 1}
    defp customer_filter_counts("duplicate_labels"), do: %{on_file: 0, missing: 2}

    defp customer_providers(state)
         when state in ["overview", "by_payment_provider", "read_failure"],
         do: Enum.map(directory_customers(), & &1.processor)

    defp customer_providers(_state), do: ["stripe"]

    defp subscription_attributes(:active), do: SubscriptionPageScenarios.attributes(:active)

    defp subscription_attributes(:scheduled_cancellation),
      do: SubscriptionPageScenarios.attributes(:scheduled_cancellation)

    defp subscription_attributes(:incomplete_evidence),
      do: SubscriptionPageScenarios.attributes(:incomplete_evidence)

    defp subscription_attributes(state), do: SubscriptionPageScenarios.attributes(:active, state)

    defp base_assigns(title, route, scope, params) do
      path = ScopedPath.build("/billing", route, scope)

      %{
        page_title: title,
        brand: AccrueAdmin.Storybook.PreviewBrand.brand(),
        theme: "system",
        csp_nonce: nil,
        brand_css_path: nil,
        assets_css_path: nil,
        assets_js_path: nil,
        admin_mount_path: "/billing",
        current_path: path,
        table_path: path,
        current_owner_scope: scope,
        active_organization_name: scope.organization_display_name,
        params: params,
        flash: %{}
      }
    end
  end
end
