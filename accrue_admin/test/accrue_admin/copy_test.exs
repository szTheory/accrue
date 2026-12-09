defmodule AccrueAdmin.CopyTest do
  use ExUnit.Case, async: true

  alias AccrueAdmin.Copy

  alias AccrueAdmin.Copy.{
    BillingEvent,
    Connect,
    Coupon,
    Invoice,
    Locked,
    PromotionCode,
    Subscription
  }

  @vague_standalone ~r/\A(?:failed|forbidden|invalid|not found|could not load|something went wrong|oops)\.?\z/i
  @raw_generic_guard ~r/No results|Try again|Submit|Continue|Something went wrong/
  @voice_guard ~r/\b(production-grade|batteries-included|bank-grade|modern alternative|seamless|powerful|robust|effortless|best-in-class|world-class|wallet|funds)\b/i

  test "PAGE-02 and CPY-01 page state helpers distinguish state classes" do
    states = %{
      true_empty:
        Copy.page_state_copy(:true_empty,
          resource: "billing records",
          owner_scope: "organization org_phase191"
        ),
      filtered_empty:
        Copy.page_state_copy(:filtered_empty,
          resource: "invoice records",
          owner_scope: "organization org_phase191"
        ),
      data_unavailable:
        Copy.page_state_copy(:data_unavailable,
          resource: "webhook delivery data",
          recovery: "retry from the Webhooks queue"
        ),
      permission_denied:
        Copy.page_state_copy(:permission_denied,
          object: "invoice in_phase191",
          owner_scope: "organization org_phase191"
        ),
      disconnected: Copy.page_state_copy(:disconnected, resource: "billing actions"),
      reconnecting: Copy.page_state_copy(:reconnecting, resource: "billing actions"),
      recoverable_error:
        Copy.page_state_copy(:recoverable_error,
          resource: "Connect account acct_phase191",
          owner_scope: "organization org_phase191",
          recovery: "retry from the Connect list"
        )
    }

    assert states.true_empty.heading == "No billing records yet"
    assert states.filtered_empty.heading == "No records match these filters"
    assert states.permission_denied.heading == "Access restricted"
    assert states.disconnected.body == "Connection lost. Reconnecting before actions can run."

    assert states.reconnecting.body ==
             "Connection restored. Review the current state before running an action."

    headings = states |> Map.values() |> Enum.map(& &1.heading)
    bodies = states |> Map.values() |> Enum.map(& &1.body)

    assert Enum.uniq(headings) == headings
    assert Enum.uniq(bodies) == bodies

    assert states.true_empty.body =~ "Accrue records activity"
    assert states.filtered_empty.body =~ "Change the filters"
    assert states.data_unavailable.body =~ "webhook delivery data"
    assert String.downcase(states.data_unavailable.body) =~ "retry from the webhooks queue"
    assert states.permission_denied.body =~ "invoice in_phase191"
    assert states.permission_denied.body =~ "organization org_phase191"
    assert states.recoverable_error.body =~ "Connect account acct_phase191"
    assert states.recoverable_error.body =~ "logs"

    refute_vague_copy!(states)
  end

  test "billing ownership and tax keep a shared label outside the invoice queue" do
    assert Copy.billing_owner_tax_label() == "Ownership and tax"
    assert Copy.invoices_column_collection() == "Collection method"
  end

  test "CPY-02 destructive and consequential helpers name object, billing effect, and audit consequence" do
    invoice =
      Invoice.invoice_confirm_workflow_message(
        "Void invoice",
        "invoice in_phase191",
        "move the invoice to void without contacting the processor",
        "record an admin audit row for the invoice action",
        Invoice.invoice_confirm_source_event_suffix("evt_phase191")
      )

    subscription =
      Subscription.subscription_confirm_workflow_message("cancel_now",
        subscription_id: "sub_phase191",
        customer_id: "cus_phase191",
        source_event_id: "evt_phase191"
      )

    charge =
      Copy.charge_refund_confirm_message(
        charge_id: "ch_phase191",
        amount: "$12.00 USD",
        audit_subject: "refund ledger row"
      )

    single_webhook =
      Locked.single_replay_confirmation("wh_phase191",
        owner_scope: "organization org_phase191"
      )

    bulk_webhooks = Copy.webhooks_retry_confirm_question(3)

    assert invoice =~ "Void invoice"
    assert invoice =~ "invoice in_phase191"
    assert invoice =~ "void"
    assert invoice =~ "admin audit row"
    assert invoice =~ "evt_phase191"

    assert subscription =~ "sub_phase191"
    assert subscription =~ "cus_phase191"
    assert subscription =~ "billing period"
    assert subscription =~ "admin audit row"
    assert subscription =~ "evt_phase191"
    assert single_webhook =~ "Owner scope: organization org_phase191"

    assert charge =~ "Refund charge ch_phase191"
    assert charge =~ "$12.00 USD"
    assert charge =~ "refund ledger row"
    assert charge =~ "admin audit row"

    assert single_webhook =~ "Replay webhook wh_phase191"
    assert single_webhook =~ "organization org_phase191"
    assert single_webhook =~ "admin audit event"

    assert bulk_webhooks =~ "Replay 3 selected deliveries?"
    assert bulk_webhooks =~ "Only deliveries still eligible when confirmed will be queued"
    assert bulk_webhooks =~ "Queue acceptance does not mean processing is complete"
    assert Copy.webhooks_retry_cancel_label() == "Keep deliveries"

    refute_vague_copy!([
      invoice,
      subscription,
      charge,
      single_webhook,
      bulk_webhooks,
      Copy.webhooks_retry_cancel_label()
    ])
  end

  test "CPY-03 domain vocabulary stays exact across copy modules" do
    strings = [
      Copy.invoices_index_headline(),
      Copy.subscriptions_index_empty_copy(),
      Copy.charges_index_empty_copy(),
      Coupon.coupon_index_headline(),
      PromotionCode.promotion_codes_index_headline(),
      Connect.connect_accounts_headline(),
      BillingEvent.billing_events_heading_organization(),
      Locked.owner_access_denied(),
      Copy.webhooks_index_empty_copy()
    ]

    joined = strings |> Enum.join(" ") |> String.downcase()

    for required <- [
          "invoice",
          "subscription",
          "charge",
          "coupon",
          "promotion code",
          "connect",
          "event",
          "webhook",
          "organization"
        ] do
      assert joined =~ required
    end

    refute_vague_copy!(strings)
  end

  test "Phase 197 list copy helpers expose JTBD headings and state-specific copy" do
    pages = [
      %{
        heading: Copy.customers_list_heading(),
        subtitle: Copy.customers_list_subtitle(),
        expected_heading: "Customers",
        expected_subtitle: "Look up a customer and inspect their billing state.",
        states: [
          Copy.customers_list_first_run_empty_title(),
          Copy.customers_list_filtered_empty_title(),
          Copy.customers_list_loading_label()
        ],
        labels: [
          Copy.customers_list_default_lens_label(),
          Copy.customers_list_all_lens_label(),
          Copy.customers_list_missing_payment_method_label()
        ],
        result_label: Copy.customers_list_result_label_pair()
      },
      %{
        heading: Copy.invoices_list_heading(),
        subtitle: Copy.invoices_list_subtitle(),
        expected_heading: "Invoices",
        expected_subtitle: "Review outstanding balances and invoice history.",
        states: [
          Copy.invoices_list_first_run_empty_title(),
          Copy.invoices_list_queue_empty_title(),
          Copy.invoices_list_filtered_empty_title(),
          Copy.invoices_list_loading_label()
        ],
        labels: [
          Copy.invoices_list_default_lens_label(),
          Copy.invoices_list_all_lens_label()
        ],
        result_label: Copy.invoices_list_result_label_pair()
      },
      %{
        heading: Copy.payments_list_heading(),
        subtitle: Copy.payments_list_subtitle(),
        expected_heading: "Payments",
        expected_subtitle: "Review payments, investigate failures, and check recorded fees.",
        states: [
          Copy.payments_list_first_run_empty_title(),
          Copy.payments_list_queue_empty_title(),
          Copy.payments_list_filtered_empty_title(),
          Copy.payments_list_loading_label()
        ],
        labels: [
          Copy.payments_list_default_lens_label(),
          Copy.payments_list_all_lens_label()
        ],
        result_label: Copy.payments_list_result_label_pair()
      },
      %{
        heading: Copy.coupons_list_heading(),
        subtitle: Copy.coupons_list_subtitle(),
        expected_heading: "Coupons",
        expected_subtitle: "Review stored terms and recorded validity for each coupon.",
        states: [
          Copy.coupons_list_first_run_empty_title(),
          Copy.coupons_list_queue_empty_title(),
          Copy.coupons_list_filtered_empty_title(),
          Copy.coupons_list_loading_label()
        ],
        labels: [
          Copy.coupons_list_default_lens_label(),
          Copy.coupons_list_all_lens_label()
        ],
        result_label: Copy.coupons_list_result_label_pair()
      },
      %{
        heading: Copy.promotion_codes_list_heading(),
        subtitle: Copy.promotion_codes_list_subtitle(),
        expected_heading: "Promotion codes",
        expected_subtitle: "Review customer-facing codes tied to coupons.",
        states: [
          Copy.promotion_codes_list_first_run_empty_title(),
          Copy.promotion_codes_list_queue_empty_title(),
          Copy.promotion_codes_list_filtered_empty_title(),
          Copy.promotion_codes_list_loading_label()
        ],
        labels: [
          Copy.promotion_codes_list_default_lens_label(),
          Copy.promotion_codes_list_all_lens_label()
        ],
        result_label: Copy.promotion_codes_list_result_label_pair()
      },
      %{
        heading: Copy.webhooks_list_heading(),
        subtitle: Copy.webhooks_list_subtitle(),
        expected_heading: "Webhooks",
        expected_subtitle: "Inspect webhook deliveries that need operator action.",
        states: [
          Copy.webhooks_list_first_run_empty_title(),
          Copy.webhooks_list_queue_empty_title(),
          Copy.webhooks_list_filtered_empty_title(),
          Copy.webhooks_list_loading_label()
        ],
        labels: [
          Copy.webhook_endpoint_label(:default, "stripe"),
          Copy.webhook_endpoint_label(:connect, "stripe")
        ],
        result_label: Copy.webhooks_list_result_label_pair()
      },
      %{
        heading: Copy.events_list_heading(),
        subtitle: Copy.events_list_subtitle(),
        expected_heading: "Audit Events",
        expected_subtitle: "Find what changed, when it happened, and how it was recorded.",
        states: [
          Copy.events_list_first_run_empty_title(),
          Copy.events_list_filtered_empty_title(),
          Copy.events_list_loading_label()
        ],
        labels: [
          Copy.events_list_default_lens_label(),
          Copy.events_list_all_lens_label(),
          Copy.events_list_admin_changes_label()
        ],
        result_label: Copy.events_list_result_label_pair()
      },
      %{
        heading: Copy.connect_accounts_list_heading(),
        subtitle: Copy.connect_accounts_list_subtitle(),
        expected_heading: "Connected accounts",
        expected_subtitle: "Find connected accounts that need onboarding or capability work.",
        states: [
          Copy.connect_accounts_list_first_run_empty_title(),
          Copy.connect_accounts_list_queue_empty_title(),
          Copy.connect_accounts_list_filtered_empty_title(),
          Copy.connect_accounts_list_loading_label()
        ],
        labels: [
          Copy.connect_accounts_list_default_lens_label(),
          Copy.connect_accounts_list_all_lens_label()
        ],
        result_label: Copy.connect_accounts_list_result_label_pair()
      }
    ]

    for page <- pages do
      assert page.heading == page.expected_heading
      assert page.subtitle == page.expected_subtitle
      assert Enum.uniq(page.states) == page.states
      assert Enum.all?(page.states, &(&1 != ""))
      assert Enum.all?(page.labels, &(&1 != ""))
      assert {singular, plural} = page.result_label
      assert singular != plural

      refute_vague_copy!([page.heading, page.subtitle | page.states ++ page.labels])
    end
  end

  test "not-found copy names recovery instead of ending at a bare missing state" do
    samples = [
      Invoice.invoice_not_found(),
      Copy.charge_not_found(),
      Coupon.coupon_not_found(),
      PromotionCode.promotion_code_not_found(),
      Connect.connect_account_not_found(),
      BillingEvent.billing_event_not_found()
    ]

    for sample <- samples do
      refute sample =~ @vague_standalone
      assert sample =~ "Open"
      assert sample =~ "owner scope"
    end
  end

  test "catalog copy distinguishes definitions, codes, empty states and unknown limits" do
    assert Coupon.coupon_index_headline() == "Coupons"
    assert PromotionCode.promotion_codes_index_headline() == "Promotion codes"
    assert Coupon.coupon_kpi_meta_promotion_codes_child() =~ "Separate child-code surface"

    assert Coupon.coupon_kpi_meta_redemptions_cap() == "Limit not recorded"
    assert Coupon.coupon_unknown_value() == "Not recorded"
    assert Coupon.coupon_redemptions_unknown() == "Redemption count not recorded"
    assert PromotionCode.promotion_code_kpi_meta_unlimited_cap() == "Limit not recorded"
    assert PromotionCode.promotion_code_unknown_value() == "Not recorded"
    assert PromotionCode.promotion_code_redemptions_unknown() == "Redemption count not recorded"

    assert Coupon.coupons_list_first_run_empty_title() == "No coupons yet."
    assert Coupon.coupons_list_filtered_empty_title() == "No coupons match these filters."

    assert Coupon.coupon_promotion_code_unavailable("cpn_missing") ==
             "Coupon record unavailable (cpn_missing)"

    assert PromotionCode.promotion_codes_list_first_run_empty_title() ==
             "No promotion codes yet."

    assert PromotionCode.promotion_codes_list_filtered_empty_title() ==
             "No promotion codes match these filters."

    assert PromotionCode.promotion_code_coupon_unavailable("cpn_missing") ==
             "Coupon record unavailable (cpn_missing)"

    assert PromotionCode.promotion_code_detail_no_coupon_projection() ==
             "No coupon projection is linked to this promotion code."
  end

  test "routine collection labels are humanized while unknown values stay unknown" do
    assert Copy.invoices_collection_method_label(:charge_automatically) == "Auto-charge"
    assert Copy.invoices_collection_method_label("automatic") == "Auto-charge"
    assert Copy.invoices_collection_method_label("send_invoice") == "Send invoice"
    assert Copy.invoices_collection_method_label(nil) == "Unknown"
    assert Copy.invoices_collection_method_label("future_provider_enum") == "Unknown"
  end

  test "CPY-01 command-palette no-results copy names the billing search domain" do
    copy = Copy.global_search_no_results_copy("missing-acme")

    assert copy ==
             ~s(No billing records match "missing-acme". Adjust the search or open the customers list.)

    refute copy =~ ~r/\bno results\b/i
    refute_vague_copy!(copy)
  end

  test "CPY-01 repeated action hidden-context helpers name object and next action" do
    contexts = [
      Copy.action_hidden_context("Change",
        resource: "collection method",
        object: "invoice in_phase199"
      ),
      Copy.action_hidden_context("View",
        resource: "recovery activity",
        object: "subscription sub_phase199"
      ),
      Copy.action_hidden_context("Replay",
        resource: "webhook delivery",
        object: "evt_phase199_dead"
      )
    ]

    assert contexts == [
             "Change collection method for invoice in_phase199",
             "View recovery activity for subscription sub_phase199",
             "Replay webhook delivery for evt_phase199_dead"
           ]

    refute_vague_copy!(contexts)
  end

  test "CPY-01 resource state helpers cover required page states for page call sites" do
    resources = %{
      customers: "customer",
      invoices: "invoice",
      subscriptions: "subscription",
      payments: "payment",
      connect_accounts: "connected account",
      webhooks: "webhook",
      events: "event",
      coupons: "coupon",
      promotion_codes: "promotion code",
      dunning: "dunning"
    }

    required_states = [
      :first_run_empty,
      :queue_empty,
      :filtered_empty,
      :loading,
      :error,
      :permission_denied
    ]

    for {resource, label} <- resources do
      copies =
        Map.new(required_states, fn state ->
          copy =
            Copy.resource_state_copy(resource, state,
              object: "#{label} phase199",
              owner_scope: "organization org_phase199"
            )

          assert %{heading: heading, body: body} = copy
          assert heading != ""
          assert body != ""
          assert heading != body

          text = String.downcase("#{heading} #{body}")

          accepted_terms =
            if resource == :dunning, do: ["dunning", "payment retry"], else: [label]

          assert Enum.any?(accepted_terms, &String.contains?(text, &1))

          {state, copy}
        end)

      headings = copies |> Map.values() |> Enum.map(& &1.heading)
      bodies = copies |> Map.values() |> Enum.map(& &1.body)

      assert Enum.uniq(headings) == headings
      assert Enum.uniq(bodies) == bodies
      next_step = if resource == :customers, do: "change the filters", else: "reset the filters"
      assert copies.filtered_empty.body =~ next_step
      assert copies.permission_denied.body =~ "organization org_phase199"
      assert copies.loading.heading =~ "Loading"
      assert copies.error.heading =~ "could not load"
      assert copies.error.body =~ "reload"
      assert copies.permission_denied.heading =~ "restricted"
      refute copies.permission_denied.body =~ "reload"
      refute copies.permission_denied.body =~ "retry"

      refute_vague_copy!(Map.values(copies))
    end
  end

  test "dunning collection feedback stays separate from subscription history" do
    queue_empty = Copy.resource_state_copy(:dunning, :queue_empty)
    loading = Copy.resource_state_copy(:dunning, :loading)

    subscription_history =
      Copy.resource_state_copy(:dunning, :queue_empty, surface: :subscription_detail)

    assert queue_empty.heading == "No subscriptions currently need payment retry"
    assert queue_empty.body == "No subscriptions are currently in an active payment retry."
    refute queue_empty.body =~ "recovered"
    refute queue_empty.body =~ "exhausted"

    assert loading.heading == "Loading at-risk subscriptions"
    assert loading.body == "Checking which subscriptions currently need payment retry."
    refute loading.body =~ "window"

    assert subscription_history.body == Copy.dunning_empty_state_body()
    refute subscription_history.body == queue_empty.body
  end

  test "CPY-01 list and recovery page call sites use the shared resource-state helpers" do
    call_sites = %{
      "lib/accrue_admin/live/customers_live.ex" => :customers,
      "lib/accrue_admin/live/invoices_live.ex" => :invoices,
      "lib/accrue_admin/live/charges_live.ex" => :payments,
      "lib/accrue_admin/live/webhooks_live.ex" => :webhooks,
      "lib/accrue_admin/live/connect_accounts_live.ex" => :connect_accounts,
      "lib/accrue_admin/live/subscriptions_live.ex" => :subscriptions,
      "lib/accrue_admin/live/coupons_live.ex" => :coupons,
      "lib/accrue_admin/live/promotion_codes_live.ex" => :promotion_codes,
      "lib/accrue_admin/live/events_live.ex" => :events,
      "lib/accrue_admin/live/analytics/recovery_live.ex" => :dunning
    }

    for {path, resource} <- call_sites do
      source = File.read!(Path.expand("../../#{path}", __DIR__))

      assert source =~ "Copy.resource_state_copy(:#{resource}",
             "#{path} must route list-state copy through Copy.resource_state_copy/3"
    end
  end

  test "CPY-01 detail and campaign page call sites use shared copy helpers" do
    call_sites = %{
      "lib/accrue_admin/live/customer_live.ex" => [
        "Copy.resource_state_copy(:subscriptions",
        "Copy.resource_state_copy(:invoices",
        "Copy.resource_state_copy(:payments"
      ],
      "lib/accrue_admin/live/invoice_live.ex" => [
        "Copy.action_hidden_context(",
        "Copy.Invoice.invoice_action_unavailable("
      ],
      "lib/accrue_admin/live/charge_live.ex" => [
        "Copy.action_hidden_context(",
        "Copy.resource_state_copy(:payments"
      ],
      "lib/accrue_admin/live/webhook_live.ex" => [
        "Copy.Locked.replay_blocked()",
        "Copy.webhook_replay_unavailable_status(@webhook.status)"
      ],
      "lib/accrue_admin/live/connect_account_live.ex" => [
        "Copy.action_hidden_context(",
        "AccrueAdmin.Copy.Connect.connect_account_provider_snapshot_note()"
      ],
      "lib/accrue_admin/live/subscription_live.ex" => [
        "Copy.action_hidden_object_context(",
        "Copy.resource_state_copy(:subscriptions",
        "Copy.dunning_empty_state_body()"
      ],
      "lib/accrue_admin/live/coupon_live.ex" => [
        "AccrueAdmin.Copy.coupon_detail_promotion_codes_description()",
        "AccrueAdmin.Copy.coupon_detail_promotion_codes_empty()"
      ],
      "lib/accrue_admin/live/promotion_code_live.ex" => [
        "Copy.PromotionCode.promotion_code_coupon_unavailable(",
        "Copy.PromotionCode.promotion_code_status_unknown()"
      ],
      "lib/accrue_admin/live/event_live.ex" => [
        "Copy.event_detail_related_resources_empty()",
        "Copy.BillingEvent.event_detail_no_linked_webhook()"
      ],
      "lib/accrue_admin/live/analytics/campaign_live.ex" => [
        "Copy.resource_state_copy(:dunning",
        "Copy.action_hidden_context("
      ]
    }

    for {path, patterns} <- call_sites do
      source = File.read!(Path.expand("../../#{path}", __DIR__))

      for pattern <- patterns do
        assert source =~ pattern,
               "#{path} must include #{pattern} so detail/campaign copy routes through the Copy helper surface"
      end
    end
  end

  test "CPY-01 generated browser fixture exports copy used by Phase 199 browser checks" do
    fixture =
      "../../../examples/accrue_host/e2e/generated/copy_strings.json"
      |> Path.expand(__DIR__)
      |> File.read!()
      |> Jason.decode!()

    exporter_source =
      "../../lib/mix/tasks/accrue_admin.export_copy_strings.ex"
      |> Path.expand(__DIR__)
      |> File.read!()

    required_exports = %{
      "data_table_clear_filters_label" => Copy.data_table_clear_filters_label(),
      "customer_payment_methods_set_default_action" =>
        Copy.customer_payment_methods_set_default_action(),
      "customer_payment_methods_delete_action" => Copy.customer_payment_methods_delete_action(),
      "customer_payment_methods_cancel_action" => Copy.customer_payment_methods_cancel_action()
    }

    for {name, expected} <- required_exports do
      assert exporter_source =~ name, "#{name} must be allow-listed for browser fixtures"
      assert fixture[name] == expected, "#{name} must match AccrueAdmin.Copy"
    end
  end

  test "generated copy export exactly matches the checked-in browser fixture" do
    temp_dir =
      Path.join(
        System.tmp_dir!(),
        "accrue-copy-strings-#{Base.encode16(:crypto.strong_rand_bytes(16))}"
      )

    assert :ok = File.mkdir(temp_dir)

    output = Path.join(temp_dir, "copy_strings.json")

    fixture =
      Path.expand("../../../examples/accrue_host/e2e/generated/copy_strings.json", __DIR__)

    on_exit(fn -> File.rm_rf(temp_dir) end)

    assert {_, 0} =
             System.cmd("mix", ["accrue_admin.export_copy_strings", "--out", output],
               cd: Path.expand("../..", __DIR__),
               stderr_to_stdout: true
             )

    assert File.read!(output) == File.read!(fixture)
  end

  test "CPY-01 copy modules avoid generic fallbacks and bare action terms" do
    assert copy_module_guard(@raw_generic_guard) == []
  end

  test "CPY-01 copy modules stay within measured admin voice" do
    assert copy_module_guard(@voice_guard) == []
  end

  defp refute_vague_copy!(%{} = copy_map) do
    copy_map
    |> Map.values()
    |> Enum.each(&refute_vague_copy!/1)
  end

  defp refute_vague_copy!(%{heading: heading, body: body}) do
    refute heading =~ @vague_standalone
    refute body =~ @vague_standalone
  end

  defp refute_vague_copy!(strings) when is_list(strings) do
    Enum.each(strings, &refute_vague_copy!/1)
  end

  defp refute_vague_copy!(string) when is_binary(string) do
    refute string =~ @vague_standalone
  end

  defp copy_module_guard(pattern) do
    [Path.expand("../../lib/accrue_admin/copy.ex", __DIR__)]
    |> Kernel.++(Path.wildcard(Path.expand("../../lib/accrue_admin/copy/*.ex", __DIR__)))
    |> Enum.flat_map(fn file ->
      file
      |> File.read!()
      |> String.split("\n")
      |> Enum.with_index(1)
      |> Enum.flat_map(fn {line, line_number} ->
        if line =~ pattern do
          ["#{Path.relative_to_cwd(file)}:#{line_number}:#{String.trim(line)}"]
        else
          []
        end
      end)
    end)
  end
end
