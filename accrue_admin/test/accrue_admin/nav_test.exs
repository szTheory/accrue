defmodule AccrueAdmin.NavTest do
  use ExUnit.Case, async: true
  require Phoenix.LiveViewTest

  alias AccrueAdmin.Nav
  alias AccrueAdmin.Components.Sidebar

  test "Customer billing follows the approved investigation order" do
    items = Nav.items("/billing", "/billing")
    labels = Enum.map(items, & &1.label)

    customer_billing = Enum.filter(items, &(&1.group == "Customer billing"))

    assert Enum.map(customer_billing, & &1.label) == [
             "Customers",
             "Subscriptions",
             "Invoices queue",
             "Payments",
             "Recent activity"
           ]

    assert Enum.map(customer_billing, & &1.href) == [
             "/billing/customers",
             "/billing/subscriptions",
             "/billing/invoices",
             "/billing/payments",
             "/billing"
           ]

    assert "Payment recovery" in labels

    events_idx = Enum.find_index(labels, &(&1 == "Events"))
    webhooks_idx = Enum.find_index(labels, &(&1 == "Webhooks"))

    assert is_integer(webhooks_idx) and is_integer(events_idx)
    assert events_idx < webhooks_idx
  end

  test "items include label, href, icon, and group keys expected by Sidebar" do
    items = Nav.items("/billing", "/billing")
    first = hd(items)
    activity = Enum.find(items, &(&1.label == "Recent activity"))

    assert Map.has_key?(first, :label)
    assert Map.has_key?(first, :href)
    assert Map.has_key?(first, :icon)
    assert Map.has_key?(first, :group)
    assert first.label == "Customers"
    assert first.group == "Customer billing"
    assert activity.href == "/billing"
    assert activity.group == "Customer billing"
    assert activity.exact == true
  end

  test "groups follow the operator's mental model (Phase 169 regroup)" do
    items = Nav.items("/billing", "/billing")

    assert Enum.find(items, &(&1.label == "Customers")).group == "Customer billing"
    assert Enum.find(items, &(&1.label == "Recent activity")).group == "Customer billing"
    assert Enum.find(items, &(&1.label == "Invoices queue")).group == "Customer billing"
    assert Enum.find(items, &(&1.label == "Payment recovery")).group == "Recovery"
    assert Enum.find(items, &(&1.label == "Webhooks")).group == "Developer"
    assert Enum.find(items, &(&1.label == "Events")).group == "Audit"
    assert Enum.find(items, &(&1.label == "Coupons")).group == "Catalog"
    assert Enum.find(items, &(&1.label == "Promotion codes")).group == "Catalog"
    assert Enum.find(items, &(&1.label == "Connect")).group == "Connect"
    # Updated to /payments (IA-06 route reshape)
    assert Enum.find(items, &(&1.label == "Payments")).href == "/billing/payments"

    assert Enum.find(items, &(&1.label == "Payment recovery")).href ==
             "/billing/analytics/recovery"
  end

  test "Customer billing invoice attention keeps its accessible warning meaning" do
    html =
      Phoenix.LiveViewTest.render_component(&Sidebar.sidebar/1, %{
        brand: %{logo_url: nil, app_name: "Test"},
        current_path: "/billing",
        items: Nav.items("/billing", "/billing", %{invoices: 3})
      })

    assert html =~ ~s(aria-label="3 open invoices")
    assert html =~ ~s(class="ax-badge ax-badge-warning")
  end

  # --- Phase 175-02: badge contract (collapsible removed 260621-nr8) ---

  test "items/3 with recovery > 0 returns Payment recovery item with badge" do
    items = Nav.items("/billing", "/billing", %{recovery: 2, developer: 0})
    recovery = Enum.find(items, &(&1.label == "Payment recovery"))
    assert recovery.badge == 2
  end

  test "items/3 with invoices > 0 returns Invoices queue item with badge" do
    items = Nav.items("/billing", "/billing", %{invoices: 3, recovery: 0, developer: 0})
    invoices = Enum.find(items, &(&1.label == "Invoices queue"))
    assert invoices.badge == 3
  end

  test "items/3 with recovery == 0 returns Payment recovery item with badge: nil" do
    items = Nav.items("/billing", "/billing", %{recovery: 0, developer: 0})
    recovery = Enum.find(items, &(&1.label == "Payment recovery"))
    assert recovery.badge == nil
  end

  test "items/2 backward compat call still works" do
    items = Nav.items("/billing", "/billing")
    assert is_list(items)
    assert [_ | _] = items
    # All items must have a badge key
    Enum.each(items, fn item ->
      assert Map.has_key?(item, :badge)
    end)
  end

  test "Payments leaf href contains /payments not /charges" do
    items = Nav.items("/billing", "/billing")
    payments = Enum.find(items, &(&1.label == "Payments"))
    assert String.contains?(payments.href, "/payments")
    refute String.contains?(payments.href, "/charges")
  end
end
