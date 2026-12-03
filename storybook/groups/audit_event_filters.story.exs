defmodule AccrueAdmin.Storybook.Groups.AuditEventFilters do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Live.EventsLive
  alias AccrueAdmin.Storybook.PreviewSurface

  @summary %{total_count: 7, admin_count: 2}

  def navigation do
    [
      {:default, "All events", nil},
      {:expanded, "More filters open", nil},
      {:invoice_paid, "Paid invoices", nil},
      {:admin_actions, "Admin actions", nil},
      {:no_match, "No matching events", nil},
      {:record_id, "Linked record", nil}
    ]
  end

  def render(assigns) do
    {params, count, open?} = example(to_string(assigns[:tab]))
    assigns = assign(assigns, params: params, count: count, open?: open?, summary: @summary)

    ~H"""
    <PreviewSurface.preview_surface>
      <div class="ax-stack-sm">
        <EventsLive.event_filters
          id="storybook-audit-filters"
          path="?tab=default"
          params={@params}
          static_preview?
          filters_open={@open?}
          summary={@summary}
        />
        <EventsLive.event_filter_results count={@count} />
      </div>
    </PreviewSurface.preview_surface>
    """
  end

  defp example("expanded"), do: {%{}, 7, true}

  defp example("invoice_paid"),
    do: {%{"type" => "invoice.paid", "subject_type" => "Invoice"}, 1, true}

  defp example("admin_actions"), do: {%{"actor_type" => "admin"}, 2, false}

  defp example("no_match"),
    do: {%{"source_webhook_event_id" => "evt_1R9mK4pQ7vL2nT6hC8dN"}, 0, true}

  defp example("record_id"),
    do:
      {%{"subject_type" => "Invoice", "subject_id" => "45dee226-7bd3-4d84-8c5c-7883eb488a9f"}, 1,
       false}

  defp example(_), do: {%{}, 7, false}
end
