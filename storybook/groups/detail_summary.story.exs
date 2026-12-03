defmodule AccrueAdmin.Storybook.Groups.DetailSummary do
  use PhoenixStorybook.Story, :component
  use Phoenix.Component

  alias AccrueAdmin.Components.{Button, Detail, StatusBadge}
  alias AccrueAdmin.Storybook.PreviewSurface
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.detail_summary/1
  def template, do: PreviewSurface.variation_template(width: :full)
  def layout, do: :one_column

  def doc do
    "Place record actions in the same row below the facts, whether there is one action or several."
  end

  def variations do
    [
      %Variation{
        id: :read_only,
        description: "Coupon summary without actions",
        attributes: %{
          title: "Annual discount",
          status: :invalid,
          status_label: "Invalid",
          tone: "amber",
          fields: [
            %{label: "Discount", value: "$15.00"},
            %{label: "Duration", value: "12 months after it’s applied"}
          ]
        }
      },
      %Variation{
        # Preserve the existing Storybook link to this example.
        id: :heading_action,
        description: "A webhook with one primary action",
        attributes: %{
          title: "Invoice payment failed",
          status: :dead,
          status_label: "Retries exhausted",
          tone: "amber",
          fields: [
            %{label: "Endpoint", value: "Stripe account"},
            %{label: "Last error", value: "Connection timed out while processing the event"}
          ],
          actions: [%{label: "Replay webhook", variant: "primary"}]
        }
      },
      %Variation{
        id: :actions_below_facts,
        description: "An invoice with several actions",
        attributes: %{
          title: "INV-2026-0042",
          status: :open,
          status_label: "Open",
          fields: [
            %{label: "Customer", value: "Riverside Dental"},
            %{label: "Amount remaining", value: "$125.00"},
            %{label: "Collection method", value: "Auto-charge"}
          ],
          actions: [
            %{label: "Pay invoice", variant: "primary"},
            %{label: "Documents", variant: "secondary"},
            %{label: "Void invoice", variant: "danger"}
          ]
        }
      }
    ]
  end

  attr(:title, :string, required: true)
  attr(:status, :atom, required: true)
  attr(:status_label, :string, required: true)
  attr(:tone, :string, default: nil)
  attr(:fields, :list, required: true)
  attr(:actions, :list, default: [])

  def detail_summary(assigns) do
    ~H"""
    <Detail.summary_card title={@title}>
      <:status>
        <StatusBadge.status_badge status={@status} label={@status_label} tone={@tone} />
      </:status>
      <:facts>
        <Detail.detail_field_list fields={@fields} />
      </:facts>
      <:actions :if={@actions != []}>
        <Button.button :for={action <- @actions} variant={action.variant}>{action.label}</Button.button>
      </:actions>
    </Detail.summary_card>
    """
  end
end
