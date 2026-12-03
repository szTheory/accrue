defmodule AccrueAdmin.Storybook.Flows.BillingRecords do
  @moduledoc "Static production compositions for ordered invoice and payment investigation."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @step_copy %{
    "invoice-entry" =>
      {"Find INV-2026-0042 in invoices needing collection",
       "Start with the Open queue and match the invoice number and customer. Open Riverside Dental’s row to check the balance."},
    "invoice-review" =>
      {"Review Riverside Dental’s $125.00 open balance",
       "Confirm the amount remaining and what was paid. The line items show the scheduling and booking charges; check Activity for any recorded collection attempt."},
    "payment-browse" =>
      {"Open Payments",
       "Choose Payments in the sidebar to see the latest payments across practices."},
    "payment-entry" =>
      {"Find Riverside Dental’s October payment",
       "Search for Riverside Dental. Match the October date and $126.40 amount before opening the payment."},
    "payment-review" =>
      {"Check why the October payment was $126.40",
       "Match the payment to the October invoice. It shows four seats at $31.60 each. Once you’ve confirmed the extra seat, choose Refund charge."},
    "refund-request" =>
      {"Enter the amount and reason",
       "Replace the $101.40 available balance with $31.60 for the extra seat. Select Requested by customer and choose Confirm refund. If asked, verify your identity."},
    "refund-result" =>
      {"Check whether the refund went through",
       "Read the confirmation, then choose View refunds to see the new entry before replying to Maya."}
  }

  def function, do: &__MODULE__.render/1

  def variations,
    do: [
      %Variation{id: :invoice_journey, description: "Invoice investigation journey"},
      %Variation{id: :payment_journey, description: "Payment and refund investigation journey"}
    ]

  def coverage_rows do
    ["flow.invoice-investigation", "flow.payment-investigation"]
    |> Enum.flat_map(&AdminCatalogStory.coverage_rows/1)
  end

  def render(%{tab: nil} = assigns),
    do: AccrueAdmin.Storybook.FlowStory.render_group(assigns, "billing_records")

  def render(assigns) do
    flow_id = resolve_flow(assigns)
    contract = AdminCatalog.entry!(flow_id).flow_contract

    steps =
      Enum.map(contract.steps, fn step ->
        step
        |> AdminCatalogStory.describe_flow_step(@step_copy)
        |> Map.put(:html, render_step(step, flow_id))
      end)

    payment? = flow_id == "flow.payment-investigation"

    assigns =
      Phoenix.Component.assign(assigns,
        flow_id: flow_id,
        payment?: payment?,
        title:
          if(payment?, do: "Payment and refund investigation", else: "Invoice investigation"),
        intro:
          if(payment?,
            do:
              "Maya Patel, Riverside Dental’s billing admin, reports that a seat removed before renewal was still on the October invoice. Find the October payment, check the four seats billed at $31.60 each, and refund the extra seat.",
            else:
              "Riverside Dental asks what makes up the $125.00 balance on INV-2026-0042. Open the invoice, check its line items and collection method, then return to the queue."
          ),
        recovery:
          if(payment?,
            do:
              "If the refund result is unclear, check the payment activity and the processor before trying again.",
            else: "If the balance is unclear, check Activity for a recorded payment attempt."
          ),
        return_label:
          if(payment?,
            do: nil,
            else: "Back to Riverside Dental’s invoice queue"
          ),
        steps: steps,
        return_context: contract.return_context,
        return_href: if(!payment?, do: "#invoice-entry"),
        return_source_href: if(payment?, do: nil, else: invoice_collection_origin())
      )

    ~H"""
    <AdminCatalogStory.flow_walkthrough
      entry_id={@flow_id}
      title={@title}
      intro={@intro}
      steps={@steps}
      steps_label={if(@payment?, do: "Payment investigation steps", else: "Invoice investigation steps")}
      return_context={@return_context}
      return_href={@return_href}
      return_label={@return_label}
      return_source_href={@return_source_href}
      show_return_link?={!@payment?}
      recovery={@recovery}
    />
    """
  end

  defp resolve_flow(%{entry_id: entry_id})
       when entry_id in ["flow.invoice-investigation", "flow.payment-investigation"], do: entry_id

  defp resolve_flow(%{tab: :payment_journey}), do: "flow.payment-investigation"
  defp resolve_flow(%{tab: "payment_journey"}), do: "flow.payment-investigation"
  defp resolve_flow(_assigns), do: "flow.invoice-investigation"

  defp invoice_collection_origin do
    owner_scope =
      AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios.owner_scope()

    AccrueAdmin.ScopedPath.build(
      "/billing",
      "/invoices",
      owner_scope,
      %{"status" => "open"}
    )
  end

  defp render_step(%{id: step_id, entry_id: entry_id, state: state}, flow_id) do
    html =
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AdminCatalogStory.render/1,
        %{
          entry_id: entry_id,
          state: state,
          static_flow_step: true,
          flow_entry_id: flow_id,
          flow_step_id: step_id
        },
        []
      )

    case {flow_id, step_id} do
      {"flow.invoice-investigation", "invoice-entry"} ->
        static_invoice_entry_links(html)

      {"flow.invoice-investigation", "invoice-review"} ->
        static_invoice_return_link(html)

      {"flow.payment-investigation", step} when step in ["payment-browse", "payment-entry"] ->
        static_payment_rows(html)

      _ ->
        html
    end
  end

  defp static_payment_rows(html) do
    payment_path =
      "/billing/payments/#{AccrueAdmin.Storybook.PaymentPageScenarios.payment_fixture().id}"

    html
    |> Floki.parse_document!()
    |> Floki.traverse_and_update(fn
      {"a", attrs, children} = node ->
        role = List.keyfind(attrs, "data-role", 0)
        {"href", href} = List.keyfind(attrs, "href", 0, {"href", ""})

        cond do
          role == {"data-role", "payment-detail-link"} and URI.parse(href).path == payment_path ->
            {"a", List.keystore(attrs, "href", 0, {"href", "#payment-review"}), children}

          role in [{"data-role", "payment-detail-link"}, {"data-role", "payment-customer-link"}] ->
            {"span",
             Enum.reject(attrs, fn {key, _} -> key in ["href", "class", "aria-label"] end),
             children}

          true ->
            node
        end

      node ->
        node
    end)
    |> Floki.raw_html()
  end

  defp static_invoice_entry_links(html) do
    invoice_id =
      AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.invoice_id()

    html
    |> Floki.parse_document!()
    |> Floki.traverse_and_update(fn
      {"a", attrs, children} = node ->
        case List.keyfind(attrs, "href", 0) do
          {"href", source_href} ->
            uri = URI.parse(source_href)
            query = URI.decode_query(uri.query || "")

            if uri.path == "/billing/invoices/#{invoice_id}" and
                 query["org"] == "storybook-customer-billing" and
                 query["return_to"] do
              attrs =
                attrs
                |> List.keystore("href", 0, {"href", "#invoice-review"})
                |> List.keystore("data-source-href", 0, {"data-source-href", source_href})
                |> List.keystore("data-static-action", 0, {"data-static-action", "invoice-entry"})

              {"a", attrs, children}
            else
              node
            end

          _ ->
            node
        end

      node ->
        node
    end)
    |> Floki.raw_html()
  end

  defp static_invoice_return_link(html) do
    html
    |> Floki.parse_document!()
    |> Floki.traverse_and_update(fn
      {"a", attrs, children} = node ->
        case List.keyfind(attrs, "href", 0) do
          {"href", source_href} ->
            uri = URI.parse(source_href)
            query = URI.decode_query(uri.query || "")

            if uri.path == "/billing/invoices" and
                 query["org"] == "storybook-customer-billing" and
                 query["status"] == "open" do
              attrs =
                attrs
                |> List.keystore("href", 0, {"href", "#invoice-entry"})
                |> List.keystore("data-source-href", 0, {"data-source-href", source_href})
                |> List.keystore(
                  "data-static-action",
                  0,
                  {"data-static-action", "invoice-return"}
                )

              {"a", attrs, children}
            else
              node
            end

          _ ->
            node
        end

      node ->
        node
    end)
    |> Floki.raw_html()
  end
end
