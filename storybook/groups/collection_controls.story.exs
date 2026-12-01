defmodule AccrueAdmin.Storybook.Groups.CollectionControls do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Components.{DataTable, EmptyState, FilterChipBar}
  alias AccrueAdmin.Storybook.PreviewSurface

  @search %{
    id: :q,
    label: "Search",
    type: :search,
    placeholder: "Invoice number, customer name, or ID"
  }
  @collection %{
    id: :collection_method,
    label: "Collection method",
    type: :select,
    secondary: true,
    all_label: "All collection methods",
    options: [{"charge_automatically", "Auto-charge"}, {"send_invoice", "Send invoice"}]
  }

  def navigation do
    [
      {:search, "Search only", nil},
      {:views, "View switch", nil},
      {:more, "More filters", nil},
      {:filtered, "Active filter", nil},
      {:no_matches, "No matches", nil}
    ]
  end

  def render(assigns) do
    tab = to_string(assigns[:tab])
    {fields, params, items, count, open?} = specimen(tab)

    assigns =
      assign(assigns,
        fields: fields,
        params: params,
        items: items,
        count: count,
        open?: open?,
        show_views?: tab == "views"
      )

    ~H"""
    <PreviewSurface.preview_surface>
      <div class="ax-stack-md">
        <DataTable.filter_toolbar
          id="collection-controls"
          path="?tab=search"
          filter_fields={@fields}
          filter_params={@params}
          filters_open={@open?}
          show_clear?={false}
          static_preview?
        >
          <:primary_controls :if={@show_views?}>
            <div class="ax-data-table-filter">
              <span class="ax-label" aria-hidden="true">View</span>
              <DataTable.view_nav
                label="Invoice view"
                items={[%{label: "Needs collection", current: false}, %{label: "All invoices", current: true}]}
                variant={:segmented}
                static_preview?
              />
            </div>
          </:primary_controls>
        </DataTable.filter_toolbar>
        <FilterChipBar.filter_chip_bar
          :if={@count || @items != []}
          label="Invoice results"
          items={@items}
          result_count={@count}
          result_label={{"invoice", "invoices"}}
          compact
        />
        <EmptyState.empty_state
          :if={is_nil(@count)}
          icon={:inbox}
          title="No invoices found"
          body="Try a different search or change the filters."
          class="ax-card"
        />
      </div>
    </PreviewSurface.preview_surface>
    """
  end

  defp specimen("more"), do: {[@search, @collection], %{}, [], 4, true}

  defp specimen("filtered") do
    method = %{
      id: :collection_method,
      label: "Collection method",
      value: "Auto-charge",
      remove_href: "?tab=more"
    }

    {[@search, @collection], %{"collection_method" => "charge_automatically"}, [method], 3, false}
  end

  defp specimen("no_matches"), do: {[@search], %{"q" => "INV-2026-0098"}, [], nil, false}
  defp specimen(_state), do: {[@search], %{}, [], 4, false}
end
