defmodule AccrueAdmin.Storybook.Components.PageHeader do
  @moduledoc """
  Focused Storybook coverage for the Phase 196 PageHeader slot contract.
  """

  use PhoenixStorybook.Story, :component

  alias AccrueAdmin.Storybook.PreviewSurface
  use Phoenix.Component

  alias AccrueAdmin.Components.DataTable
  alias AccrueAdmin.Components.PageHeader
  alias AccrueAdmin.Components.StatStrip
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.page_header_story/1

  def template, do: PreviewSurface.variation_template()

  def variations do
    if Code.ensure_loaded?(AccrueAdmin.Components.PageHeader) do
      [
        %Variation{
          id: :default,
          description: "Subscription overview",
          attributes: %{state: :default}
        },
        %Variation{
          id: :actions,
          description: "Find a customer or view all subscriptions",
          attributes: %{state: :actions}
        },
        %Variation{
          id: :stat_strip,
          description: "Subscription status at a glance",
          attributes: %{state: :stat_strip}
        },
        %Variation{
          id: :filter_toolbar,
          description: "Find subscriptions by customer and status",
          attributes: %{state: :filter_toolbar}
        },
        %Variation{
          id: :long_content,
          description: "Review a customer’s overdue payments",
          attributes: %{state: :long_content}
        },
        %Variation{
          id: :combined_controls,
          description: "Review a customer’s at-risk subscriptions",
          attributes: %{state: :combined_controls}
        }
      ]
    else
      []
    end
  end

  def page_header_story(assigns) do
    assigns =
      assigns
      |> Phoenix.Component.assign_new(:state, fn -> :default end)
      |> Phoenix.Component.assign(:breadcrumbs, breadcrumbs(assigns[:state] || :default))
      |> Phoenix.Component.assign(:title, title(assigns[:state] || :default))

    ~H"""
    <section class="ax-page ax-stack-xl" data-story-page-header={@state}>
      <PageHeader.page_header
        breadcrumbs={@breadcrumbs}
        title={@title}
        heading_id={"storybook-page-header-#{@state}"}
      >
        <:description>
          <p class="ax-body ax-page-copy">
            <%= description(@state) %>
          </p>
        </:description>

        <:stat_strip :if={@state in [:stat_strip, :combined_controls]}>
          <StatStrip.stat_strip label="Subscription summary">
            <:stat label="At risk" value="2" tone="amber" />
            <:stat label="Active" value="42" tone="moss" />
            <:stat label="Canceling" value="3" tone="cobalt" />
          </StatStrip.stat_strip>
        </:stat_strip>

        <:actions :if={@state in [:actions, :combined_controls]}>
          <a href="/billing/subscriptions?view=all" class="ax-button ax-button-secondary">
            View all subscriptions
          </a>
          <a href="/billing/customers" class="ax-button ax-button-primary">
            Find customer
          </a>
        </:actions>

        <:filter_toolbar :if={@state in [:filter_toolbar, :combined_controls]}>
          <DataTable.filter_toolbar
            id={"storybook-page-header-filter-#{@state}"}
            path="/billing/subscriptions"
            filter_fields={filter_fields()}
            filter_params={filter_params()}
            clear_href="/billing/subscriptions?view=all"
            clear_visible={true}
          />
        </:filter_toolbar>
      </PageHeader.page_header>
    </section>
    """
  end

  defp breadcrumbs(:long_content) do
    [
      %{label: "Dashboard", href: "/billing"},
      %{
        label: "Northbank Community Dental and Orthodontics",
        href: "/billing/subscriptions"
      },
      %{label: "Overdue payments"}
    ]
  end

  defp breadcrumbs(_state) do
    [
      %{label: "Dashboard", href: "/billing"},
      %{label: "Subscriptions"}
    ]
  end

  defp title(:long_content) do
    "Subscriptions with overdue payments at Northbank Community Dental and Orthodontics"
  end

  defp title(_state), do: "Subscriptions"

  defp description(:long_content) do
    "Check unpaid invoices before contacting the practice’s billing team."
  end

  defp description(:actions),
    do: "Find a customer to see their plans and billing history."

  defp description(:stat_strip),
    do: "See which subscriptions are active, at risk, or set to cancel."

  defp description(:filter_toolbar),
    do: "Search by customer and narrow the list by subscription status."

  defp description(:combined_controls),
    do: "Review subscriptions with overdue payments or a scheduled cancellation."

  defp description(_state),
    do: "Review current plans, upcoming renewals, and subscriptions that need attention."

  defp filter_fields do
    [
      %{id: :q, label: "Search", placeholder: "Search subscriptions"},
      %{
        id: :status,
        label: "Status",
        type: :select,
        options: [
          {"past_due,canceling", "At risk"},
          {"active", "Active"},
          {"canceled", "Canceled"}
        ]
      }
    ]
  end

  defp filter_params do
    %{"q" => "Riverside Dental", "status" => "past_due,canceling"}
  end
end
