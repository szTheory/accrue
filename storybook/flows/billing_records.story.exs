defmodule AccrueAdmin.Storybook.Flows.BillingRecords do
  @moduledoc "Static production compositions for ordered invoice and payment investigation."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.AdminCatalog
  alias AccrueAdmin.Storybook.AdminCatalogStory
  alias PhoenixStorybook.Stories.Variation

  @storybook_link_classes "psb psb:font-medium psb:text-indigo-600 psb:dark:text-sky-400"

  @payment_alternates [
    {"result_pending", "Refund pending"},
    {"result_failed", "Refund declined"},
    {"result_unconfirmed", "Not confirmed"},
    {"unsupported_processor", "Unsupported processor"},
    {"missing_evidence", "Missing payment evidence"},
    {"zero_refundable", "No refundable balance"},
    {"dispatching", "One-cent refund"}
  ]
  @payment_collection_examples [
    {"payment_collection_duplicate_labels", "Customers with the same name"},
    {"payment_collection_long_content", "Long payment and customer labels"}
  ]
  @invoice_alternates [
    {"invoice_detail_partial_payment", "Partially paid invoice"},
    {"invoice_detail_tax_failure", "Tax location needs attention"},
    {"invoice_detail_missing_evidence", "Invoice evidence missing"},
    {"invoice_collection_search", "Search for INV-2026-0042"},
    {"invoice_collection_send_invoice", "Invoice with a payment deadline"},
    {"invoice_collection_filtered_empty", "No matching invoices"},
    {"invoice_collection_loading", "Invoice queue loading"},
    {"invoice_collection_long_content", "Long invoice labels"},
    {"invoice_collection_duplicate_labels", "Customers with the same name"},
    {"invoice_detail_long_content", "Long invoice detail labels"}
  ]

  def doc,
    do:
      "Invoice and payment review flows with production compositions and explicit evidence limits."

  def function, do: &__MODULE__.render/1

  def navigation,
    do: [
      {:invoice_journey, "Invoice investigation", nil},
      {:payment_journey, "Payment and refund", nil}
    ]

  def variations,
    do: [
      %Variation{id: :invoice_journey, description: "Invoice investigation journey"},
      %Variation{id: :payment_journey, description: "Payment and refund investigation journey"}
    ]

  def coverage_rows do
    ["flow.invoice-investigation", "flow.payment-investigation"]
    |> Enum.flat_map(&AdminCatalogStory.coverage_rows/1)
  end

  def render(assigns) do
    flow_id = resolve_flow(assigns)
    contract = AdminCatalog.entry!(flow_id).flow_contract
    steps = Enum.map(contract.steps, &Map.put(&1, :html, render_step(&1, flow_id)))
    payment? = flow_id == "flow.payment-investigation"

    assigns =
      Phoenix.Component.assign(assigns,
        flow_id: flow_id,
        payment?: payment?,
        storybook_link_classes: @storybook_link_classes,
        payment_alternates: @payment_alternates,
        payment_collection_examples: @payment_collection_examples,
        invoice_alternates: @invoice_alternates,
        title:
          if(payment?, do: "Payment and refund investigation", else: "Invoice investigation"),
        intro:
          if(payment?,
            do:
              "Maya Patel, Riverside Dental’s billing admin, reports that a seat removed before renewal was still on the October invoice. Find the October payment, check the four seats billed at $31.60 each, and review the refund for the extra seat.",
            else:
              "Riverside Dental asks why INV-2026-0042 still has a balance. Open it from the Open invoice queue, check the recorded collection facts, then return to the same queue."
          ),
        recovery:
          if(payment?,
            do:
              "If the refund result is unclear, check the payment activity and the processor before trying again.",
            else:
              "Keep missing or stale evidence unknown. Check the responsible support or processor path, and do not infer a payment result from an invoice projection."
          ),
        return_label:
          if(payment?,
            do: "Back to Riverside Dental’s payments",
            else: "Return to the invoice queue in the same owner scope"
          ),
        steps: steps,
        return_href: AdminCatalogStory.return_story_href(contract.return_context),
        return_source_href: if(payment?, do: nil, else: invoice_collection_origin()),
        return_entry_id: contract.return_context.entry_id
      )

    ~H"""
    <section id={@flow_id} class="psb psb:space-y-6" data-flow-entry={@flow_id} data-flow-state="journey">
      <header class="psb psb:space-y-2">
        <h1 class="psb psb:text-xl psb:font-bold psb:text-slate-700 psb:dark:text-slate-300">{@title}</h1>
        <p class="psb psb:text-sm psb:text-slate-700 psb:dark:text-slate-300">{@intro}</p>
      </header>
      <nav :if={@payment?} aria-label="Payment investigation steps" class="psb psb:text-sm psb:leading-6">
        <a
          :for={step <- @steps}
          class={[@storybook_link_classes, "psb:inline-block psb:mr-3"]}
          href={"##{step.id}"}
        >
          {step.decision}
        </a>
      </nav>
      <nav :if={!@payment?} aria-label="Invoice investigation steps" class="psb psb:flex psb:flex-wrap psb:gap-x-4 psb:gap-y-2 psb:text-sm psb:leading-6">
        <a :for={step <- @steps} class={@storybook_link_classes} href={"##{step.id}"}>{step.decision}</a>
      </nav>
      <details :if={!@payment?} aria-label="Other invoice states" class="psb psb:text-sm psb:leading-6">
        <summary class="psb psb:cursor-pointer psb:font-semibold psb:text-slate-700 psb:dark:text-slate-300">
          Other invoice states
        </summary>
        <ul class="psb psb:pl-4">
          <li :for={{tab, label} <- @invoice_alternates}>
            <a class={@storybook_link_classes} href={invoice_story_href(tab)}>{label}</a>
          </li>
        </ul>
      </details>
      <details :if={@payment?} class="psb psb:text-sm psb:leading-6">
        <summary class="psb psb:cursor-pointer psb:font-semibold psb:text-slate-700 psb:dark:text-slate-300">
          Other payment and refund states
        </summary>
        <ul class="psb psb:pl-4">
          <li :for={{state, label} <- @payment_alternates}>
            <a class={@storybook_link_classes} href={payment_story_href(state)}>{label}</a>
          </li>
          <li :for={{tab, label} <- @payment_collection_examples}>
            <a class={@storybook_link_classes} href={collection_story_href(tab)}>{label}</a>
          </li>
        </ul>
      </details>
      <details :if={@payment?} class="psb psb:text-sm">
        <summary class="psb psb:cursor-pointer psb:font-medium">Payment patterns</summary>
        <nav class="psb psb:mt-2 psb:flex psb:flex-wrap psb:gap-x-4 psb:gap-y-2" aria-label="Payment patterns">
          <a class={@storybook_link_classes} href="../groups/payments/payment_overview">Payment overview</a>
          <a class={@storybook_link_classes} href="../groups/payments/fee_breakdown">Fee breakdown</a>
          <a class={@storybook_link_classes} href="../groups/payments/refunds">Refunds</a>
          <a class={@storybook_link_classes} href="../groups/payments/refund_review">Refund review</a>
          <a class={@storybook_link_classes} href="../groups/payments/refund_outcome">Refund outcome</a>
          <a class={@storybook_link_classes} href="../groups/payments/payment_activity">Payment activity</a>
          <a class={@storybook_link_classes} href="../groups/payments/payment_diagnostics">Payment diagnostics</a>
          <a class={@storybook_link_classes} href="../groups/payments/payment_data">Payment data (JSON)</a>
          <a class={@storybook_link_classes} href="../groups/payments/payment_views">Payment views</a>
          <a class={@storybook_link_classes} href="../groups/payments/active_filters">Active payment filters</a>
        </nav>
      </details>
      <ol class="psb psb:space-y-6">
        <li :for={step <- @steps} id={step.id} class="psb psb:space-y-2 psb:min-w-0" data-flow-step={step.id} data-catalog-child={step.entry_id}>
          <h2 class="psb psb:text-base psb:font-semibold psb:text-slate-700 psb:dark:text-slate-300">
            <a :if={@payment?} class={@storybook_link_classes} href={"##{step.id}"}>{step.decision}</a>
            <span :if={!@payment?}>{step.decision}</span>
          </h2>
          {Phoenix.HTML.raw(step.html)}
        </li>
      </ol>
      <section class="psb psb:space-y-2 psb:text-sm psb:text-slate-700 psb:dark:text-slate-300" aria-label="Recovery and return">
        <h2 class="psb psb:text-base psb:font-semibold">Recovery and return</h2>
        <p>{@recovery}</p>
        <a class={@storybook_link_classes} href={if(@payment?, do: @return_href, else: "#invoice-entry")} data-catalog-return={@return_entry_id} data-source-href={@return_source_href}>{@return_label}</a>
      </section>
    </section>
    """
  end

  defp resolve_flow(%{entry_id: entry_id})
       when entry_id in ["flow.invoice-investigation", "flow.payment-investigation"], do: entry_id

  defp resolve_flow(%{tab: :payment_journey}), do: "flow.payment-investigation"
  defp resolve_flow(%{tab: "payment_journey"}), do: "flow.payment-investigation"
  defp resolve_flow(_assigns), do: "flow.invoice-investigation"

  defp payment_story_href(state) do
    AdminCatalogStory.catalog_story_href(%{story_refs: ["storybook/pages/payment.story.exs"]}, %{
      "tab" => state
    })
  end

  defp collection_story_href(tab) do
    AdminCatalogStory.catalog_story_href(
      %{story_refs: ["storybook/pages/billing_records.story.exs"]},
      %{
        "tab" => tab
      }
    )
  end

  defp invoice_story_href(tab) do
    AdminCatalogStory.catalog_story_href(
      %{story_refs: ["storybook/pages/billing_records.story.exs"]},
      %{"tab" => tab}
    )
  end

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
      {"flow.invoice-investigation", "invoice-entry"} -> static_invoice_entry_links(html)
      {"flow.invoice-investigation", "invoice-review"} -> static_invoice_return_link(html)
      _ -> html
    end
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
