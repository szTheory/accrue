if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios do
    @moduledoc """
    Strict state adapters for source-backed billing catalog stories.

    Collection examples use the rollback-scoped TestRepo fixtures installed by the
    Storybook coverage owner. Detail examples are deterministic and never mount a
    LiveView or submit an action.
    """

    import Ecto.Query

    alias Accrue.Billing.Invoice
    alias Accrue.Events
    alias AccrueAdmin.ScopedPath
    alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
    alias AccrueAdmin.Storybook.PaymentPageScenarios
    alias AccrueAdmin.TestRepo

    @invoice_id "1974e493-7d34-4c90-b8f7-96bb4eeac1fe"
    @partial_invoice_id "6deca67c-d4d5-4eef-b77b-a8b3f2d063d8"
    @invoice_collection "screen.invoice.collection"
    @invoice_detail "screen.invoice.detail"
    @invoice_flow "flow.invoice-investigation"
    @payment_collection "screen.payment.collection"
    @payment_detail "screen.payment.detail"
    @payment_flow "flow.payment-investigation"

    @invoice_collection_states ~w(default search send_invoice filtered_empty loading long_content duplicate_labels)
    @invoice_detail_states ~w(default partial_payment action_review tax_failure missing_evidence boundary success long_content step_up)
    @payment_collection_states ~w(default filtered_empty loading long_content duplicate_labels)
    @payment_detail_scenarios %{
      "questioned_payment" => :questioned_payment,
      "missing_evidence" => :missing_evidence,
      "zero_refundable" => :zero_refundable,
      "fully_refunded" => :fully_refunded,
      "braintree_capability" => :braintree_capability,
      "unsupported_processor" => :unsupported_processor,
      "review_refund" => :review_refund,
      "awaiting_step_up" => :awaiting_step_up,
      "dispatching" => :dispatching,
      "result_confirmed" => :result_confirmed,
      "result_pending" => :result_pending,
      "result_failed" => :result_failed,
      "result_unconfirmed" => :result_unconfirmed,
      "long_content" => :long_content
    }

    @payment_detail_states Map.keys(@payment_detail_scenarios)

    @doc "Validates a supported catalog record and state."
    def attributes(entry_id, state) when is_binary(entry_id) do
      state = to_string(state)

      case {entry_id, state} do
        {@invoice_collection, state} when state in @invoice_collection_states ->
          %{entry_id: entry_id, state: state, proof_lane: "TestRepo-backed InvoicesLive.render/1"}

        {@invoice_detail, state} when state in @invoice_detail_states ->
          %{entry_id: entry_id, state: state, proof_lane: "InvoiceLive.render/1 static fixture"}

        {@invoice_flow, "journey"} ->
          %{entry_id: entry_id, state: state, proof_lane: "static ordered invoice compositions"}

        {@payment_collection, state} when state in @payment_collection_states ->
          %{entry_id: entry_id, state: state, proof_lane: "TestRepo-backed ChargesLive.render/1"}

        {@payment_detail, state} when state in @payment_detail_states ->
          PaymentPageScenarios.attributes(payment_scenario(state))

        {@payment_flow, "journey"} ->
          %{
            entry_id: entry_id,
            state: state,
            proof_lane: "static ordered payment/refund compositions"
          }

        _ ->
          raise ArgumentError, "unsupported billing catalog state #{inspect({entry_id, state})}"
      end
    end

    @doc "Returns deterministic assigns for the real production renderers."
    def assigns!(entry_id, state) when is_binary(entry_id) do
      _validated = attributes(entry_id, state)
      scope = AdminCatalogCustomerBillingScenarios.owner_scope()
      mount_path = "/billing"

      case {entry_id, to_string(state)} do
        {@invoice_collection, state} when state in @invoice_collection_states ->
          params = collection_params(state, "invoices")
          path = ScopedPath.build(mount_path, "/invoices", scope, params)
          table_path = ScopedPath.build(mount_path, "/invoices", scope)

          %{
            brand: default_brand(),
            current_path: path,
            admin_mount_path: mount_path,
            page_title: "Invoices",
            theme: "system",
            active_organization_name: scope.organization_display_name,
            current_owner_scope: scope,
            params: params,
            table_path: table_path,
            summary: invoice_summary(scope),
            flash: %{}
          }

        {@invoice_detail, state} when state in @invoice_detail_states ->
          invoice_id = if state == "partial_payment", do: @partial_invoice_id, else: @invoice_id

          invoice =
            TestRepo.get!(Invoice, invoice_id)
            |> TestRepo.preload([:customer, :items])
            |> detail_invoice(state)

          queue_origin =
            ScopedPath.build(mount_path, "/invoices", scope, %{"status" => "open"})

          return =
            ScopedPath.return_destination(
              mount_path,
              queue_origin,
              scope,
              invoice.customer_id,
              "/invoices"
            )

          path = ScopedPath.build(mount_path, "/invoices/#{invoice.id}", scope)
          load_activity? = state == "partial_payment"

          %{
            brand: default_brand(),
            current_path: path,
            admin_mount_path: mount_path,
            page_title: "Invoice",
            theme: "system",
            active_organization_name: scope.organization_display_name,
            current_owner_scope: scope,
            current_admin: scope.current_admin,
            invoice: invoice,
            customer: invoice.customer,
            line_items: invoice.items,
            new_item_form:
              Phoenix.Component.to_form(%{
                "description" => "",
                "amount_minor" => "",
                "currency" => invoice.currency
              }),
            events: [],
            generated_pdf_filename: nil,
            generated_pdf_href: nil,
            drawer_action_type: if(state == "action_review", do: "void", else: nil),
            pending_action: invoice_pending_action(invoice, state),
            pending_remove_item: nil,
            raw_json_loaded?: false,
            related_items: related_items(invoice, mount_path, scope, return.path),
            return_label: return.label,
            return_path: return.path,
            step_up_challenge:
              if(state == "step_up",
                do: %{
                  kind: :totp,
                  message:
                    AccrueAdmin.Copy.Invoice.invoice_step_up_challenge_message(
                      "void",
                      invoice.id
                    )
                },
                else: nil
              ),
            step_up_error: nil,
            step_up_pending: state == "step_up",
            flashes: [],
            timeline_events:
              if(load_activity?,
                do: Events.timeline_for("Invoice", invoice.id, limit: 25),
                else: []
              ),
            timeline_events_loaded?: load_activity?
          }

        {@invoice_flow, "journey"} ->
          %{}

        {@payment_collection, state} when state in @payment_collection_states ->
          path = ScopedPath.build(mount_path, "/payments", scope)
          total_count = if state == "default", do: 2, else: 4

          %{
            brand: default_brand(),
            current_path: path,
            admin_mount_path: mount_path,
            page_title: "Payments",
            theme: "system",
            storybook_query_module: if(state == "default", do: __MODULE__.OrdinaryPayments),
            active_organization_name: scope.organization_display_name,
            current_owner_scope: scope,
            params: collection_params(state, "payments"),
            table_path: path,
            summary: %{
              succeeded_count: total_count,
              fees_settled_count: 2,
              refunded_count: 0,
              total_count: total_count
            },
            flash: %{}
          }

        {@payment_detail, state} when state in @payment_detail_states ->
          PaymentPageScenarios.assigns!(payment_scenario(state))
          |> Map.put(:storybook_static_preview?, true)

        {@payment_flow, "journey"} ->
          %{}
      end
    end

    def invoice_id, do: @invoice_id
    def partial_invoice_id, do: @partial_invoice_id

    defp invoice_summary(scope) do
      counts =
        from(invoice in Invoice,
          join: customer in assoc(invoice, :customer),
          where:
            customer.owner_type == "Organization" and
              customer.owner_id == ^scope.organization_id,
          group_by: invoice.status,
          select: {invoice.status, count(invoice.id)}
        )
        |> TestRepo.all()
        |> Map.new()

      %{
        open_count: Map.get(counts, :open, 0),
        paid_count: Map.get(counts, :paid, 0),
        uncollectible_count: Map.get(counts, :uncollectible, 0),
        total_count: Enum.reduce(counts, 0, fn {_status, count}, total -> total + count end)
      }
    end

    defp collection_params("filtered_empty", _resource),
      do: %{"view" => "all", "q" => "jamie@riverside-dental.example"}

    defp collection_params("send_invoice", "invoices"),
      do: %{"q" => "INV-2026-0043"}

    defp collection_params("search", "invoices"),
      do: %{"status" => "open", "q" => "INV-2026-0042"}

    defp collection_params("loading", resource),
      do: %{"view" => "all", "phase197_state" => "loading-skeleton", "resource" => resource}

    defp collection_params("long_content", "payments"),
      do: %{"view" => "all", "q" => "ch_phase257-payment_"}

    defp collection_params("long_content", _resource), do: %{"view" => "all"}

    defp collection_params("duplicate_labels", _resource),
      do: %{"view" => "all", "q" => "Riverside Dental"}

    defp collection_params("default", "invoices"), do: %{"status" => "open"}

    defp collection_params("default", "payments") do
      name = AdminCatalogCustomerBillingScenarios.ordinary_investigation_fixture().customer.name
      %{"view" => "all", "q" => name}
    end

    defmodule OrdinaryPayments do
      @moduledoc false
      @behaviour AccrueAdmin.Queries.Behaviour

      alias AccrueAdmin.Queries.Charges
      alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios

      defdelegate decode_filter(params), to: Charges
      defdelegate encode_filter(filter), to: Charges

      def list(opts), do: opts |> for_sample_customer() |> Charges.list()
      def count_newer_than(opts), do: opts |> for_sample_customer() |> Charges.count_newer_than()

      defp for_sample_customer(opts) do
        customer_id =
          AdminCatalogCustomerBillingScenarios.ordinary_investigation_fixture().customer.id

        Keyword.update(
          opts,
          :filter,
          %{customer_id: customer_id},
          &Map.put(&1, :customer_id, customer_id)
        )
      end
    end

    defp detail_invoice(invoice, "tax_failure") do
      Map.merge(invoice, %{
        status: :draft,
        automatic_tax: true,
        automatic_tax_disabled_reason: "finalization_requires_location_inputs",
        last_finalization_error_code: "customer_tax_location_invalid"
      })
    end

    defp detail_invoice(invoice, "missing_evidence"),
      do:
        Map.merge(invoice, %{
          processor_id: nil,
          collection_method: "send_invoice",
          last_stripe_event_ts: nil,
          last_stripe_event_id: nil,
          data: %{}
        })

    defp detail_invoice(invoice, "boundary"),
      do:
        Map.merge(invoice, %{
          amount_due_minor: 1,
          amount_remaining_minor: 1,
          amount_paid_minor: 0,
          total_minor: 1
        })

    defp detail_invoice(invoice, "success"),
      do:
        Map.merge(invoice, %{
          status: :paid,
          amount_due_minor: 12_500,
          amount_remaining_minor: 0,
          amount_paid_minor: 12_500,
          total_minor: 12_500,
          paid_at: ~U[2025-03-08 12:00:00Z]
        })

    defp detail_invoice(invoice, "long_content") do
      customer =
        Map.put(
          invoice.customer,
          :name,
          "<script>phase257-invoice 顧客🧾" <> String.duplicate("契約🧾", 18) <> "</script>"
        )

      Map.merge(invoice, %{
        number: "INV-" <> String.duplicate("顧客🧾-", 18),
        processor_id: "in_" <> String.duplicate("顧客🧾-", 18),
        customer: customer
      })
    end

    defp detail_invoice(invoice, _state), do: invoice

    defp invoice_pending_action(invoice, "action_review"),
      do: %{
        type: "void",
        source_event_id: nil,
        reviewed_amount_minor: invoice.amount_due_minor,
        reviewed_currency: invoice.currency
      }

    defp invoice_pending_action(_invoice, _state), do: nil

    defp payment_scenario(state), do: Map.fetch!(@payment_detail_scenarios, state)

    defp related_items(invoice, mount_path, scope, return_path) do
      [
        %{
          icon: :users,
          label: "Customer",
          value: invoice.customer.name,
          href:
            ScopedPath.build(mount_path, "/customers/#{invoice.customer_id}", scope, %{
              "return_to" => return_path
            })
        },
        %{
          icon: :payments,
          label: "Payments for this customer",
          href:
            ScopedPath.build(mount_path, "/payments", scope, %{
              "customer_id" => invoice.customer_id,
              "return_to" => return_path
            })
        },
        %{
          icon: :events,
          label: "Invoice events",
          href:
            ScopedPath.build(mount_path, "/events", scope, %{
              "subject_type" => "Invoice",
              "subject_id" => invoice.id
            })
        }
      ]
    end

    defp default_brand do
      AccrueAdmin.Storybook.PreviewBrand.brand()
    end
  end
end
