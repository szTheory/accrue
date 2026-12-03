defmodule AccrueAdmin.Storybook.Components.FilterField do
  @moduledoc false
  use PhoenixStorybook.Story, :component

  alias AccrueAdmin.Components.DataTable
  alias PhoenixStorybook.Stories.Variation

  def function, do: &DataTable.filter_field/1

  def template do
    """
    <div class="ax-data-table-filters ax-data-table-filters-compact">
      <.psb-variation/>
    </div>
    """
  end

  def variations do
    search = %{
      id: :q,
      type: :search,
      label: "Search",
      placeholder: "Event type or record ID"
    }

    actor = %{
      id: :actor_type,
      type: :select,
      label: "Recorded by",
      all_label: "Anyone",
      options: [{"admin", "Admin"}, {"webhook", "Webhook"}]
    }

    record = %{
      id: :subject_type,
      type: :datalist,
      label: "Record type",
      options: ["Customer", "Subscription", "Invoice", "Charge"]
    }

    webhook = %{id: :source_webhook_event_id, label: "Linked webhook ID", placeholder: "evt_…"}

    live_mode = %{
      id: :livemode,
      type: :segmented,
      label: "Live mode",
      options: [{"", "All"}, {"true", "Live"}, {"false", "Test"}]
    }

    validity = %{
      id: :valid,
      type: :segmented,
      label: "Validity",
      options: [{"", "All (6)"}, {"true", "Valid (1)"}, {"false", "Invalid (5)"}]
    }

    [
      example(:coupon_validity, "Coupon validity", validity, "true"),
      example(:search, "Empty event search", search),
      example(:search_with_value, "Search by event type", search, "invoice.paid"),
      example(:actor, "Recorded by anyone", actor),
      example(:actor_selected, "Recorded by a webhook", actor, "webhook"),
      example(:record_type, "Invoice record type", record, "Invoice"),
      example(:webhook_id, "Linked webhook ID", webhook, "evt_1Qv8Mn2Kp6Lr4Tx9"),
      example(:live_mode, "Webhook test deliveries", live_mode, "false")
    ]
  end

  defp example(id, description, field, value \\ nil) do
    %Variation{
      id: id,
      description: description,
      attributes: %{id: "event-filter-#{id}", field: field, value: value}
    }
  end
end
