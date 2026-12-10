if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios do
    @moduledoc "Deterministic local observation fixtures for Recovery production renderers."

    @overview_id "screen.recovery.overview"
    @campaign_id "screen.recovery.campaign"
    @subscription_id "00eec6be-de64-472f-bdd0-0bb637cf08ac"
    @customer_id "00660654-9a85-43ce-967f-a9fb0510b410"
    @invoice_id "in_Q8mL3pV7kR2nT6"
    @recovery_path "/billing/analytics/recovery?window=30d"
    @overview_states ~w(boundary default duplicate_labels empty failure loading long_content quiet_queue unknown_evidence)
    @campaign_states ~w(default empty unknown_evidence boundary long_content)

    @doc "Returns the source entry and proof lane for one deterministic story state."
    def attributes(entry_id, state) when is_atom(state),
      do: attributes(entry_id, to_string(state))

    def attributes(@overview_id, state) when state in @overview_states do
      %{
        entry_id: @overview_id,
        state: state,
        job: "Review the current payment retry queue, then select a UTC interval for recorded recovery outcomes.",
        proof_lane:
          "Synthetic local assigns rendered by RecoveryLive.render/1; no query or provider is started.",
        observed_at: ~U[2026-11-27 12:00:00Z],
        selected_window: "30d",
        subscription_id: overview_subscription_id(state),
        evidence_limit:
          "Recorded event observations and the current local retry queue retain different denominators; fixture time does not assert query freshness."
      }
    end

    def attributes(@campaign_id, state) when state in @campaign_states do
      %{
        entry_id: @campaign_id,
        state: state,
        job: "Inspect one subscription's recorded campaign timeline and return to Recovery.",
        proof_lane:
          "Synthetic local event assigns rendered by CampaignLive.render/1; no route mount or provider call is made.",
        observed_at: ~U[2026-11-27 12:00:00Z],
        selected_window: "30d",
        subscription_id: campaign_subscription_id(state),
        evidence_limit:
          "The timeline is local event history and does not establish current processor status or freshness."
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
      Map.merge(
        shell_assigns("Payment recovery", "/billing/analytics/recovery"),
        Map.merge(
          %{
            window: fixture.selected_window,
            window_selector_base_path: "/billing/analytics/recovery",
            report_since:
              DateTime.add(
                fixture.observed_at,
                -window_days(fixture.selected_window) * 86_400,
                :second
              ),
            report_until: fixture.observed_at
          },
          overview_state_assigns(fixture)
        )
      )
    end

    defp window_days("7d"), do: 7
    defp window_days("90d"), do: 90
    defp window_days(_), do: 30

    defp campaign_assigns(fixture) do
      invoice_id = @invoice_id

      Map.merge(
        shell_assigns(
          "Payment retry history",
          "/billing/analytics/recovery/subscriptions/#{fixture.subscription_id}"
        ),
        Map.merge(
          %{
            return_destination: %{path: @recovery_path, label: "Back to Recovery"},
            subscription_id: fixture.subscription_id
          },
          campaign_state_assigns(fixture, invoice_id)
        )
      )
    end

    defp overview_state_assigns(%{state: "default"} = fixture) do
      %{
        stats: %{
          recovered: [%{currency: "usd", cents: 12_345}],
          lost: [%{currency: "usd", cents: 4_567}]
        },
        kpi_pairs: [%{currency: "USD", recovered_str: "$123.45", exhausted_str: "$45.67"}],
        funnel: %{entered: 8, recovered: 3, exhausted: 2, active: 3},
        at_risk: [at_risk_row(fixture.subscription_id)],
        recovery_loading?: false,
        recovery_error: nil
      }
    end

    defp overview_state_assigns(%{state: "loading"}) do
      ready_overview_assigns()
      |> Map.put(:recovery_loading?, true)
    end

    defp overview_state_assigns(%{state: "empty"}), do: ready_overview_assigns()

    defp overview_state_assigns(%{state: "quiet_queue"}) do
      %{
        stats: %{
          recovered: [%{currency: "usd", cents: 12_345}],
          lost: [%{currency: "usd", cents: 4_567}]
        },
        kpi_pairs: [%{currency: "USD", recovered_str: "$123.45", exhausted_str: "$45.67"}],
        funnel: %{entered: 5, recovered: 3, exhausted: 2, active: 0},
        at_risk: [],
        recovery_loading?: false,
        recovery_error: nil
      }
    end

    defp overview_state_assigns(%{state: "failure"}) do
      ready_overview_assigns()
      |> Map.put(:recovery_error, AccrueAdmin.Copy.recovery_data_error_copy())
    end

    defp overview_state_assigns(%{state: "unknown_evidence"}) do
      %{
        stats: %{
          recovered: [%{currency: "usd", cents: 12_345}],
          lost: [%{currency: "usd", cents: nil}]
        },
        kpi_pairs: [
          %{
            currency: "USD",
            recovered_str: "$123.45",
            exhausted_str: "Amount unavailable"
          }
        ],
        funnel: %{entered: 2, recovered: 1, exhausted: 0, active: 1},
        at_risk: [],
        recovery_loading?: false,
        recovery_error: nil
      }
    end

    defp overview_state_assigns(%{state: "boundary"}) do
      %{
        stats: %{recovered: [%{currency: "usd", cents: 0}], lost: [%{currency: "usd", cents: 0}]},
        kpi_pairs: [%{currency: "USD", recovered_str: "$0.00", exhausted_str: "$0.00"}],
        funnel: %{entered: 2, recovered: 1, exhausted: 1, active: 0},
        at_risk: [],
        recovery_loading?: false,
        recovery_error: nil
      }
    end

    defp overview_state_assigns(%{state: "long_content"} = fixture) do
      %{
        stats: %{recovered: [], lost: []},
        kpi_pairs: [],
        funnel: %{entered: 1, recovered: 0, exhausted: 0, active: 1},
        at_risk: [
          at_risk_row(fixture.subscription_id, %{
            customer_label:
              "<script>phase256-recovery</script> 顧客🧾 " <>
                String.duplicate("Long recovery label ", 12),
            failure_reason: %{
              "failure_code" => "card_declined",
              "failure_message" => "<script>failure detail</script> 顧客🧾"
            }
          })
        ],
        recovery_loading?: false,
        recovery_error: nil
      }
    end

    defp overview_state_assigns(%{state: "duplicate_labels"}) do
      %{
        stats: %{recovered: [], lost: []},
        kpi_pairs: [],
        funnel: %{entered: 2, recovered: 0, exhausted: 0, active: 2},
        at_risk: [
          at_risk_row("sub_storybook_recovery_duplicate_a", %{
            customer_label: "Shared recovery label"
          }),
          at_risk_row("sub_storybook_recovery_duplicate_b", %{
            customer_label: "Shared recovery label"
          })
        ],
        recovery_loading?: false,
        recovery_error: nil
      }
    end

    defp ready_overview_assigns do
      %{
        stats: %{recovered: [], lost: []},
        kpi_pairs: [],
        funnel: %{entered: 0, recovered: 0, exhausted: 0, active: 0},
        at_risk: [],
        recovery_loading?: false,
        recovery_error: nil
      }
    end

    defp campaign_state_assigns(%{state: "default"}, invoice_id) do
      %{
        arcs: [
          {"2026-11-24T15:05:00Z",
           [
             %{
               id: "evt_1R9mK4pQ7vL2nT6hC9dN",
               type: "dunning.campaign_started",
               inserted_at: ~U[2026-11-24 15:05:00Z],
               data: %{
                 "campaign_anchor" => "2026-11-24T15:05:00Z",
                 "invoice_id" => invoice_id,
                 "invoice_number" => "INV-2026-0042",
                 "failure_code" => "card_declined",
                 "failure_message" => "The issuing bank declined the saved card."
               }
             },
             %{
               id: "evt_1R9nP4vK8mL2qT6c",
               type: "dunning.step_sent",
               inserted_at: ~U[2026-11-25 15:05:00Z],
               data: %{
                 "campaign_anchor" => "2026-11-24T15:05:00Z",
                 "invoice_id" => invoice_id,
                 "step" => "email_1",
                 "step_index" => 1,
                 "delivery_status" => "sent"
               }
             }
           ]}
        ],
        invoice_map: %{
          invoice_id => %{
            status: :open,
            amount_due_cents: 12_500,
            number: "INV-2026-0042",
            customer_id: @customer_id
          }
        }
      }
    end

    defp campaign_state_assigns(%{state: "empty"}, _invoice_id),
      do: %{arcs: [], invoice_map: %{}}

    defp campaign_state_assigns(%{state: "unknown_evidence"}, _invoice_id) do
      %{
        arcs: [
          {"campaign_unknown_time",
           [
             %{
               id: "evt_storybook_recovery_unknown_time",
               type: "dunning.step_sent",
               inserted_at: nil,
               data: %{"campaign_anchor" => "unknown-time", "step" => "email_1"}
             }
           ]}
        ],
        invoice_map: %{}
      }
    end

    defp campaign_state_assigns(%{state: "boundary"}, _invoice_id) do
      %{
        arcs: [
          {"campaign_boundary",
           [
             %{
               id: "evt_storybook_recovery_one_cent",
               type: "dunning.recovered",
               inserted_at: ~U[2026-10-25 09:00:00Z],
               data: %{"campaign_anchor" => "one-cent", "mrr_value_cents" => 1}
             }
           ]}
        ],
        invoice_map: %{}
      }
    end

    defp campaign_state_assigns(%{state: "long_content"}, _invoice_id) do
      long_text =
        "<script>phase256-recovery-campaign</script> 顧客🧾 " <>
          String.duplicate("Recorded event detail ", 12)

      %{
        arcs: [
          {"campaign_long_content",
           [
             %{
               id: "evt_storybook_recovery_long_" <> String.duplicate("event-", 12),
               type: "dunning.campaign_started",
               inserted_at: ~U[2026-10-24 09:00:00Z],
               data: %{
                 "campaign_anchor" => "long-content",
                 "failure_reason" => long_text
               }
             }
           ]}
        ],
        invoice_map: %{}
      }
    end

    defp at_risk_row(subscription_id, overrides \\ %{}) do
      Map.merge(
        %{
          subscription_id: subscription_id,
          customer_id: @customer_id,
          customer_label: "Riverside Dental",
          amount_due_minor: 12_500,
          currency: "usd",
          days_in_campaign: 3,
          current_step: 1,
          next_step_eta: ~U[2026-11-28 15:05:00Z],
          current_status: "past_due",
          failure_reason: %{
            "failure_code" => "card_declined",
            "failure_message" => "The issuing bank declined the saved card."
          }
        },
        overrides
      )
    end

    defp campaign_subscription_id("long_content"),
      do: "sub_storybook_recovery_long_" <> String.duplicate("segment-", 16)

    defp campaign_subscription_id(_state), do: @subscription_id

    defp overview_subscription_id("long_content"),
      do: "sub_storybook_recovery_long_" <> String.duplicate("segment-", 16)

    defp overview_subscription_id(_state), do: @subscription_id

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
