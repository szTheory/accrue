defmodule AccrueAdmin.Storybook.Groups.Payments.ActiveFilters do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Components.{DataTable, FilterChipBar}
  alias AccrueAdmin.Storybook.{PaymentInvestigationHistory, PreviewSurface}
  alias Phoenix.LiveView.JS
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:search, "Customer search"},
    {:multiple, "Search and date range"},
    {:long_value, "Long billing email"},
    {:empty, "No active filters"}
  ]

  def doc, do: "Payment results with active values shown in the filters."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    tab = to_string(assigns[:tab])
    params = specimen(tab)

    assigns =
      assign(assigns,
        tab: tab,
        params: params,
        count: PaymentInvestigationHistory.count_matching(filter: PaymentInvestigationHistory.decode_filter(params)),
        rows: Jason.encode!(PaymentInvestigationHistory.filter_preview_rows()),
        fields: fields()
      )

    ~H"""
    <PreviewSurface.preview_surface>
      <div
        id={"payment-filter-preview-#{@tab}"}
        class="ax-stack-md"
        phx-hook="StorybookPaymentFilters"
        data-payments={@rows}
      >
        <DataTable.filter_toolbar
          id={"payment-filter-example-#{@tab}"}
          path={"?tab=#{@tab}"}
          filter_fields={@fields}
          filter_params={@params}
          filter_event={JS.dispatch("storybook:payment-filter")}
          filters_open={Map.has_key?(@params, "recorded_from")}
          show_clear?={false}
        />
        <FilterChipBar.result_count count={@count} labels={{"payment", "payments"}} />
      </div>
    </PreviewSurface.preview_surface>
    """
  end

  defp fields do
    [
      %{id: :q, label: "Search", placeholder: "Customer name, email, customer ID, or payment ID"},
      %{id: :recorded_from, label: "Recorded from", type: :date, secondary: true},
      %{id: :recorded_through, label: "Recorded through", type: :date, secondary: true}
    ]
  end

  defp specimen("multiple"),
    do: %{"q" => "Riverside Dental", "recorded_from" => "2026-10-01", "recorded_through" => "2026-10-31"}

  defp specimen("long_value"),
    do: %{"q" => "billing@brookline-pediatric-dentistry.example"}

  defp specimen("empty"), do: %{}
  defp specimen(_), do: %{"q" => "Riverside Dental"}
end
