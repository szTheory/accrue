if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios do
    @moduledoc "Deterministic, non-provider assigns for activity and development production renderers."

    @dashboard_id "screen.activity-development.dashboard"
    @clock_id "screen.development.clock"
    @email_id "screen.development.email-preview"
    @webhook_id "screen.development.webhook-fixtures"
    @kitchen_id "screen.development.component-kitchen"
    @inspect_id "screen.development.fake-inspect"

    @allowed_states %{
      @dashboard_id =>
        ~w(success empty unknown_evidence stale_evidence boundary long_content unicode_hostile duplicate_labels),
      @clock_id => ~w(success disabled boundary long_content unicode_hostile),
      @email_id => ~w(success disabled long_content unicode_hostile),
      @webhook_id => ~w(success disabled long_content unicode_hostile),
      @kitchen_id => ~w(success disabled long_content),
      @inspect_id => ~w(success disabled empty boundary)
    }

    def attributes(entry_id, state) when is_atom(state),
      do: attributes(entry_id, Atom.to_string(state))

    def attributes(entry_id, state) when is_binary(state) do
      unless state in Map.get(@allowed_states, entry_id, []) do
        raise ArgumentError,
              "unsupported activity/development story state #{inspect(state)} for #{inspect(entry_id)}"
      end

      %{
        entry_id: entry_id,
        state: state,
        job: job(entry_id),
        proof_lane: proof_lane(entry_id, state),
        evidence_limit:
          "Static examples establish only local fixture facts; they do not establish host authorization, live provider state or freshness, live customer facts, delivery, clock mutation, or operator comprehension."
      }
    end

    def assigns!(entry_id, state) do
      fixture = attributes(entry_id, state)

      case entry_id do
        @dashboard_id -> dashboard_assigns(fixture)
        @clock_id -> clock_assigns(fixture)
        @email_id -> email_assigns(fixture)
        @webhook_id -> webhook_assigns(fixture)
        @kitchen_id -> kitchen_assigns(fixture)
        @inspect_id -> inspect_assigns(fixture)
      end
    end

    defp job(@dashboard_id), do: "Review recent local billing events in the active scope."
    defp job(@clock_id), do: "Inspect the non-production Fake processor clock."
    defp job(@email_id), do: "Preview deterministic template copy without sending email."
    defp job(@webhook_id), do: "Inspect a synthetic webhook shape without dispatching it."

    defp job(@kitchen_id),
      do: "Inspect reusable component specimens without treating them as live account data."

    defp job(@inspect_id),
      do: "Inspect bounded Fake processor counts without exposing customer records."

    defp dashboard_assigns(fixture) do
      rows =
        case fixture.state do
          "success" ->
            recent_dashboard_events()

          "empty" ->
            []

          "boundary" ->
            Enum.map(1..6, &event("Invoice payment failed", &1))

          "long_content" ->
            [event(String.duplicate("Long billing event description ", 12), 1)]

          "unicode_hostile" ->
            [event("<script>顧客🧾" <> String.duplicate("契約🧾", 8) <> "</script>", 1)]

          "duplicate_labels" ->
            [event("Subscription updated", 1), event("Subscription updated", 2)]

          _ ->
            [event("Invoice payment failed", 1)]
        end

      rows =
        if fixture.state == "stale_evidence" do
          [%{hd(rows) | at: ~U[2020-01-01 00:00:00Z]}]
        else
          rows
        end

      rows =
        if fixture.state == "unknown_evidence" do
          [%{hd(rows) | actor: "unknown", actor_id: nil}]
        else
          rows
        end

      shell = shell_assigns("Recent activity", "/billing")

      shell =
        if fixture.state == "success" do
          scope = AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios.owner_scope()

          Map.merge(shell, %{
            current_path: AccrueAdmin.ScopedPath.build("/billing", "", scope),
            current_owner_scope: scope,
            active_organization_name: scope.organization_display_name,
            current_admin: scope.current_admin
          })
        else
          shell
        end

      Map.merge(shell, %{
        flash: %{},
        nav_attention_counts: %{},
        recent_events: rows,
        scenario_state: fixture.state
      })
    end

    defp recent_dashboard_events do
      scope = AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios.owner_scope()
      {events, _cursor} = AccrueAdmin.Queries.Events.list(limit: 6, owner_scope: scope)
      AccrueAdmin.Live.DashboardLive.activity_items(events, scope, "/billing")
    end

    defp proof_lane(@dashboard_id, "success"),
      do:
        "Seeded local billing events formatted by DashboardLive.activity_items/3 and rendered by render/1; no LiveView mount or event handler runs."

    defp proof_lane(_entry_id, _state),
      do:
        "Deterministic assigns rendered by the existing production render/1 function; no mount or event handler runs."

    defp event(title, index) do
      {event_type, subject_type, subject_prefix} =
        case title do
          "Subscription updated" -> {"subscription.updated", "Subscription", "subscription"}
          _ -> {"invoice.payment_failed", "Invoice", "invoice"}
        end

      suffix = String.pad_leading(to_string(index), 2, "0")
      id = "event_01J8K2LM4NV7PX#{suffix}"

      %{
        title: title,
        event_type: event_type,
        id: id,
        at: ~U[2025-03-08 12:00:00Z],
        subject_type: subject_type,
        subject_id: "#{subject_prefix}_01J8N4KM2VP7LX#{suffix}",
        actor: "admin",
        actor_id: "admin_01J8K2M4",
        tone: :danger,
        href: "/billing/events/#{id}",
        href_label: "Open event"
      }
    end

    defp clock_assigns(fixture) do
      available? = fixture.state != "disabled"

      Map.merge(shell_assigns("Dev Clock", "/billing/dev/clock"), %{
        available?: available?,
        flashes: [],
        clock_label: clock_label(fixture.state),
        advance_options: [
          {"Advance 1 hour", 3_600},
          {"Advance 1 day", 86_400},
          {"Advance 3 days", 259_200}
        ],
        scenario_state: fixture.state
      })
    end

    defp clock_label("boundary"), do: "Mar 09, 2025 00:00:00 UTC"
    defp clock_label("long_content"), do: String.duplicate("2025-03-08T12:00:00Z ", 8)
    defp clock_label("unicode_hostile"), do: "<script>顧客🧾</script>"
    defp clock_label(_state), do: "Mar 08, 2025 12:00:00 UTC"

    defp email_assigns(fixture) do
      available? = fixture.state != "disabled"

      subject =
        if fixture.state == "long_content",
          do: String.duplicate("Preview subject ", 14),
          else: email_copy(fixture.state)

      preview =
        if fixture.state == "long_content",
          do: String.duplicate("Synthetic preview text ", 18),
          else: email_copy(fixture.state)

      fixture_data = %{
        subject: subject,
        preview: preview,
        context: %{branding: %{}, template: "storybook-preview"}
      }

      Map.merge(shell_assigns("Email Preview", "/billing/dev/email-preview"), %{
        available?: available?,
        fixtures: %{storybook_preview: fixture_data},
        selected_fixture: :storybook_preview,
        fixture: fixture_data,
        display_fixture: fixture_data,
        fixture_options: [{"Storybook preview", "storybook_preview"}],
        scenario_state: fixture.state
      })
    end

    defp email_copy("unicode_hostile"), do: "<script>顧客🧾</script>"
    defp email_copy(_state), do: "A deterministic preview with no recipient or delivery target."

    defp webhook_assigns(fixture) do
      available? = fixture.state != "disabled"
      marker = webhook_copy(fixture.state)

      payload = %{
        "id" => "evt_storybook_fixture",
        "type" => "invoice.payment_failed",
        "data" => %{
          "object" => %{"id" => "in_storybook_fixture", "status" => "open", "note" => marker}
        }
      }

      Map.merge(shell_assigns("Webhook Fixtures", "/billing/dev/webhook-fixtures"), %{
        available?: available?,
        fixture_type: "invoice.payment_failed",
        fixture_payload: payload,
        fixtures: %{"invoice.payment_failed" => payload},
        scenario_state: fixture.state
      })
    end

    defp webhook_copy("long_content"), do: String.duplicate("synthetic-payload-text ", 18)
    defp webhook_copy("unicode_hostile"), do: "<script>顧客🧾</script>"
    defp webhook_copy(_state), do: "Synthetic fixture only; not a provider payload."

    defp kitchen_assigns(fixture) do
      Map.merge(shell_assigns("Component Kitchen", "/billing/dev/components"), %{
        available?: fixture.state != "disabled",
        flashes: [],
        scenario_state: fixture.state
      })
    end

    defp inspect_assigns(fixture) do
      snapshot = %{
        clock: ~U[2025-03-08 12:00:00Z],
        customers: [],
        subscriptions: [],
        charges: [],
        transfers: []
      }

      Map.merge(shell_assigns("Fake Inspect", "/billing/dev/fake-inspect"), %{
        available?: fixture.state != "disabled",
        snapshot: snapshot,
        scenario_state: fixture.state
      })
    end

    defp shell_assigns(page_title, current_path) do
      %{
        brand: AccrueAdmin.Storybook.PreviewBrand.brand(),
        current_path: current_path,
        admin_mount_path: "/billing",
        page_title: page_title,
        theme: "system",
        current_owner_scope: nil,
        active_organization_name: nil
      }
    end
  end
end
