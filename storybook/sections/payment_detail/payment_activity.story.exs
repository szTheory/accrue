defmodule AccrueAdmin.Storybook.Sections.PaymentDetail.PaymentActivity do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.PreviewSurface

  alias AccrueAdmin.Live.ChargeLive
  alias AccrueAdmin.Storybook.PaymentPageScenarios
  alias PhoenixStorybook.Stories.Variation

  @examples [
    {:recorded, "Payment and refund recorded"},
    {:result_pending, "Refund pending"},
    {:result_failed, "Refund declined"},
    {:result_unconfirmed, "Refund outcome unconfirmed"},
    {:empty, "No recorded activity"},
    {:loading, "Loading activity"},
    {:activity_error, "Activity could not load"},
    {:fees_finalized, "Processing fees finalized"},
    {:long_event_type, "Unfamiliar event type"}
  ]

  def doc, do: "A payment’s recorded events in chronological order."
  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@examples, fn {id, label} -> {id, label, nil} end)

  def variations,
    do: Enum.map(@examples, fn {id, label} -> %Variation{id: id, description: label} end)

  def render(assigns) do
    tab = to_string(assigns[:tab])
    sample = tab |> specimen() |> PaymentPageScenarios.assigns!()

    assigns =
      assign(assigns,
        sample: sample,
        events: events(tab, sample),
        events_link: Enum.find(sample.related_items, &(&1.label == "Charge events")),
        loading?: tab == "loading",
        error?: tab == "activity_error"
      )

    ~H"""
    <PreviewSurface.preview_surface>
      <ChargeLive.payment_activity
        events={@events}
        refunds={@sample.refunds}
        customer={@sample.customer}
        events_link={@events_link}
        loading?={@loading?}
        error?={@error?}
        preview?
      />
    </PreviewSurface.preview_surface>
    """
  end

  defp events("fees_finalized", sample) do
    [payment | _] = sample.timeline_events

    sample.timeline_events ++
      [
        %{
          payment
          | id: "evt_N7xP4sT2qU9mK6",
            type: "charge.fees_settled",
            inserted_at: sample.charge.fees_settled_at
        }
      ]
  end

  # A Stripe event key exercises the fallback independently of Accrue's
  # current payment ledger emitters.
  defp events("long_event_type", sample) do
    [payment | _] = sample.timeline_events
    [%{payment | type: "charge.captured"}]
  end

  defp events(_tab, sample), do: sample.timeline_events

  defp specimen("empty"), do: :missing_evidence
  defp specimen(tab) when tab in ["fees_finalized", "long_event_type"], do: :questioned_payment
  defp specimen("result_pending"), do: :result_pending
  defp specimen("result_failed"), do: :result_failed
  defp specimen("result_unconfirmed"), do: :result_unconfirmed
  defp specimen(_), do: :result_confirmed
end
