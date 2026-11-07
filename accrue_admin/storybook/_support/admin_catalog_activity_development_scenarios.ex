if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios do
    @moduledoc "Deterministic, non-provider assigns for activity and development production renderers."

    @dashboard_id "screen.activity-development.dashboard"
    @clock_id "screen.development.clock"
    @dashboard_states ~w(success)
    @clock_states ~w(success unavailable)

    def attributes(entry_id, state) when is_atom(state),
      do: attributes(entry_id, to_string(state))

    def attributes(@dashboard_id, state) when state in @dashboard_states do
      %{
        entry_id: @dashboard_id,
        state: state,
        job: "Review recent local billing events in the active scope.",
        proof_lane:
          "Synthetic local event assigns rendered by DashboardLive.render/1; no query or mount runs.",
        evidence_limit:
          "Fixture rows are not provider confirmations, customer data, or evidence of operator comprehension."
      }
    end

    def attributes(@clock_id, state) when state in @clock_states do
      %{
        entry_id: @clock_id,
        state: state,
        job: "Inspect the non-production Fake processor clock.",
        proof_lane:
          "Deterministic assigns rendered by ClockLive.render/1; no Fake clock action is submitted.",
        evidence_limit:
          "The displayed time and controls are static examples; they do not advance shared processor state."
      }
    end

    def attributes(entry_id, state) do
      raise ArgumentError,
            "unsupported activity/development story state #{inspect(state)} for #{inspect(entry_id)}"
    end

    def assigns!(entry_id, state) do
      fixture = attributes(entry_id, state)

      case entry_id do
        @dashboard_id -> dashboard_assigns(fixture)
        @clock_id -> clock_assigns(fixture)
      end
    end

    defp dashboard_assigns(fixture) do
      Map.merge(shell_assigns("Recent activity", "/billing"), %{
        flash: %{},
        nav_attention_counts: %{},
        recent_events: [
          %{
            title: "Invoice payment failed",
            event_type: "invoice.payment_failed",
            id: "evt_storybook_activity_01",
            at: ~U[2025-03-08 12:00:00Z],
            subject_type: "Invoice",
            subject_id: "in_storybook_activity_01",
            actor: "unknown",
            actor_id: nil,
            tone: :danger,
            href: "/billing/events/evt_storybook_activity_01",
            href_label: "Open event"
          }
        ],
        scenario_state: fixture.state
      })
    end

    defp clock_assigns(%{state: "unavailable"}) do
      Map.merge(shell_assigns("Dev Clock", "/billing/dev/clock"), %{
        available?: false,
        flashes: []
      })
    end

    defp clock_assigns(fixture) do
      Map.merge(shell_assigns("Dev Clock", "/billing/dev/clock"), %{
        available?: true,
        flashes: [],
        clock_label: "Mar 08, 2025 12:00:00 UTC",
        advance_options: [
          {"Advance 1 hour", 3_600},
          {"Advance 1 day", 86_400},
          {"Advance 3 days", 259_200}
        ],
        scenario_state: fixture.state
      })
    end

    defp shell_assigns(page_title, current_path) do
      %{
        brand: %{
          app_name: "Billing",
          logo_url: nil,
          accent_hex: "#5D79F6",
          accent_contrast_hex: "#FAFBFC"
        },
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
