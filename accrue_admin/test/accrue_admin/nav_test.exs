defmodule AccrueAdmin.NavTest do
  use ExUnit.Case, async: true
  require Phoenix.LiveViewTest

  alias AccrueAdmin.Nav
  alias AccrueAdmin.Components.Sidebar

  @destinations [
    {"Customers", "/customers"},
    {"Subscriptions", "/subscriptions"},
    {"Invoices", "/invoices"},
    {"Payments", "/payments"},
    {"Recent activity", ""},
    {"Payment recovery", "/analytics/recovery"},
    {"Audit Events", "/events"},
    {"Webhooks", "/webhooks"},
    {"Coupons", "/coupons"},
    {"Promotion codes", "/promotion-codes"},
    {"Connect", "/connect"}
  ]

  test "Customer billing follows the approved investigation order" do
    items = Nav.items("/billing", "/billing")
    labels = Enum.map(items, & &1.label)

    customer_billing = Enum.filter(items, &(&1.group == "Customer billing"))

    assert Enum.map(customer_billing, & &1.label) == [
             "Customers",
             "Subscriptions",
             "Invoices",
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

    events_idx = Enum.find_index(labels, &(&1 == "Audit Events"))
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

  test "Recent activity and Audit Events have distinct rendered icons and preserve organization context" do
    current_path = "/billing?org=north-east"
    items = Nav.items("/billing", current_path)
    activity = Enum.find(items, &(&1.label == "Recent activity"))
    audit_events = Enum.find(items, &(&1.label == "Audit Events"))

    assert activity.icon == :clock
    assert activity.href == "/billing?org=north-east"
    assert activity.group == "Customer billing"
    assert activity.exact == true

    assert audit_events.icon == :events
    assert audit_events.href == "/billing/events?org=north-east"
    assert audit_events.group == "Audit"

    document = sidebar_html("/billing", current_path) |> Floki.parse_document!()
    activity_icon = rendered_icon_path(document, activity.href)
    audit_events_icon = rendered_icon_path(document, audit_events.href)

    assert activity_icon != audit_events_icon
  end

  test "groups follow the operator's mental model (Phase 169 regroup)" do
    items = Nav.items("/billing", "/billing")

    assert Enum.find(items, &(&1.label == "Customers")).group == "Customer billing"
    assert Enum.find(items, &(&1.label == "Recent activity")).group == "Customer billing"
    assert Enum.find(items, &(&1.label == "Invoices")).group == "Customer billing"
    assert Enum.find(items, &(&1.label == "Payment recovery")).group == "Recovery"
    assert Enum.find(items, &(&1.label == "Webhooks")).group == "Developer"
    assert Enum.find(items, &(&1.label == "Audit Events")).group == "Audit"
    assert Enum.find(items, &(&1.label == "Coupons")).group == "Catalog"
    assert Enum.find(items, &(&1.label == "Promotion codes")).group == "Catalog"
    assert Enum.find(items, &(&1.label == "Connect")).group == "Connect"
    # Updated to /payments (IA-06 route reshape)
    assert Enum.find(items, &(&1.label == "Payments")).href == "/billing/payments"

    assert Enum.find(items, &(&1.label == "Payment recovery")).href ==
             "/billing/analytics/recovery"
  end

  test "Customer billing omits the unexplained invoice attention badge" do
    html = sidebar_html("/billing", "/billing", %{invoices: 3})

    refute html =~ ~s(aria-label="3 open invoices")

    assert Floki.find(
             Floki.parse_document!(html),
             "#sidebar-group-section-customer-billing .ax-badge"
           ) == []
  end

  test "root and billing mounts preserve the complete existing destination set" do
    billing_items = Nav.items("/billing", "/billing")
    root_items = Nav.items("/", "/")

    assert Enum.map(billing_items, &{&1.label, &1.href}) == expected_hrefs("/billing")
    assert Enum.map(root_items, &{&1.label, &1.href}) == expected_hrefs("/")
  end

  test "organization query encoding and unscoped navigation remain compatible" do
    organization = "North + East"
    encoded = URI.encode_www_form(organization)

    for mount_path <- ["/", "/billing"] do
      current_path = mount_path <> "?org=" <> encoded

      assert Nav.items(mount_path, current_path)
             |> Enum.map(&{&1.label, &1.href}) == expected_hrefs(mount_path, "?org=" <> encoded)
    end

    assert Nav.items("/billing", "/billing")
           |> Enum.map(&{&1.label, &1.href}) == expected_hrefs("/billing")
  end

  test "Invoices destination preserves global and organization context" do
    global_invoice_hrefs =
      Nav.items("/billing", "/billing")
      |> Enum.filter(&(&1.label == "Invoices"))
      |> Enum.map(& &1.href)

    organization_invoice_hrefs =
      Nav.items("/billing", "/billing?org=home-org")
      |> Enum.filter(&(&1.label == "Invoices"))
      |> Enum.map(& &1.href)

    assert global_invoice_hrefs == ["/billing/invoices"]
    assert organization_invoice_hrefs == ["/billing/invoices?org=home-org"]
  end

  test "Sidebar keeps every static group visible and preserves active parent and exact-root rules" do
    html = sidebar_html("/billing", "/billing", %{invoices: 0, recovery: 2, developer: 4})
    document = Floki.parse_document!(html)
    [sidebar] = Floki.find(document, "aside[aria-label='Admin navigation']")
    groups = Floki.find(sidebar, ".ax-sidebar-nav-group")

    assert Enum.map(groups, &(Floki.attribute(&1, "id") |> hd())) == [
             "sidebar-group-section-customer-billing",
             "sidebar-group-section-recovery",
             "sidebar-group-section-audit",
             "sidebar-group-section-developer",
             "sidebar-group-section-catalog",
             "sidebar-group-section-connect"
           ]

    assert Enum.all?(groups, &(Floki.find(&1, "a") != []))
    refute html =~ ~s(aria-label="0 open invoices")
    assert html =~ ~s(aria-label="2 at-risk subscriptions")
    assert html =~ ~s(class="ax-badge ax-badge-warning")
    assert html =~ ~s(aria-label="4 webhooks need attention")
    assert html =~ ~s(class="ax-badge ax-badge-danger")
    refute Floki.find(sidebar, ".ax-sidebar-nav-group [aria-expanded]") != []

    customer_detail = sidebar_html("/billing/customers/cus_123?org=home-org")
    assert active_link?(customer_detail, "/billing/customers?org=home-org")
    refute active_link?(customer_detail, "/billing?org=home-org")

    subscription_detail = sidebar_html("/billing/subscriptions/sub_123?org=home-org")
    assert active_link?(subscription_detail, "/billing/subscriptions?org=home-org")
    refute active_link?(subscription_detail, "/billing?org=home-org")

    activity_root = sidebar_html("/billing?org=home-org")
    assert active_link?(activity_root, "/billing?org=home-org")
    refute active_link?(activity_root, "/billing/customers?org=home-org")
  end

  test "catalog nav rows preserve label, group, mount, and destination identity" do
    alias AccrueAdmin.Dev.AdminCatalog

    item =
      Nav.items("/billing", "/billing")
      |> Enum.find(&(&1.label == "Subscriptions"))

    rows = AdminCatalog.source_rows(%{nav: [item]})

    assert Enum.any?(rows, fn row ->
             row.source == :nav and
               row.key == "Customer billing::Subscriptions::/billing/subscriptions"
           end)
  end

  test "catalog rendered-group rows retain visible group IDs and ordered destinations" do
    alias AccrueAdmin.Dev.AdminCatalog

    document = sidebar_html("/billing", "/billing") |> Floki.parse_document!()

    groups =
      Floki.find(document, ".ax-sidebar-nav-group")
      |> Enum.map(fn group ->
        %{
          id: group |> Floki.attribute("id") |> hd(),
          hrefs: Floki.find(group, "a") |> Enum.map(&(Floki.attribute(&1, "href") |> hd()))
        }
      end)

    rows = AdminCatalog.source_rows(%{groups: groups})

    assert length(rows) == length(groups)
    assert Enum.map(rows, & &1.key) == Enum.map(groups, &"#{&1.id}::#{Enum.join(&1.hrefs, ",")}")
    assert Enum.any?(rows, &String.starts_with?(&1.key, "sidebar-group-section-audit::"))
  end

  # --- Phase 175-02: badge contract (collapsible removed 260621-nr8) ---

  test "items/3 with recovery > 0 returns Payment recovery item with badge" do
    items = Nav.items("/billing", "/billing", %{recovery: 2, developer: 0})
    recovery = Enum.find(items, &(&1.label == "Payment recovery"))
    assert recovery.badge == 2
  end

  test "items/3 with invoices > 0 keeps the invoice destination without a badge" do
    items = Nav.items("/billing", "/billing", %{invoices: 3, recovery: 0, developer: 0})
    invoices = Enum.find(items, &(&1.label == "Invoices"))
    assert invoices.href == "/billing/invoices"
    assert invoices.badge == nil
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

  defp expected_hrefs(mount_path, query_suffix \\ "") do
    prefix = if mount_path == "/", do: "", else: mount_path

    Enum.map(@destinations, fn {label, suffix} ->
      path = prefix <> suffix
      {label, if(path == "", do: "/", else: path) <> query_suffix}
    end)
  end

  defp sidebar_html(current_path, mount_path \\ "/billing", attention_counts \\ %{}) do
    Phoenix.LiveViewTest.render_component(&Sidebar.sidebar/1, %{
      brand: %{logo_url: nil, app_name: "Test"},
      current_path: current_path,
      items: Nav.items(mount_path, current_path, attention_counts)
    })
  end

  defp rendered_icon_path(document, href) do
    document
    |> Floki.find("a[href='#{href}'] svg path")
    |> hd()
    |> Floki.attribute("d")
    |> hd()
  end

  defp active_link?(html, href) do
    html
    |> Floki.parse_document!()
    |> Floki.find("a[href='#{href}'].ax-sidebar-link-active")
    |> Enum.any?()
  end
end
