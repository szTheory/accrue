defmodule AccrueAdmin.Components.AppShellTest do
  use ExUnit.Case, async: true

  use Phoenix.Component

  import Phoenix.LiveViewTest

  alias AccrueAdmin.Components.AppShell

  test "topbar renders configured admin brand name" do
    html =
      render_component(
        fn assigns ->
          assigns = assigns

          ~H"""
          <AppShell.app_shell
            brand={%{app_name: "Accrue Admin", logo_url: nil}}
            current_path="/billing"
            mount_path="/billing"
            page_title="Dashboard"
            theme="system"
            active_organization_name={nil}
          >
            <p class="ax-body">Inner</p>
          </AppShell.app_shell>
          """
        end,
        %{}
      )

    # The brand app_name is now honored as the sidebar brand-lockup accessible
    # name (white-label correct) rather than in a topbar brand chip.
    assert html =~ ~s(aria-label="Accrue Admin")
    assert html =~ "<title>Accrue Admin</title>"
    # The redundant topbar brand chip and topbar page-title (ax-heading) are gone.
    refute html =~ "ax-topbar-brand-chip"
    refute html =~ ~s(<h1 class="ax-heading">)
    refute html =~ "Internal billing operations"

    [time_zone] =
      html
      |> Floki.parse_document!()
      |> Floki.find(~s(#admin-time-preference[role="radiogroup"][aria-label="Time zone display"]))

    assert Floki.attribute(time_zone, "input[type=radio][data-time-preference]", "value") ==
             ["local", "utc"]
  end

  test "places desktop search before display controls and provides a mobile search trigger" do
    html =
      render_component(
        fn assigns ->
          assigns = assigns

          ~H"""
          <AppShell.app_shell
            brand={%{app_name: "Accrue", logo_url: nil}}
            current_path="/billing/customers?org=acme-corp"
            mount_path="/billing"
            page_title="Customers"
            theme="system"
            active_organization_name="Acme Corp"
          >
            <p class="ax-body">Inner</p>
          </AppShell.app_shell>
          """
        end,
        %{}
      )

    document = Floki.parse_document!(html)
    [sidebar] = Floki.find(document, "aside#admin-navigation")
    [topbar] = Floki.find(document, ".ax-topbar")

    assert Floki.text(Floki.find(sidebar, ".ax-active-organization")) =~ "Acme Corp"
    assert Floki.find(sidebar, "[data-time-preference]") != []
    assert Floki.find(sidebar, "#search-trigger + .ax-sidebar-preferences") != []

    assert Floki.attribute(
             sidebar,
             "[role='radiogroup'][aria-label='Color theme'] [role='radio']",
             "aria-label"
           ) == ["Auto", "Light", "Dark"]

    assert Floki.find(topbar, "#mobile-search-trigger[data-command-palette-trigger]") != []

    assert Floki.find(
             topbar,
             "[data-time-preference], [role='radiogroup'], .ax-active-organization"
           ) ==
             []
  end

  test "renders Phase 191 connection status and stale action contract" do
    html =
      render_component(
        fn assigns ->
          assigns = assigns

          ~H"""
          <AppShell.app_shell
            brand={%{app_name: "Accrue", logo_url: nil}}
            current_path="/billing"
            mount_path="/billing"
            page_title="Dashboard"
            theme="system"
            active_organization_name={nil}
          >
            <button class="ax-button ax-button-primary" phx-click="refund_charge">
              Refund charge
            </button>
          </AppShell.app_shell>
          """
        end,
        %{}
      )

    assert html =~ ~s(id="accrue-admin-shell")
    assert html =~ ~s(phx-hook="ConnectionState")
    assert html =~ ~s(data-connection-state="connected")
    assert html =~ ~s(data-stale-disable-selector=)
    assert html =~ ~s(role="status")
    assert html =~ ~s(aria-live="polite")
    assert html =~ ~s(class="ax-toast ax-connection-state")
    assert html =~ "Reconnecting… Billing actions are paused."
  end

  @tag :phase265_shared
  test "two shared shells namespace IDs and keep references inside their own shell" do
    first = render_shared_shell("-first", "storybook-first-search")
    second = render_shared_shell("-second", "storybook-second-search")

    document =
      Floki.parse_document!(
        "<section data-shell-specimen=first>#{first}</section><section data-shell-specimen=second>#{second}</section>"
      )

    ids = document |> Floki.find("[id]") |> Floki.attribute("id")

    duplicate_ids =
      ids
      |> Enum.frequencies()
      |> Enum.filter(fn {_id, count} -> count > 1 end)
      |> Enum.map(&elem(&1, 0))

    assert Enum.all?(ids, &(&1 != ""))
    assert duplicate_ids == [], "duplicate IDs: #{inspect(duplicate_ids)}"

    for specimen <- ["first", "second"] do
      shell = Floki.find(document, "[data-shell-specimen=#{specimen}]") |> hd()
      shell_ids = shell |> Floki.find("[id]") |> Floki.attribute("id")

      for base_id <- [
            "accrue-admin-shell",
            "accrue-admin-connection-status",
            "main-content",
            "admin-time-preference",
            "search-trigger",
            "admin-navigation-toggle",
            "admin-navigation"
          ] do
        assert "#{base_id}-#{specimen}" in shell_ids
      end

      for group <- ~w(audit catalog connect customer-billing developer recovery) do
        assert "sidebar-group-section-#{group}-#{specimen}" in shell_ids
        assert "sidebar-group-links-#{group}-#{specimen}" in shell_ids
      end

      assert "storybook-#{specimen}-search" in shell_ids

      assert Floki.attribute(
               Floki.find(shell, "[data-focus-trap-fallback]"),
               "data-focus-trap-fallback"
             ) == ["#search-trigger-#{specimen}"]

      for node <-
            Floki.find(
              shell,
              "[for], [aria-controls], [aria-labelledby], [aria-describedby], [href^='#'], [data-focus-trap-fallback]"
            ) do
        for attribute <- [
              "for",
              "aria-controls",
              "aria-labelledby",
              "aria-describedby",
              "href",
              "data-focus-trap-fallback"
            ] do
          for value <- Floki.attribute(node, attribute) do
            targets =
              if attribute in ["href", "data-focus-trap-fallback"] do
                if String.starts_with?(value, "#"),
                  do: [String.trim_leading(value, "#")],
                  else: []
              else
                String.split(value)
              end

            for target <- targets do
              assert target in shell_ids
              assert Enum.count(shell_ids, &(&1 == target)) == 1
            end
          end
        end
      end
    end

    assert render_shared_shell("-first", "storybook-first-search") == first

    default_shell = render_shared_shell("", "global-search")

    for id <- [
          "accrue-admin-shell",
          "accrue-admin-connection-status",
          "main-content",
          "admin-time-preference",
          "search-trigger",
          "admin-navigation-toggle",
          "admin-navigation",
          "global-search"
        ] do
      assert default_shell =~ ~s(id="#{id}")
    end

    for group <- ~w(audit catalog connect customer-billing developer recovery) do
      assert default_shell =~ ~s(id="sidebar-group-section-#{group}")
      assert default_shell =~ ~s(id="sidebar-group-links-#{group}")
    end

    assert default_shell =~ ~s(data-focus-trap-fallback="#search-trigger")
  end

  test "sidebar renders journey group headings and promoted recovery link" do
    html =
      render_component(
        fn assigns ->
          assigns = assigns

          ~H"""
          <AppShell.app_shell
            brand={%{app_name: "Accrue", logo_url: nil}}
            current_path="/billing"
            mount_path="/billing"
            page_title="Dashboard"
            theme="system"
            active_organization_name={nil}
          >
            <p class="ax-body">Inner</p>
          </AppShell.app_shell>
          """
        end,
        %{}
      )

    assert html =~ "Customer billing"
    assert html =~ "Recovery"
    assert html =~ "Audit"
    assert html =~ "Developer"
    assert html =~ ~s(href="/billing/analytics/recovery")
    assert html =~ "Payments"
  end

  test "sidebar marks only the current journey item active" do
    html =
      render_component(
        fn assigns ->
          assigns = assigns

          ~H"""
          <AppShell.app_shell
            brand={%{app_name: "Accrue", logo_url: nil}}
            current_path="/billing/webhooks/evt_123"
            mount_path="/billing"
            page_title="Webhook"
            theme="system"
            active_organization_name={nil}
          >
            <p class="ax-body">Inner</p>
          </AppShell.app_shell>
          """
        end,
        %{}
      )

    # Live-nav links render data-phx-link attrs between href and class, so match
    # each independently rather than asserting href/class adjacency.
    assert html =~
             ~r/href="\/billing\/webhooks"[^>]*class="ax-sidebar-link ax-sidebar-link-active"/

    refute html =~
             ~r/href="\/billing"[^>]*class="ax-sidebar-link ax-sidebar-link-active"/
  end

  test "sidebar customers link preserves org query from current_path" do
    html =
      render_component(
        fn assigns ->
          assigns = assigns

          ~H"""
          <AppShell.app_shell
            brand={%{app_name: "Accrue", logo_url: nil}}
            current_path="/billing/subscriptions?org=acme-corp"
            mount_path="/billing"
            page_title="Subscriptions"
            theme="system"
            active_organization_name={nil}
          >
            <p class="ax-body">Inner</p>
          </AppShell.app_shell>
          """
        end,
        %{}
      )

    assert html =~ ~s(href="/billing/customers?org=acme-corp")
  end

  test "scoped Home keeps mount, owner and active destination aligned" do
    html =
      render_component(
        fn assigns ->
          assigns = assigns

          ~H"""
          <AppShell.app_shell
            brand={%{app_name: "Accrue", logo_url: nil}}
            current_path="/ops/billing?org=acme-corp"
            mount_path="/ops/billing"
            page_title="Dashboard"
            theme="system"
            current_owner_scope={%{mode: :organization, organization_id: "org-1"}}
            active_organization_name="Acme Corp"
          >
            <nav aria-label="Breadcrumb"><a href="/ops/billing?org=acme-corp">Home</a></nav>
          </AppShell.app_shell>
          """
        end,
        %{}
      )

    assert html =~ ~s(data-mount-path="/ops/billing")
    assert html =~ ~s(href="/ops/billing?org=acme-corp")
    assert html =~ ~s(href="/ops/billing/customers?org=acme-corp")
    assert html =~ "Active organization"
    assert html =~ "Acme Corp"

    assert html =~
             ~r/href="\/ops\/billing\?org=acme-corp"[^>]*class="ax-sidebar-link ax-sidebar-link-active"/
  end

  defp render_shared_shell(dom_id_suffix, global_search_id) do
    render_component(&AppShell.app_shell/1, %{
      brand: %{app_name: "Accrue", logo_url: nil},
      current_path: "/billing/payments",
      global_search_id: global_search_id,
      mount_path: "/billing",
      page_title: "Payments",
      theme: "system",
      active_organization_name: nil,
      dom_id_suffix: dom_id_suffix,
      inner_block: [%{inner_block: fn _slot, _argument -> "Payment specimen" end}]
    })
  end
end
