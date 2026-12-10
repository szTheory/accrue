defmodule AccrueAdmin.Components.TimelineTest do
  use ExUnit.Case, async: true
  import Phoenix.LiveViewTest, only: [render_component: 2]

  alias AccrueAdmin.Components.Timeline

  test "typed ledger rows show explicit actor uncertainty and source identity" do
    html =
      render_component(&Timeline.timeline/1,
        items: [
          %{id: 1, title: "Missing actor", event_type: "invoice.updated", actor: nil},
          %{id: 2, title: "Blank actor", event_type: "invoice.updated", actor: "  "},
          %{id: 3, title: "Unknown actor", event_type: "invoice.updated", actor: "unknown"},
          %{id: 4, title: "System actor", event_type: "invoice.updated", actor: "system"},
          %{
            id: 5,
            title: "Unknown type with ID",
            event_type: "invoice.updated",
            actor: "unknown",
            actor_id: "actor_exact_5"
          },
          %{
            id: 6,
            title: "Admin actor",
            event_type: "invoice.updated",
            actor: "admin",
            actor_id: "admin_6"
          },
          %{id: 7, title: "User actor", event_type: "invoice.updated", actor: "user"}
        ]
      )

    document = Floki.parse_fragment!(html)
    rows = Floki.find(document, ".ax-timeline-item")

    assert Enum.map(rows, fn row ->
             row
             |> Floki.find(".ax-timeline-fact-value")
             |> Enum.map(fn value ->
               value |> Floki.text() |> String.replace(~r/\s+/, " ") |> String.trim()
             end)
           end) == [
             ["Unknown actor"],
             ["Unknown actor"],
             ["Unknown actor"],
             ["App"],
             ["Unknown actor actor_exact_5"],
             ["Admin admin_6"],
             ["User"]
           ]

    assert html =~ ~s(data-clipboard-text="actor_exact_5")
    assert html =~ ~s(data-clipboard-text="admin_6")
    refute html =~ "Recorded automatically"
  end

  test "generic webhook attempt rows without actor evidence remain unassigned" do
    html =
      render_component(&Timeline.timeline/1,
        items: [%{id: 1, title: "Attempt queued", status: :queued, body: "Waiting to retry"}]
      )

    refute html =~ "Actor"
    refute html =~ "Unknown actor"
    assert html =~ "Attempt queued"
    assert html =~ "Waiting to retry"
  end

  test "untyped timeline rows keep their existing actor wording" do
    html =
      render_component(&Timeline.timeline/1,
        items: [%{id: 1, title: "Webhook retry", actor: "system"}]
      )

    assert html =~ "System"
    refute html =~ "App"
  end

  test "duplicate event titles keep separate links, exact IDs, subject values, and recorded times" do
    first_time = ~U[2026-11-17 12:34:56.123456Z]
    second_time = ~U[2026-11-17 12:35:57.654321Z]

    html =
      render_component(&Timeline.timeline/1,
        variant: :activity,
        items: [
          %{
            id: 101,
            title: "Invoice updated",
            event_type: "invoice.updated",
            subject_type: "Invoice",
            subject_id: "in_exact_101",
            subject_reference: "INV-2026-1048",
            actor: "admin",
            actor_id: "admin_exact_101",
            at: first_time,
            href: "/billing/events/101"
          },
          %{
            id: 102,
            title: "Invoice updated",
            event_type: "invoice.updated",
            subject_type: "Invoice",
            subject_id: "in_exact_102",
            actor: "system",
            at: second_time,
            href: "/billing/events/102"
          }
        ]
      )

    document = Floki.parse_fragment!(html)

    assert Floki.find(document, ".ax-timeline-title-link")
           |> Enum.map(&(Floki.attribute(&1, "href") |> hd())) ==
             ["/billing/events/101", "/billing/events/102"]

    assert html =~ ~s(data-clipboard-text="in_exact_101")
    assert html =~ ~s(data-clipboard-text="in_exact_102")
    assert html =~ ~s(data-clipboard-text="admin_exact_101")
    assert html =~ "Nov 17, 2026 12:34:56 UTC"
    assert html =~ "Nov 17, 2026 12:35:57 UTC"

    assert document |> Floki.find(".ax-activity-subject") |> Floki.text() |> String.trim() ==
             "INV-2026-1048"

    assert length(Floki.find(document, ".ax-activity-record-details:not([open])")) == 2
  end
end
