if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios do
    @moduledoc """
    Strict state adapters for source-backed billing catalog stories.

    Collection examples use the rollback-scoped TestRepo fixtures installed by the
    Storybook coverage owner. Detail examples are deterministic and never mount a
    LiveView or submit an action.
    """

    alias Accrue.Billing.Invoice
    alias AccrueAdmin.ScopedPath
    alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
    alias AccrueAdmin.TestRepo

    @invoice_id "00000000-0000-0000-0000-000000002567"
    @invoice_collection "screen.invoice.collection"
    @invoice_detail "screen.invoice.detail"
    @invoice_flow "flow.invoice-investigation"

    @doc "Validates a supported catalog record and state."
    def attributes(entry_id, state) when is_binary(entry_id) do
      state = to_string(state)

      case {entry_id, state} do
        {@invoice_collection, "default"} ->
          %{entry_id: entry_id, state: state, proof_lane: "TestRepo-backed InvoicesLive.render/1"}

        {@invoice_detail, "default"} ->
          %{entry_id: entry_id, state: state, proof_lane: "InvoiceLive.render/1 static fixture"}

        {@invoice_flow, "journey"} ->
          %{entry_id: entry_id, state: state, proof_lane: "static ordered invoice compositions"}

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
        {@invoice_collection, "default"} ->
          path = ScopedPath.build(mount_path, "/invoices", scope)

          %{
            brand: default_brand(),
            current_path: path,
            admin_mount_path: mount_path,
            page_title: "Invoices",
            theme: "system",
            active_organization_name: scope.organization_display_name,
            current_owner_scope: scope,
            params: %{"status" => "open,uncollectible"},
            table_path: path,
            summary: %{open_count: 1, paid_count: 0, uncollectible_count: 0, total_count: 1},
            flash: %{}
          }

        {@invoice_detail, "default"} ->
          invoice = TestRepo.get!(Invoice, @invoice_id) |> TestRepo.preload([:customer, :items])

          return =
            ScopedPath.return_destination(
              mount_path,
              nil,
              scope,
              invoice.customer_id,
              "/invoices"
            )

          path = ScopedPath.build(mount_path, "/invoices/#{invoice.id}", scope)

          %{
            brand: default_brand(),
            current_path: path,
            admin_mount_path: mount_path,
            page_title: "Invoice",
            theme: "system",
            active_organization_name: scope.organization_display_name,
            current_owner_scope: scope,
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
            drawer_action_type: nil,
            pending_action: nil,
            pending_remove_item: nil,
            raw_json_loaded?: false,
            related_items: related_items(invoice, mount_path, scope, return.path),
            return_label: return.label,
            return_path: return.path,
            step_up_challenge: nil,
            step_up_error: nil,
            step_up_pending: false,
            flashes: [],
            timeline_events: [],
            timeline_events_loaded?: false
          }

        {@invoice_flow, "journey"} ->
          %{}
      end
    end

    def invoice_id, do: @invoice_id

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
      %{
        app_name: "Billing",
        logo_url: nil,
        accent_hex: "#5D79F6",
        accent_contrast_hex: "#FAFBFC"
      }
    end
  end
end
