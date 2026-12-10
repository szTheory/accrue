Code.require_file(Path.expand("../../../../dev_support/phase252_tap_formatter.ex", __DIR__))

if System.get_env("PHASE252_TAP_REPORT") == "1" do
  ExUnit.start(formatters: [Accrue.Test.Phase252TapFormatter])
else
  ExUnit.start()
end

unless Code.ensure_loaded?(CadenceSubscriptionFacts) do
  Code.require_file(
    Path.expand("../../../../dev_support/ui_scenarios/cadence_subscriptions.exs", __DIR__)
  )
end

defmodule AccrueAdmin.SubscriptionPageSliceTest do
  use ExUnit.Case, async: false

  import Phoenix.LiveViewTest

  alias AccrueAdmin.Live.SubscriptionLive
  alias AccrueAdmin.Storybook.Pages.Subscription
  alias AccrueAdmin.Storybook.SubscriptionPageScenarios
  alias PhoenixStorybook.Stories.Variation

  def handle_story_repo_query(event, _measurements, _metadata, owner) do
    if self() == owner, do: send(owner, {:subscription_page_slice_repo_query, event})
  end

  setup do
    {:ok, _started} = Application.ensure_all_started(:localize)

    # This lane runs under `mix run --no-start`, so the telemetry handler table is not up unless asked for.
    {:ok, _started} = Application.ensure_all_started(:telemetry)
    Application.put_env(:localize, :default_locale, :en)

    test_process = self()
    telemetry_id = {__MODULE__, test_process, make_ref()}
    query_event = AccrueAdmin.TestRepo.config()[:telemetry_prefix] ++ [:query]

    :ok =
      :telemetry.attach(
        telemetry_id,
        query_event,
        &__MODULE__.handle_story_repo_query/4,
        test_process
      )

    on_exit(fn -> :telemetry.detach(telemetry_id) end)
    :ok
  end

  test "the production owner exposes the shared whole subscription page renderer" do
    assert {:module, SubscriptionLive} = Code.ensure_loaded(SubscriptionLive)
    assert function_exported?(SubscriptionLive, :subscription_page, 1)
  end

  test "the active page variation preserves production markup and provides the Storybook overlay target" do
    variation = Enum.find(Subscription.variations(), &(&1.id == :active))
    assert %Variation{} = variation

    assigns = SubscriptionPageScenarios.assigns!(variation.attributes)
    story_html = render_story(variation.attributes)
    page_html = render_component(&SubscriptionLive.subscription_page/1, assigns)
    routed_html = render_component(&SubscriptionLive.render/1, assigns)

    assert_story_adapter_matches_production(story_html, page_html)
    assert routed_html == page_html

    document = Floki.parse_document!(page_html)
    assert length(Floki.find(document, "#accrue-admin-shell")) == 1
    assert length(Floki.find(document, ".ax-subscription-detail-page")) == 1
    assert length(Floki.find(document, ".ax-subscription-detail-page h1")) == 1

    assert Floki.text(Floki.find(document, ".ax-subscription-detail-page h1")) =~
             "Alder Basin Research"

    assert Floki.find(document, ".ax-subscription-summary dt")
           |> Enum.map(&Floki.text/1) == ["Current period ends", "Price ID", "Quantity"]

    assert Floki.find(
             document,
             "[data-ax-drill-section='provider-record-details']:not([open]) dt"
           )
           |> Enum.map(&Floki.text/1) == [
             "Active authorization scope",
             "Billed owner",
             "Billed owner record",
             "Billed customer",
             "Provider",
             "Provider status",
             "Current period",
             "Provider-created time",
             "Recorded in Accrue",
             "Subscription record ID"
           ]

    assert Floki.attribute(Floki.find(document, "dl a"), "href") == [
             "/billing/customers/3a632d30-37d1-4c08-a5bf-2b14f2862520?org=cadence-demo"
           ]

    assert Floki.attribute(Floki.find(document, "button[data-ax-primary-action]"), "phx-click") ==
             ["open_action_drawer", "open_action_drawer"]

    assert Floki.attribute(
             Floki.find(document, "button[data-ax-primary-action]"),
             "phx-value-action_type"
           ) == ["swap_plan", "cancel_at_period_end"]

    drawer_assigns = Map.merge(assigns, %{drawer_action_type: "swap_plan", step_up_pending: true})
    drawer_html = render_component(&SubscriptionLive.subscription_page/1, drawer_assigns)

    markers = [
      "class=\"ax-breadcrumbs\"",
      "data-ax-summary-list",
      "data-ax-action-band",
      "data-ax-lazy-activity",
      "data-ax-related-resources",
      "data-ax-drill-section=\"provider-record-details\"",
      "data-ax-drill-section=\"billing-items\"",
      "data-ax-drill-section=\"tax-compliance\"",
      "data-ax-lazy-json",
      "id=\"subscription-action-drawer\"",
      "id=\"accrue-admin-step-up-dialog\""
    ]

    positions =
      Enum.map(markers, fn marker ->
        {position, _length} = :binary.match(drawer_html, marker)
        position
      end)

    assert positions == Enum.sort(positions)
    assert length(Floki.find(document, "[data-ax-lazy-activity] .ax-timeline")) == 1
    assert length(Floki.find(document, "[data-ax-lazy-json][phx-click='load_raw_json']")) == 1
    drawer_document = Floki.parse_document!(drawer_html)
    assert length(Floki.find(drawer_document, "#subscription-action-drawer")) == 1
    assert length(Floki.find(drawer_document, "#accrue-admin-step-up-dialog")) == 1
    assert function_exported?(SubscriptionLive, :handle_event, 3)
    assert_no_story_repo_queries()
  end

  test "subscription owner uses matching scoped organization name and retains exact record evidence" do
    variation = Enum.find(Subscription.variations(), &(&1.id == :active))
    assigns = SubscriptionPageScenarios.assigns!(variation.attributes)

    summary_text =
      variation.attributes
      |> render_story()
      |> Floki.parse_document!()
      |> Floki.find("[data-ax-summary-list]")
      |> Floki.text()

    assert summary_text =~ "Billed owner"
    assert summary_text =~ "#{assigns.customer.owner_type} #{assigns.customer.owner_id}"
    assert summary_text =~ assigns.current_owner_scope.organization_display_name
    refute summary_text =~ "Human identity unavailable"
  end

  test "PhoenixStorybook navigation tabs select the exact compiled whole-page presentation" do
    active = Enum.find(Subscription.variations(), &(&1.id == :active))

    assert render_story(%{}) == render_story(active.attributes)

    for variation <- Subscription.variations() do
      direct_html = render_story(Map.put(variation.attributes, :tab, variation.id))
      tab_html = render_story(%{tab: variation.id})

      assert tab_html == direct_html,
             "the #{variation.id} page-story tab must render its compiled scenario and snapshot"
    end

    assert_no_story_repo_queries()
  end

  test "canonical whole-page variations retain the active cancellation and incomplete facts" do
    canonical_variations = Enum.take(Subscription.variations(), 3)
    ids = Enum.map(canonical_variations, & &1.id)
    assert ids == [:active, :scheduled_cancellation, :incomplete_evidence]

    rendered =
      Enum.map(ids, fn id ->
        variation = Enum.find(canonical_variations, &(&1.id == id))
        assigns = SubscriptionPageScenarios.assigns!(variation.attributes)

        {id, render_story(variation.attributes), assigns.subscription}
      end)

    {_id, active_html, active} = Enum.find(rendered, &(elem(&1, 0) == :active))

    {_id, scheduled_html, scheduled} =
      Enum.find(rendered, &(elem(&1, 0) == :scheduled_cancellation))

    {_id, incomplete_html, incomplete} =
      Enum.find(rendered, &(elem(&1, 0) == :incomplete_evidence))

    assert active.processor_id == "sub_1R6xK9pQ3vM2aT7cW8hN"
    assert scheduled.cancel_at_period_end
    assert scheduled_html =~ "Cancellation scheduled"
    assert scheduled_html =~ "Ends on"
    assert incomplete.current_period_start == nil
    assert incomplete.current_period_end == nil

    assert incomplete_html =~
             "Check the billing provider before confirming the price or renewal date."

    assert incomplete_html =~ "No subscription activity recorded."
    refute incomplete_html =~ "Subscription status reviewed"
    assert active_html =~ "Subscription actions"
    assert_no_story_repo_queries()
  end

  test "the compiled page story declares supported review and result snapshots" do
    assert Enum.map(Subscription.variations(), & &1.id) == [
             :active,
             :scheduled_cancellation,
             :incomplete_evidence,
             :review_cancel_now,
             :awaiting_step_up,
             :dispatching,
             :result_confirmed,
             :result_pending,
             :result_failed,
             :result_unconfirmed
           ]
  end

  test "review, step-up, dispatch and results retain production copy and safe status semantics" do
    variations = Subscription.variations()

    html_by_id =
      Map.new(variations, fn variation ->
        {variation.id, render_story(variation.attributes)}
      end)

    review = Floki.parse_document!(html_by_id.review_cancel_now)
    awaiting = Floki.parse_document!(html_by_id.awaiting_step_up)
    dispatching = Floki.parse_document!(html_by_id.dispatching)
    confirmed = Floki.parse_document!(html_by_id.result_confirmed)
    pending = Floki.parse_document!(html_by_id.result_pending)
    failed = Floki.parse_document!(html_by_id.result_failed)
    unconfirmed = Floki.parse_document!(html_by_id.result_unconfirmed)

    refute Floki.find(unconfirmed, "[data-ax-action-band]") != []
    refute Floki.find(unconfirmed, "[data-ax-primary-action]") != []

    unconfirmed_plan_row =
      unconfirmed
      |> Floki.find("[data-ax-summary-list] .ax-summary-list-row")
      |> Enum.find(&(Floki.text(Floki.find(&1, "dt")) == "Price ID"))

    assert unconfirmed_plan_row
    assert Floki.find(unconfirmed_plan_row, ".ax-summary-list-actions") == []

    assert(
      Floki.find(
        unconfirmed,
        "[data-ax-summary-list] button.ax-summary-list-action[aria-label^=\"Change\"]"
      ) == []
    )

    active_plan_row =
      review
      |> Floki.find("[data-ax-summary-list] .ax-summary-list-row")
      |> Enum.find(&(Floki.text(Floki.find(&1, "dt")) == "Price ID"))

    assert Floki.find(active_plan_row, ".ax-summary-list-actions") == []
    assert Floki.find(review, "[data-ax-action-band] [phx-value-action_type='swap_plan']") != []

    review_assigns =
      SubscriptionPageScenarios.assigns!(
        SubscriptionPageScenarios.attributes(:active, :review_cancel_now)
      )

    review_text = Floki.text(Floki.find(review, "[data-role='confirm-panel']"))

    assert review_text =~ "Cancel subscription #{review_assigns.subscription.id} now"
    assert review_text =~ "Subscription ID: #{review_assigns.subscription.id}"
    assert review_text =~ "Customer ID: #{review_assigns.customer.id}"
    assert review_text =~ "Current status"
    assert review_text =~ "Current Admin"
    assert review_text =~ "Admin user #{review_assigns.current_owner_scope.current_admin.id}"
    assert review_text =~ "Current period"
    assert Floki.find(review, "[data-role='subscription-action-review-facts'] time") != []

    assert Floki.text(Floki.find(review, "[data-role='confirm-action']")) =~
             "Cancel subscription now"

    assert String.downcase(review_text) =~ "canceling renewal at period end"

    expected_review_copy =
      AccrueAdmin.Copy.Subscription.subscription_action_audit_message(nil)

    assert review_text =~ expected_review_copy

    assert review_text =~
             AccrueAdmin.Copy.Subscription.subscription_action_cancel_now_consequence()

    assert Floki.attribute(Floki.find(review, "[data-role='confirm-action']"), "disabled") == []

    assert Floki.attribute(
             Floki.find(review, "#subscription-action-drawer"),
             "data-focus-trap-close-event"
           ) ==
             ["cancel_pending_action"]

    assert Floki.text(Floki.find(review, "#subscription-action-drawer")) =~ "Back to subscription"

    assert Floki.text(Floki.find(awaiting, "#accrue-admin-step-up-dialog")) =~
             "Verify canceling subscription #{review_assigns.subscription.id} now"

    awaiting_buttons = Floki.find(awaiting, "[data-role='confirm-action']")
    assert awaiting_buttons != []
    assert Enum.all?(awaiting_buttons, &(Floki.attribute(&1, "disabled") != []))

    assert Floki.attribute(
             Floki.find(awaiting, "#accrue-admin-step-up-dialog"),
             "data-focus-trap-close-event"
           ) ==
             ["step_up_dismiss"]

    dispatching_buttons = Floki.find(dispatching, "[data-role='confirm-action']")
    assert dispatching_buttons != []
    assert Enum.all?(dispatching_buttons, &(Floki.attribute(&1, "disabled") != []))

    [dispatch_status | _] =
      Floki.find(dispatching, "[data-role='subscription-action-dispatch-status']")

    assert Floki.attribute(dispatch_status, "role") == ["status"]
    assert Floki.text(dispatch_status) =~ review_assigns.subscription.id
    assert Floki.text(dispatch_status) =~ "Duplicate confirmation is blocked"

    for {document, kind} <- [
          {confirmed, :confirmed},
          {pending, :pending},
          {failed, :failed},
          {unconfirmed, :unconfirmed}
        ] do
      [result] = Floki.find(document, "[data-role='subscription-action-result']")
      assert Floki.attribute(result, "role") == [if(kind == :failed, do: "alert", else: "status")]

      assert Floki.text(Floki.find(result, ".ax-notice-title"))
             |> String.trim() ==
               AccrueAdmin.Copy.Subscription.subscription_action_result_heading(kind)

      assert Floki.text(result) =~ SubscriptionLive.action_result_message(kind)
      assert Floki.find(result, "a") != []
    end

    assert Floki.text(Floki.find(confirmed, ".ax-subscription-summary")) =~ "Canceled"
    assert Floki.text(Floki.find(confirmed, ".ax-timeline")) =~ "Subscription canceled"
    assert Floki.text(pending) =~ "The subscription change remains pending"
    assert Floki.text(pending) =~ "Subscription change pending"

    assert Floki.attribute(
             Floki.find(pending, "[data-role='subscription-action-result'] a"),
             "href"
           ) ==
             [
               "/billing/events?org=cadence-demo&subject_id=ea26f232-b276-42bb-b862-d5c1b7d9d457&subject_type=Subscription"
             ]

    refute Floki.text(failed) =~ "completed"

    unconfirmed_attributes = SubscriptionPageScenarios.attributes(:active, :result_unconfirmed)
    unconfirmed_assigns = SubscriptionPageScenarios.assigns!(unconfirmed_attributes)
    canonical_assigns = SubscriptionPageScenarios.assigns!(:active)
    [unconfirmed_result] = Floki.find(unconfirmed, "[data-role='subscription-action-result']")

    assert unconfirmed_assigns.action_result.kind == :unconfirmed
    assert unconfirmed_assigns.subscription.id == canonical_assigns.subscription.id
    assert unconfirmed_assigns.current_owner_scope == canonical_assigns.current_owner_scope
    assert unconfirmed_assigns.customer.owner_type == canonical_assigns.customer.owner_type
    assert unconfirmed_assigns.customer.owner_id == canonical_assigns.customer.owner_id
    assert unconfirmed_assigns.return_path == canonical_assigns.return_path

    assert unconfirmed_assigns.action_result.href ==
             SubscriptionLive.action_activity_path(
               unconfirmed_assigns.admin_mount_path,
               unconfirmed_assigns.current_owner_scope,
               unconfirmed_assigns.subscription.id
             )

    assert Floki.text(unconfirmed_result) =~ "Outcome not confirmed"
    assert Floki.text(unconfirmed_result) =~ "may have reached the provider"
    assert Floki.text(unconfirmed_result) =~ "will not retry automatically"
    assert Floki.find(unconfirmed_result, "button") == []

    assert Floki.attribute(Floki.find(unconfirmed_result, "a"), "href") == [
             unconfirmed_assigns.action_result.href
           ]

    assert SubscriptionPageScenarios.attributes(:active, :result_unconfirmed) == %{
             actor: "vendor billing support operator",
             job: "understand subscription state and choose a supported next action",
             input_source: "deterministic Cadence scenario facts",
             production_renderer: "AccrueAdmin.Live.SubscriptionLive.subscription_page/1",
             proof_lane:
               "static whole-page render; organization names from matching scope; no host person lookup",
             scenario: :active,
             snapshot: :result_unconfirmed
           }

    assert_no_story_repo_queries()
  end

  test "lazy disclosures and zero, one, and many related/item groups follow production omission rules" do
    assigns = SubscriptionPageScenarios.assigns!(:active)
    unloaded = Map.merge(assigns, %{timeline_events_loaded?: false, raw_json_loaded?: false})

    loaded =
      Map.merge(assigns, %{
        timeline_events: [],
        timeline_events_loaded?: true,
        raw_json_loaded?: true
      })

    unloaded_document =
      render_component(&SubscriptionLive.subscription_page/1, unloaded) |> Floki.parse_document!()

    loaded_document =
      render_component(&SubscriptionLive.subscription_page/1, loaded) |> Floki.parse_document!()

    assert Floki.find(unloaded_document, "[data-ax-lazy-activity] [phx-click='load_activity']") !=
             []

    assert Floki.text(loaded_document) =~ "No subscription activity recorded."

    assert Floki.find(unloaded_document, "#subscription-data") == []
    assert length(Floki.find(loaded_document, "#subscription-data")) == 1
    refute Floki.text(loaded_document) =~ "payment_method_token"
    refute Floki.text(loaded_document) =~ "secret_token_value"

    resources = assigns.related_items

    for {items, expected_count} <- [
          {[], 0},
          {Enum.take(resources, 1), 1},
          {resources, length(resources)}
        ] do
      related_assigns = Map.put(assigns, :related_items, items)
      related_html = render_component(&SubscriptionLive.subscription_page/1, related_assigns)
      document = Floki.parse_document!(related_html)

      assert length(Floki.find(document, ".ax-related-resources .ax-related-item")) ==
               expected_count

      assert length(Floki.find(document, ".ax-related-resources")) ==
               if(expected_count == 0, do: 0, else: 1)
    end

    subscription = assigns.subscription
    [item] = subscription.subscription_items

    second_item =
      item
      |> Map.put(:id, "a3d78ad0-0315-4b28-90db-3b68519f00aa")
      |> Map.put(:processor_id, "si_1R6xM2pL8kV4rT7nQ9cD_secondary")
      |> Map.put(:quantity, 2)

    item_cases = [
      {[], [], false},
      {[item], ["12"], true},
      {[item, second_item], ["12", "2"], false}
    ]

    for {items, quantities, has_single_quantity_summary?} <- item_cases do
      page_subscription = Map.put(subscription, :subscription_items, items)
      item_assigns = Map.put(assigns, :subscription, page_subscription)
      item_html = render_component(&SubscriptionLive.subscription_page/1, item_assigns)
      document = Floki.parse_document!(item_html)

      fields = Floki.find(document, "[data-ax-drill-section='billing-items'] .ax-field")
      quantity_fields = Enum.filter(fields, &(Floki.text(Floki.find(&1, "dt")) =~ "quantity"))
      assert Enum.map(quantity_fields, &Floki.text(Floki.find(&1, "dd"))) == quantities

      summary_labels =
        Floki.find(document, ".ax-subscription-summary dt") |> Enum.map(&Floki.text/1)

      assert "Quantity" in summary_labels == has_single_quantity_summary?
    end

    assert_no_story_repo_queries()
  end

  defp render_story(assigns) do
    assigns
    |> Subscription.render()
    |> Phoenix.HTML.safe_to_string()
  end

  defp assert_no_story_repo_queries do
    refute_received {:subscription_page_slice_repo_query, _event}
  end

  defp assert_story_adapter_matches_production(story_html, page_html) do
    assert length(Floki.find(Floki.parse_document!(story_html), "#ax-overlay-root")) == 1
    assert String.contains?(story_html, page_html)
  end
end
