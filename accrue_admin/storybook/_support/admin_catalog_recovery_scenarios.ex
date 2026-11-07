if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios do
    @moduledoc "Deterministic local observation fixtures for Recovery production renderers."

    @overview_id "screen.recovery.overview"
    @campaign_id "screen.recovery.campaign"
    @subscription_id "sub_storybook_recovery_01"
    @recovery_path "/billing/analytics/recovery?window=30d"

    @doc "Returns the source entry and proof lane for one deterministic story state."
    def attributes(entry_id, state) when is_atom(state),
      do: attributes(entry_id, to_string(state))

    def attributes(@overview_id, "default") do
      %{
        entry_id: @overview_id,
        state: "default",
        job: "Review recorded payment-recovery observations and the active retry queue.",
        proof_lane: "Synthetic demo scenario rendered by RecoveryLive.render/1",
        observed_at: ~U[2026-10-26 12:00:00Z],
        selected_window: "30d",
        subscription_id: @subscription_id
      }
    end

    def attributes(@campaign_id, "default") do
      %{
        entry_id: @campaign_id,
        state: "default",
        job: "Inspect one subscription's recorded campaign timeline and return to Recovery.",
        proof_lane: "Synthetic local event scenario rendered by CampaignLive.render/1",
        observed_at: ~U[2026-10-26 12:00:00Z],
        selected_window: "30d",
        subscription_id: @subscription_id
      }
    end

    def attributes(entry_id, state) do
      raise ArgumentError,
            "unsupported recovery story state #{inspect(state)} for #{inspect(entry_id)}"
    end

    @doc "Returns deterministic assigns for the named production LiveView renderer."
    def assigns!(entry_id, state) do
      fixture = attributes(entry_id, state)

      case fixture.entry_id do
        @overview_id -> overview_assigns(fixture)
        @campaign_id -> campaign_assigns(fixture)
      end
    end

    defp overview_assigns(fixture) do
      Map.merge(shell_assigns("Payment recovery", "/billing/analytics/recovery"), %{
        window: fixture.selected_window,
        window_selector_base_path: "/billing/analytics/recovery",
        stats: %{
          recovered: [%{currency: "usd", cents: 12_345}],
          lost: [%{currency: "usd", cents: 4_567}]
        },
        kpi_pairs: [
          %{currency: "USD", recovered_str: "$123.45", exhausted_str: "$45.67"}
        ],
        funnel: %{entered: 8, recovered: 3, exhausted: 2, active: 3},
        at_risk: [at_risk_row(fixture.subscription_id)],
        recovery_loading?: false,
        recovery_error: nil
      })
    end

    defp campaign_assigns(fixture) do
      invoice_id = "in_storybook_recovery_01"

      Map.merge(
        shell_assigns(
          "Payment retry history",
          "/billing/analytics/recovery/subscriptions/#{fixture.subscription_id}"
        ),
        %{
          return_destination: %{path: @recovery_path, label: "Back to Recovery"},
          subscription_id: fixture.subscription_id,
          arcs: [
            {"campaign_storybook_01",
             [
               %{
                 id: "evt_storybook_recovery_started",
                 type: "dunning.campaign_started",
                 inserted_at: ~U[2026-10-24 09:00:00Z],
                 data: %{
                   "campaign_anchor" => "2026-10-24T09:00:00Z",
                   "invoice_id" => invoice_id,
                   "failure_code" => "card_declined"
                 }
               },
               %{
                 id: "evt_storybook_recovery_step",
                 type: "dunning.step_sent",
                 inserted_at: ~U[2026-10-25 09:00:00Z],
                 data: %{
                   "campaign_anchor" => "2026-10-24T09:00:00Z",
                   "invoice_id" => invoice_id,
                   "step" => "email_1"
                 }
               }
             ]}
          ],
          invoice_map: %{
            invoice_id => %{status: :open, amount_due_cents: 4_500}
          }
        }
      )
    end

    defp at_risk_row(subscription_id) do
      %{
        subscription_id: subscription_id,
        customer_id: "cus_storybook_recovery_01",
        customer_label: "Recovery investigation example",
        amount_due_minor: 4_500,
        currency: "usd",
        days_in_campaign: 2,
        current_step: 1,
        next_step_eta: ~U[2026-10-27 09:00:00Z],
        current_status: "past_due",
        failure_reason: %{
          "failure_code" => "card_declined",
          "failure_message" => "Payment method was declined."
        }
      }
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
