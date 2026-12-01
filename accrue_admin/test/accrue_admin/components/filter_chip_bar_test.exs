defmodule AccrueAdmin.Components.FilterChipBarTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias AccrueAdmin.Components.FilterChipBar

  # --- Existing chip behavior ---

  test "renders active chips with label and tone" do
    html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [%{id: :status, label: "Status", value: "open", tone: :cobalt, active: true}],
        label: "Filters"
      )

    assert html =~ "Status"
    assert html =~ "open"
    assert html =~ "ax-filter-chip-cobalt"
  end

  test "renders empty label when no active chips" do
    html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [%{id: :status, label: "Status", value: "open", tone: :cobalt, active: false}],
        label: "Filters",
        empty_label: "Nothing filtered"
      )

    assert html =~ "Nothing filtered"
    refute html =~ "ax-filter-chip-cobalt"
  end

  test "renders remove_href as an accessible X link when set" do
    html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [
          %{
            id: :status,
            label: "Status",
            tone: :cobalt,
            active: true,
            remove_href: "/invoices"
          }
        ],
        label: "Filters"
      )

    assert html =~ ~s(href="/invoices")
    assert html =~ ~s(<path d="M6 18 18 6M6 6l12 12")
    assert html =~ ~s(aria-label="Remove Status filter")
  end

  test "renders a touch-sized X removal link with explicit accessible name" do
    html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [
          %{
            id: :status,
            label: "Status",
            value: "Open",
            active: true,
            remove_href: "/billing/invoices?org=acme&view=all&q=Atelier+Caf%C3%A9"
          }
        ],
        label: "Invoice filters"
      )

    assert html =~ ~s(aria-label="Remove Status Open filter")
    assert html =~ ~s(class="ax-filter-chip-action")
    assert html =~ ~s(<path d="M6 18 18 6M6 6l12 12")
    refute html =~ ">Clear</a>"
    assert html =~ "Caf%C3%A9"
  end

  test "emits Phase 191 focus anchors for active chip apply and clear actions" do
    html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [
          %{
            id: :status,
            label: "Status",
            value: "past due",
            tone: :amber,
            active: true,
            href: "/billing/invoices?status=past_due"
          },
          %{
            id: :owner_scope,
            label: "Owner scope",
            value: "platform",
            tone: :slate,
            active: true,
            remove_href: "/billing/invoices"
          }
        ],
        label: "Active invoice filters"
      )

    assert html =~ ~s(data-phase191-focus="filter-chip-bar")
    assert html =~ ~s(data-phase191-focus="filter-chip-apply")
    assert html =~ ~s(data-phase191-focus="filter-chip-clear")
  end

  test "emits Phase 196 chips, result count, and clear-all markers together" do
    html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [
          %{
            id: :status_queue,
            label: "At risk",
            value: "past due · canceling",
            tone: :cobalt,
            active: true,
            remove_href: "/billing/subscriptions?view=all&org=acme"
          }
        ],
        label: "Subscription filters",
        result_count: 2,
        result_label: {"subscription", "subscriptions"},
        clear_all_href: "/billing/subscriptions?view=all&org=acme"
      )

    assert html =~ ~s(data-ax-filter-chips)
    assert html =~ ~s(data-ax-result-count)
    assert html =~ ~s(role="status" aria-live="polite" aria-atomic="true")
    assert html =~ "Showing 2 subscriptions"
    assert html =~ ~s(data-ax-clear-all)
    assert html =~ ~s(href="/billing/subscriptions?view=all&amp;org=acme")
    assert html =~ "At risk"
    assert html =~ "past due · canceling"
    assert html =~ ~s(data-phase191-focus="filter-chip-bar")

    [count, _chips, _clear] =
      html |> Floki.parse_document!() |> Floki.find(".ax-filter-chip-content > *")

    assert Floki.text(count) =~ "Showing 2 subscriptions"
  end

  test "nil result count omits status text while retaining chips and clear controls" do
    html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [
          %{
            id: :status,
            label: "Status",
            value: "open",
            active: true,
            remove_href: "/billing/invoices"
          }
        ],
        label: "Invoice filters",
        result_count: nil,
        clear_all_href: "/billing/invoices?view=all"
      )

    assert html =~ "Status"
    assert html =~ "open"
    assert html =~ ~s(data-phase191-focus="filter-chip-clear")
    assert html =~ ~s(data-ax-clear-all)
    refute html =~ ~s(data-ax-result-count)
    refute html =~ ~s(role="status")
    refute html =~ "Showing"
  end

  test "singular and zero result counts each use one polite atomic status node" do
    singular_html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [],
        result_count: 1,
        result_label: {"subscription", "subscriptions"}
      )

    assert singular_html =~ "Showing 1 subscription"
    assert Regex.scan(~r/data-ax-result-count/, singular_html) |> length() == 1
    assert Regex.scan(~r/role="status"/, singular_html) |> length() == 1
    assert singular_html =~ ~s(aria-live="polite")
    assert singular_html =~ ~s(aria-atomic="true")

    zero_html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [],
        result_count: 0,
        result_label: {"invoice", "invoices"}
      )

    assert zero_html =~ "Showing 0 invoices"
    assert Regex.scan(~r/data-ax-result-count/, zero_html) |> length() == 1
    assert Regex.scan(~r/role="status"/, zero_html) |> length() == 1
  end

  test "does not render Clear link when remove_href is absent" do
    html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [%{id: :status, label: "Status", tone: :cobalt, active: true}],
        label: "Filters"
      )

    refute html =~ "Clear"
  end

  # --- Plan 175-06: :href extension for inactive/lens chips ---

  test "renders chip label as <a href> when :href is set and active: true with no remove_href" do
    html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [
          %{
            id: :by_actor,
            label: "By actor",
            tone: :slate,
            active: true,
            href: "/billing/events?actor_type=admin"
          }
        ],
        label: "Quick filters"
      )

    assert html =~ ~s(href="/billing/events?actor_type=admin")
    assert html =~ "By actor"
  end

  test "renders chip label as plain span when :href is absent" do
    html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [
          %{id: :by_actor, label: "By actor", tone: :slate, active: true}
        ],
        label: "Quick filters"
      )

    refute html =~ ~s(href=)
    assert html =~ "By actor"
  end

  test ":href is ignored when remove_href is also set (remove_href takes precedence)" do
    html =
      render_component(&FilterChipBar.filter_chip_bar/1,
        items: [
          %{
            id: :by_actor,
            label: "By actor",
            tone: :cobalt,
            active: true,
            remove_href: "/billing/events",
            href: "/billing/events?actor_type=admin"
          }
        ],
        label: "Quick filters"
      )

    # remove_href renders as the removal action.
    assert html =~ ~s(<path d="M6 18 18 6M6 6l12 12")
    assert html =~ ~s(href="/billing/events")
    # The activation href should NOT be rendered separately (the removal link navigates).
    refute html =~ ~s(href="/billing/events?actor_type=admin")
  end
end
