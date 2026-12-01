defmodule AccrueAdmin.Live.ChargeLive do
  @moduledoc false

  use Phoenix.LiveView

  alias Accrue.{Actor, Auth, Billing, Events, Money}
  alias Accrue.Billing.{Invoice, Refund}
  alias Accrue.Repo

  alias AccrueAdmin.Components.{
    AppShell,
    Breadcrumbs,
    Detail,
    DetailDrawer,
    Disclosure,
    FlashGroup,
    IdBadge,
    JsonViewer,
    MoneyFormatter,
    StatusBadge,
    StepUpAuthModal,
    Timeline,
    Timestamp
  }

  alias AccrueAdmin.Copy
  alias AccrueAdmin.OwnerScope
  alias AccrueAdmin.Queries.Charges
  alias AccrueAdmin.ScopedPath
  alias AccrueAdmin.StepUp

  @impl true
  def mount(%{"id" => charge_id}, session, socket) do
    admin = Map.get(session, "accrue_admin", %{})

    case Charges.detail(charge_id, socket.assigns.current_owner_scope) do
      :not_found ->
        {:ok,
         socket
         |> put_flash(:error, Copy.Locked.owner_access_denied())
         |> redirect(
           to:
             ScopedPath.build(
               admin["mount_path"] || "/billing",
               "/payments",
               socket.assigns.current_owner_scope
             )
         )}

      {:ok, charge} ->
        {:ok,
         socket
         |> assign_shell(admin)
         |> assign_charge(charge)
         |> load_payment_activity()
         |> assign(
           :return_path,
           ScopedPath.build(
             admin["mount_path"] || "/billing",
             "/payments",
             socket.assigns.current_owner_scope
           )
         )
         |> assign(:flashes, [])
         |> assign(:pending_refund, nil)
         |> assign(:refund_outcome, nil)
         |> assign(:refund_drawer_open?, false)}
    end
  end

  @impl true
  def handle_params(params, _uri, socket) do
    mount_path = socket.assigns.admin_mount_path
    scope = socket.assigns.current_owner_scope

    return_destination =
      ScopedPath.return_destination(
        mount_path,
        Map.get(params, "return_to"),
        scope,
        socket.assigns.charge.customer_id,
        "/payments"
      )

    {:noreply,
     socket
     |> assign(:return_path, return_destination.path)
     |> assign(:return_label, return_destination.label)
     |> assign(
       :related_items,
       related_items(
         socket.assigns.charge,
         socket.assigns.customer,
         mount_path,
         scope,
         return_destination.path
       )
     )}
  end

  @impl true
  def handle_event("open_refund_drawer", _params, socket) do
    cond do
      refund_outcome_requires_reconciliation?(socket) ->
        {:noreply, require_refund_outcome_review(socket)}

      not refund_eligible?(socket.assigns.charge, socket.assigns.refunds) ->
        {:noreply,
         push_flash(socket, :warning, "This charge is not currently eligible for a refund.")}

      true ->
        {:noreply,
         socket
         |> ensure_timeline_events()
         |> assign(:refund_drawer_open?, true)
         |> assign(:pending_refund, nil)
         |> assign(:refund_outcome, nil)}
    end
  end

  def handle_event("prepare_refund", params, socket) do
    if refund_outcome_requires_reconciliation?(socket) do
      {:noreply, require_refund_outcome_review(socket)}
    else
      socket = ensure_timeline_events(socket)

      case build_refund_action(
             params,
             socket.assigns.charge,
             socket.assigns.refunds,
             socket.assigns.timeline_events
           ) do
        {:ok, action} ->
          {:noreply,
           socket
           |> assign(:refund_drawer_open?, true)
           |> assign(:pending_refund, action)}

        {:error, reason} ->
          {:noreply, push_flash(socket, :error, reason)}
      end
    end
  end

  def handle_event("cancel_pending_refund", _params, socket) do
    {:noreply,
     socket
     |> dismiss_step_up_if_pending()
     |> assign(:pending_refund, nil)
     |> assign(:refund_drawer_open?, false)}
  end

  def handle_event("load_activity", _params, socket),
    do: {:noreply, load_payment_activity(socket)}

  def handle_event("load_raw_json", _params, socket),
    do: {:noreply, load_payment_data(socket)}

  def handle_event("confirm_refund", _params, socket) do
    action = socket.assigns.pending_refund

    if refund_outcome_requires_reconciliation?(socket) do
      {:noreply, require_refund_outcome_review(socket)}
    else
      if is_nil(action) do
        {:noreply, push_flash(socket, :warning, Copy.charge_prepare_refund_warning())}
      else
        case StepUp.require_fresh(socket, step_up_action(action), &execute_refund(&1, action)) do
          {:ok, socket} ->
            {:noreply, socket}

          {:challenge, socket} ->
            challenge = socket.assigns.step_up_challenge || %{}

            {:noreply,
             assign(
               socket,
               :step_up_challenge,
               Map.put(
                 challenge,
                 :message,
                 Copy.charge_refund_verification_message(challenge)
               )
             )}

          {:error, _reason, socket} ->
            {:noreply, push_flash(socket, :error, charge_refund_error_copy(socket))}
        end
      end
    end
  end

  def handle_event("step_up_submit", params, socket) do
    if refund_outcome_requires_reconciliation?(socket) do
      {:noreply, require_refund_outcome_review(socket)}
    else
      case StepUp.verify(socket, params) do
        {:ok, socket} -> {:noreply, socket}
        {:error, _reason, socket} -> {:noreply, socket}
      end
    end
  end

  def handle_event("step_up_escape", _params, socket) do
    {:noreply, dismiss_step_up_if_pending(socket)}
  end

  def handle_event("step_up_dismiss", _params, socket) do
    {:noreply, dismiss_step_up_if_pending(socket)}
  end

  @impl true
  def handle_async(:load_activity, {:ok, {charge_id, request_ref, events}}, socket) do
    if socket.assigns.charge.id == charge_id and
         socket.assigns.timeline_events_loading_id == {charge_id, request_ref} do
      {:noreply,
       socket
       |> assign(:timeline_events, events)
       |> assign(:timeline_events_loaded?, true)
       |> assign(:timeline_events_loading?, false)
       |> assign(:timeline_events_error?, false)
       |> assign(:timeline_events_loading_id, nil)}
    else
      {:noreply, socket}
    end
  end

  def handle_async(:load_activity, {:exit, _reason}, socket) do
    if current_loading_request?(
         socket.assigns.timeline_events_loading_id,
         socket.assigns.charge.id
       ) do
      {:noreply,
       socket
       |> assign(:timeline_events_loading?, false)
       |> assign(:timeline_events_error?, true)
       |> assign(:timeline_events_loading_id, nil)}
    else
      {:noreply, socket}
    end
  end

  def handle_async(:load_raw_json, {:ok, {charge_id, request_ref, payload}}, socket) do
    if socket.assigns.charge.id == charge_id and
         socket.assigns.raw_json_loading_id == {charge_id, request_ref} do
      {:noreply,
       socket
       |> assign(:raw_json_payload, payload)
       |> assign(:raw_json_loaded?, true)
       |> assign(:raw_json_loading?, false)
       |> assign(:raw_json_error?, false)
       |> assign(:raw_json_loading_id, nil)}
    else
      {:noreply, socket}
    end
  end

  def handle_async(:load_raw_json, {:exit, _reason}, socket) do
    if current_loading_request?(socket.assigns.raw_json_loading_id, socket.assigns.charge.id) do
      {:noreply,
       socket
       |> assign(:raw_json_loading?, false)
       |> assign(:raw_json_error?, true)
       |> assign(:raw_json_loading_id, nil)}
    else
      {:noreply, socket}
    end
  end

  defp current_loading_request?({record_id, _request_ref}, record_id), do: true
  defp current_loading_request?(_loading_request, _record_id), do: false

  @impl true
  def render(assigns), do: payment_page(assigns)

  attr(:brand, :map, required: true)
  attr(:current_path, :string, required: true)
  attr(:admin_mount_path, :string, required: true)
  attr(:page_title, :string, required: true)
  attr(:theme, :string, default: "system")
  attr(:active_organization_name, :string, default: nil)
  attr(:current_owner_scope, :any, default: nil)
  attr(:charge, :any, required: true)
  attr(:customer, :any, required: true)
  attr(:return_path, :string, required: true)
  attr(:return_label, :string, required: true)
  attr(:related_items, :list, default: [])
  attr(:flashes, :list, default: [])
  attr(:refund_outcome, :map, default: nil)
  attr(:refund_dispatching?, :boolean, default: false)
  attr(:refunds, :list, required: true)
  attr(:timeline_events, :list, default: [])
  attr(:timeline_events_loaded?, :boolean, default: false)
  attr(:timeline_events_loading?, :boolean, default: false)
  attr(:timeline_events_error?, :boolean, default: false)
  attr(:raw_json_loaded?, :boolean, default: false)
  attr(:raw_json_loading?, :boolean, default: false)
  attr(:raw_json_error?, :boolean, default: false)
  attr(:raw_json_payload, :map, default: nil)
  attr(:pending_refund, :any, default: nil)
  attr(:refund_drawer_open?, :boolean, default: false)
  attr(:step_up_pending, :boolean, default: false)
  attr(:step_up_challenge, :map, default: nil)
  attr(:step_up_error, :any, default: nil)
  attr(:storybook_static_preview?, :boolean, default: false)
  attr(:storybook_refund_action_href, :string, default: nil)
  attr(:storybook_refund_result_example_href, :string, default: nil)
  attr(:payment_dom_suffix, :string, default: "")

  def payment_page(assigns) do
    payments_path =
      ScopedPath.build(assigns.admin_mount_path, "/payments", assigns[:current_owner_scope])

    from_payments? = URI.parse(assigns.return_path).path == URI.parse(payments_path).path

    assigns =
      assigns
      |> assign_new(:storybook_static_preview?, fn -> false end)
      |> assign_new(:step_up_pending, fn -> false end)
      |> assign_new(:step_up_challenge, fn -> nil end)
      |> assign_new(:step_up_error, fn -> nil end)
      |> assign_new(:refund_outcome, fn -> nil end)
      |> assign_new(:refund_dispatching?, fn -> false end)
      |> assign(:show_contextual_return?, not from_payments?)
      |> assign(
        :payments_breadcrumb_href,
        if(from_payments?, do: assigns.return_path, else: payments_path)
      )
      |> assign(:events_link, Enum.find(assigns.related_items, &(&1.label == "Charge events")))

    ~H"""
    <AppShell.app_shell
      brand={@brand}
      current_path={@current_path}
      dom_id_suffix={@payment_dom_suffix}
      global_search_id={assigns[:storybook_global_search_id] || "global-search"}
      mount_path={@admin_mount_path}
      page_title={@page_title}
      theme={@theme}
      current_owner_scope={assigns[:current_owner_scope]}
      active_organization_name={@active_organization_name}
    >
      <section
        class="ax-page ax-payment-page"
        phx-window-keydown={if @storybook_static_preview?, do: nil, else: "step_up_escape"}
        phx-key={if @storybook_static_preview?, do: nil, else: "escape"}
      >
        <Breadcrumbs.breadcrumbs
          group="Billing"
          items={[
            %{
              label: "Payments",
              href: @payments_breadcrumb_href
            },
            %{label: "Payment"}
          ]}
        />
        <p :if={@show_contextual_return?} class="ax-detail-back-link">
          <a class="ax-link" href={@return_path}><%= @return_label %></a>
        </p>

        <.payment_overview charge={@charge} customer={@customer} related_items={@related_items} id_suffix={@payment_dom_suffix}>
          <:action :if={
            @storybook_static_preview? and is_binary(@storybook_refund_action_href) and
              not @refund_dispatching? and
              refund_action_available?(@charge, @refunds, @refund_outcome)
          }>
            <div class="ax-detail-actions-row">
              <a
                href={@storybook_refund_action_href}
                class="ax-button ax-button-primary"
                data-role="storybook-static-refund-action"
                data-ax-primary-action
                aria-describedby={"refund-preview-note#{@payment_dom_suffix}"}
                aria-label={Copy.action_hidden_context("Refund", resource: "charge", object: @charge.processor_id || @charge.id)}
              >
                Refund charge
              </a>
              <span
                id={"refund-preview-note#{@payment_dom_suffix}"}
                class="ax-muted"
                data-role="storybook-refund-preview-note"
              ><%= Copy.charge_refund_preview_note() %></span>
            </div>
          </:action>
          <:action :if={!@storybook_static_preview? && refund_action_available?(@charge, @refunds, @refund_outcome)}>
            <button
              type="button"
              class="ax-button ax-button-primary"
              phx-click="open_refund_drawer"
              data-ax-primary-action
              aria-label={Copy.action_hidden_context("Refund", resource: "charge", object: @charge.processor_id || @charge.id)}
            >
              Refund charge
            </button>
          </:action>
        </.payment_overview>

        <FlashGroup.flash_group flashes={@flashes} />

        <section class="ax-stack-xl ax-payment-details" aria-label="Payment details">
          <.payment_fees charge={@charge} />
          <.payment_refund_outcome
            :if={@refund_outcome}
            refund_outcome={@refund_outcome}
            customer={@customer}
            id_prefix={"refund-result#{@payment_dom_suffix}"}
            show_original_payment?={false}
            activity_href={if @storybook_static_preview?, do: "#charge-activity-content#{@payment_dom_suffix}", else: "#charge-activity"}
          />
          <div
            :if={@storybook_static_preview? and not is_nil(@pending_refund) and refund_eligible?(@charge, @refunds)}
            id={"refund-review#{@payment_dom_suffix}"}
            class="ax-refund-confirm-review"
            data-role="storybook-static-refund-review"
          >
            <.refund_confirm_panel
              pending_refund={@pending_refund}
              charge={@charge}
              customer={@customer}
              current_owner_scope={@current_owner_scope}
              id_prefix={"refund-review#{@payment_dom_suffix}"}
              activity_href={"#charge-activity-content#{@payment_dom_suffix}"}
              dispatching?={@refund_dispatching?}
              show_original_payment?={false}
              verification_message={if @step_up_pending, do: Copy.charge_refund_verification_message(@step_up_challenge)}
            />
            <footer
              :if={
                is_binary(@storybook_refund_result_example_href) and not @step_up_pending and
                  not @refund_dispatching?
              }
              class="ax-detail-drawer-footer ax-refund-review-preview-footer"
            >
              <.refund_review_action
                preview_href={@storybook_refund_result_example_href}
                dispatching?={@refund_dispatching?}
                disabled?={@step_up_pending}
              />
            </footer>
          </div>
          <.payment_refunds charge={@charge} customer={@customer} refunds={@refunds} id_suffix={@payment_dom_suffix} />
        </section>

        <.payment_activity
          id_suffix={@payment_dom_suffix}
          events={@timeline_events}
          refunds={@refunds}
          customer={@customer}
          events_link={@events_link}
          loaded?={@timeline_events_loaded?}
          loading?={@timeline_events_loading?}
          error?={@timeline_events_error?}
          preview?={@storybook_static_preview?}
        />

        <.payment_diagnostics
          charge={@charge}
          customer={@customer}
          current_owner_scope={@current_owner_scope}
          id_suffix={@payment_dom_suffix}
          load_data?={!@storybook_static_preview?}
        >
          <.payment_data
            charge={@charge}
            refunds={@refunds}
            id_suffix={@payment_dom_suffix}
            loaded?={@raw_json_loaded?}
            loading?={@raw_json_loading?}
            error?={@raw_json_error?}
            payload={@raw_json_payload}
            preview?={@storybook_static_preview?}
          />
        </.payment_diagnostics>

        <DetailDrawer.detail_drawer
          :if={not @storybook_static_preview?}
          id="charge-refund-drawer"
          open={refund_drawer_open?(@refund_drawer_open?, @pending_refund)}
          title={if @pending_refund, do: "Refund request", else: "Confirm refund"}
          close_event="cancel_pending_refund"
        >
          <%= if @pending_refund do %>
            <.refund_confirm_panel
              pending_refund={@pending_refund}
              charge={@charge}
              customer={@customer}
              current_owner_scope={@current_owner_scope}
              dispatching?={@refund_dispatching?}
              show_title?={false}
            />
          <% else %>
            <.refund_form
              charge={@charge}
              events={@timeline_events}
              refundable_minor={refundable_minor(@charge, @refunds)}
            />
          <% end %>

          <:footer :if={@pending_refund}>
            <.refund_review_action
              dispatching?={@refund_dispatching?}
              disabled?={@step_up_pending}
            />
          </:footer>
        </DetailDrawer.detail_drawer>

        <div
          :if={not @storybook_static_preview? and refund_drawer_open?(@refund_drawer_open?, @pending_refund)}
          hidden
          aria-hidden="true"
          data-role="charge-refund-drawer-test-mirror"
        >
          <section data-ax-overlay-panel data-presentation="drawer">
            <%= if @pending_refund do %>
              <.refund_confirm_panel
                pending_refund={@pending_refund}
                charge={@charge}
                customer={@customer}
                current_owner_scope={@current_owner_scope}
                id_prefix="refund-review-mirror"
                dispatching?={@refund_dispatching?}
                show_title?={false}
              />
              <button
                phx-click="confirm_refund"
                class="ax-button ax-button-primary"
                data-role="confirm-refund"
                data-ax-action-drawer-confirm
                disabled={@step_up_pending or @refund_dispatching?}
              >
                <%= if @refund_dispatching?, do: "Submitting refund…", else: "Confirm refund" %>
              </button>
            <% else %>
              <.refund_form
                charge={@charge}
                events={@timeline_events}
                refundable_minor={refundable_minor(@charge, @refunds)}
                id_suffix="-mirror"
              />
            <% end %>
          </section>
        </div>

        <StepUpAuthModal.step_up_auth_modal
          :if={not @storybook_static_preview?}
          pending={@step_up_pending}
          challenge={@step_up_challenge}
          error={@step_up_error}
          return_focus="#charge-refund-confirm"
          title={Copy.charge_refund_verification_title()}
        >
          <:context :if={@pending_refund}>
            <% label = if @pending_refund.reviewed_processor_id, do: "Payment ID", else: "Payment record ID" %>
            <% reference = refund_id_field(label, @pending_refund.charge_identity, "refund-verification", "payment") %>
            <p class="ax-payment-overview-id">
              <span><%= reference.label %></span>
              <%= reference.value %>
            </p>
          </:context>
        </StepUpAuthModal.step_up_auth_modal>

        <div :if={not @storybook_static_preview? and @step_up_pending} hidden aria-hidden="true" data-role="step-up-test-mirror">
          <p><%= Copy.charge_refund_verification_title() %></p>
          <form phx-submit="step_up_submit">
            <input type="text" name="code" value="" />
            <button type="submit" data-role="step-up-submit"><%= Copy.step_up_submit_label() %></button>
          </form>
        </div>
      </section>
    </AppShell.app_shell>
    """
  end

  attr(:dispatching?, :boolean, default: false)
  attr(:disabled?, :boolean, default: false)
  attr(:preview_href, :string, default: nil)

  def refund_review_action(assigns) do
    assigns =
      assign(assigns,
        confirm_label: if(assigns.dispatching?, do: "Submitting refund…", else: "Confirm refund"),
        blocked?: assigns.disabled? or assigns.dispatching?
      )

    ~H"""
    <%= if @preview_href do %>
      <a
        :if={!@blocked?}
        href={@preview_href}
        class="ax-button ax-button-primary"
        data-role="storybook-refund-result-example"
      >
        <%= Copy.charge_refund_result_example_label() %>
      </a>
    <% else %>
      <button
        type="button"
        id="charge-refund-confirm"
        phx-click="confirm_refund"
        class="ax-button ax-button-primary"
        data-role="confirm-refund"
        data-ax-action-drawer-confirm={true}
        disabled={@blocked?}
        phx-disable-with="Submitting refund..."
      >
        <%= @confirm_label %>
      </button>
    <% end %>
    """
  end

  attr(:events, :list, required: true)

  defp source_event_select(assigns) do
    assigns =
      assign(
        assigns,
        :input_id,
        "charge-source-event-" <> Integer.to_string(System.unique_integer([:positive]))
      )

    ~H"""
    <label class="ax-label" for={@input_id}>
      Source event
    </label>
    <select id={@input_id} name="source_event_id" class="ax-select">
      <option value="">None</option>
      <option :for={event <- @events} value={event.id}>
        <%= "#{event.type} ##{event.id}" %>
      </option>
    </select>
    """
  end

  attr(:refund_outcome, :map, required: true)
  attr(:customer, :map, required: true)
  attr(:activity_href, :string, required: true)
  attr(:id_prefix, :string, default: "refund-result")
  attr(:show_original_payment?, :boolean, default: true)

  def payment_refund_outcome(assigns) do
    {tone, label} = refund_outcome_status(assigns.refund_outcome.kind)

    assigns = assign(assigns, tone: tone, status_label: label)

    ~H"""
    <section
      class="ax-refund-confirm-panel"
      data-role="refund-outcome"
      data-status={@refund_outcome.status}
      data-kind={@refund_outcome.kind}
    >
      <header class="ax-refund-confirm-panel__header" role="status">
        <div class="ax-refund-confirm-panel__heading">
          <h2 class="ax-detail-section-title">Refund result</h2>
          <StatusBadge.status_badge status={@refund_outcome.status} tone={@tone} label={@status_label} />
        </div>
        <p class="ax-body ax-measure" data-role="refund-outcome-message"><%= refund_outcome_message(@refund_outcome.kind) %></p>
      </header>
      <div class="ax-refund-confirm-panel__amount" data-role="refund-outcome-amount">
        <Detail.detail_field_list fields={refund_outcome_amounts(@refund_outcome)} />
      </div>
      <div :if={@show_original_payment?} class="ax-refund-confirm-panel__group">
        <p class="ax-refund-confirm-panel__group-title">Original payment</p>
        <Detail.detail_field_list
          fields={[
            %{label: "Customer", value: customer_label(@customer)},
            refund_id_field(
              if(@refund_outcome.payment_identity == @refund_outcome.payment_record_id, do: "Payment record ID", else: "Payment ID"),
              @refund_outcome.payment_identity,
              @id_prefix,
              "payment"
            )
          ]}
        />
      </div>
      <p class="ax-body">
        <a class="ax-link" href={@activity_href}>View payment activity</a>
      </p>
      <details class="ax-detail-section">
        <Disclosure.summary label="More details" />
        <Detail.detail_field_list
          fields={[
            refund_id_field("Payment record ID", @refund_outcome.payment_record_id, @id_prefix, "payment-record")
            | if(@customer.owner_id, do: [refund_id_field("Billing account ID", @customer.owner_id, @id_prefix, "owner")], else: [])
          ]}
        />
      </details>
    </section>
    """
  end

  attr(:pending_refund, :map, required: true)
  attr(:charge, :map, required: true)
  attr(:customer, :map, required: true)
  attr(:current_owner_scope, :any, default: nil)
  attr(:dispatching?, :boolean, default: false)
  attr(:id_prefix, :string, default: "refund-review")
  attr(:activity_href, :string, default: nil)
  attr(:show_title?, :boolean, default: true)
  attr(:show_original_payment?, :boolean, default: true)
  attr(:verification_message, :string, default: nil)

  def refund_confirm_panel(assigns) do
    assigns =
      assign(
        assigns,
        :review_fields,
        refund_review_fields(
          assigns.pending_refund,
          assigns.charge,
          assigns.customer,
          assigns.current_owner_scope,
          assigns.id_prefix,
          assigns.dispatching?
        )
      )

    ~H"""
    <section class="ax-refund-confirm-panel" data-role="confirm-panel">
      <header class="ax-refund-confirm-panel__header" data-role={if @verification_message, do: "storybook-static-step-up"}>
        <div class="ax-refund-confirm-panel__heading">
          <h2 :if={@show_title?} class="ax-detail-section-title">Refund request</h2>
          <span role="status" data-role="refund-request-status">
            <StatusBadge.status_badge
              status={if @dispatching?, do: :processing, else: :requires_action}
              label={
                cond do
                  @dispatching? -> "Submitting"
                  @verification_message -> Copy.charge_refund_verification_title()
                  true -> "Awaiting confirmation"
                end
              }
            />
          </span>
        </div>
        <p :if={@dispatching?} class="ax-body ax-measure" data-role="refund-dispatch-status">
          <%= Copy.charge_refund_dispatching_info() %>
        </p>
        <p :if={@verification_message} class="ax-body ax-measure"><%= @verification_message %></p>
        <p :if={!@dispatching? and !@verification_message} class="ax-body ax-measure" data-role="refund-settlement-caveat">
          After confirmation, Accrue sends the request to the payment processor.<span :if={@activity_href}>
            Track the result in <a class="ax-link" href={@activity_href}>Payment activity</a>.
          </span>
        </p>
      </header>
      <div class="ax-refund-confirm-panel__amount" role="group" aria-label="Refund amount" data-role="refund-amount">
        <Detail.detail_field_list fields={@review_fields.amount} />
      </div>
      <div :if={@show_original_payment?} class="ax-refund-confirm-panel__group" role="group" aria-label="Original payment" data-role="refund-target">
        <p class="ax-refund-confirm-panel__group-title">Original payment</p>
        <Detail.detail_field_list fields={@review_fields.target} />
      </div>
      <details class="ax-detail-section" data-role="refund-technical-references">
        <Disclosure.summary label="More details" />
        <div class="ax-refund-confirm-panel__reference-groups">
          <section aria-label="Related records">
            <Detail.detail_field_list fields={@review_fields.record_ids} />
          </section>
          <section :if={@review_fields.billing_account != []} aria-label="Billing account">
            <Detail.detail_field_list fields={@review_fields.billing_account} />
          </section>
        </div>
      </details>
    </section>
    """
  end

  attr(:charge, :map, required: true)
  attr(:events, :list, required: true)
  attr(:refundable_minor, :integer, default: nil)
  attr(:id_suffix, :string, default: "")

  defp refund_form(assigns) do
    ~H"""
    <section class="ax-stack-md">
      <p class="ax-label">Confirm refund</p>
      <p class="ax-body ax-measure">
        Leave the amount blank to refund the remaining refundable balance. Existing fee fields surface after
        the refund is created.
      </p>
      <div :if={@charge.processor == "braintree"} class="ax-stack-sm">
        <p class="ax-body ax-measure"><%= Copy.charge_refund_braintree_eligibility_info() %></p>
        <p class="ax-body ax-measure"><%= Copy.charge_refund_not_final_truth_warning() %></p>
      </div>

      <form
        id={"charge-refund-form" <> @id_suffix}
        phx-submit="prepare_refund"
        class="ax-stack-xl"
        data-role="refund-form"
        data-ax-action-drawer-form
      >
        <label class="ax-label" for={"refund-amount-minor" <> @id_suffix}>Amount in minor units</label>
        <input
          id={"refund-amount-minor" <> @id_suffix}
          type="text"
          name="amount_minor"
          value=""
          class="ax-input"
          placeholder={if is_integer(@refundable_minor), do: Integer.to_string(@refundable_minor), else: "Unavailable"}
          disabled={not is_integer(@refundable_minor) or @refundable_minor <= 0}
        />

        <label class="ax-label" for={"refund-reason" <> @id_suffix}>Reason</label>
        <input
          id={"refund-reason" <> @id_suffix}
          type="text"
          name="reason"
          value=""
          class="ax-input"
          placeholder="requested_by_customer"
        />

        <.source_event_select events={@events} />

        <button
          type="submit"
          class="ax-button ax-button-primary"
          data-role="prepare-refund"
          data-ax-action-drawer-prepare
        >
          Review refund
        </button>
      </form>
    </section>
    """
  end

  defp assign_shell(socket, admin) do
    socket
    |> assign(:page_title, "Payment")
    |> assign(:brand, admin["brand"] || default_brand())
    |> assign(:theme, admin["theme"] || "system")
    |> assign(:csp_nonce, admin["csp_nonce"])
    |> assign(:brand_css_path, admin["brand_css_path"])
    |> assign(:assets_css_path, admin["assets_css_path"])
    |> assign(:assets_js_path, admin["assets_js_path"])
    |> assign(:admin_mount_path, admin["mount_path"] || "/billing")
    |> assign(:current_path, admin_path(admin, "/payments"))
  end

  defp assign_charge(socket, charge) do
    socket
    |> assign(:charge, charge)
    |> assign(:customer, charge.customer)
    |> assign(:refunds, charge.refunds || [])
    |> assign(:timeline_events, [])
    |> assign(:timeline_events_loaded?, false)
    |> assign(:timeline_events_loading?, false)
    |> assign(:timeline_events_error?, false)
    |> assign(:timeline_events_loading_id, nil)
    |> assign(:raw_json_loaded?, false)
    |> assign(:raw_json_loading?, false)
    |> assign(:raw_json_error?, false)
    |> assign(:raw_json_loading_id, nil)
    |> assign(:raw_json_payload, nil)
    |> assign(
      :related_items,
      related_items(
        charge,
        charge.customer,
        socket.assigns.admin_mount_path,
        socket.assigns.current_owner_scope,
        ScopedPath.build(
          socket.assigns.admin_mount_path,
          "/payments",
          socket.assigns.current_owner_scope
        )
      )
    )
  end

  defp load_payment_activity(socket) do
    if connected?(socket) and not socket.assigns.timeline_events_loaded? and
         not socket.assigns.timeline_events_loading? do
      charge_id = socket.assigns.charge.id
      request_ref = make_ref()

      socket
      |> assign(:timeline_events_loading?, true)
      |> assign(:timeline_events_error?, false)
      |> assign(:timeline_events_loading_id, {charge_id, request_ref})
      |> start_async(:load_activity, fn ->
        {charge_id, request_ref, timeline_events(charge_id)}
      end)
    else
      socket
    end
  end

  defp load_payment_data(socket) do
    if socket.assigns.raw_json_loaded? or socket.assigns.raw_json_loading? do
      socket
    else
      charge = socket.assigns.charge
      refunds = socket.assigns.refunds
      request_ref = make_ref()

      socket
      |> assign(:raw_json_loading?, true)
      |> assign(:raw_json_error?, false)
      |> assign(:raw_json_loading_id, {charge.id, request_ref})
      |> start_async(:load_raw_json, fn ->
        {charge.id, request_ref, raw_payload(charge, refunds)}
      end)
    end
  end

  defp timeline_events(charge_id), do: Events.timeline_for("Charge", charge_id, limit: 25)

  defp ensure_timeline_events(%{assigns: %{timeline_events_loaded?: true}} = socket), do: socket

  defp ensure_timeline_events(socket) do
    socket
    |> assign(:timeline_events, timeline_events(socket.assigns.charge.id))
    |> assign(:timeline_events_loaded?, true)
    |> assign(:timeline_events_loading?, false)
    |> assign(:timeline_events_error?, false)
    |> assign(:timeline_events_loading_id, nil)
  end

  defp build_refund_action(params, charge, refunds, events) do
    source_event = selected_source_event(params, events)
    refundable_minor = refundable_minor(charge, refunds)

    with true <- refund_eligible?(charge, refunds),
         {:ok, amount_minor} <- parse_amount_minor(params["amount_minor"], refundable_minor) do
      {:ok,
       %{
         type: "refund",
         charge_id: charge.id,
         charge_identity: charge.processor_id || charge.id,
         reviewed_processor: charge.processor,
         reviewed_processor_id: charge.processor_id,
         reviewed_customer_id: charge.customer_id,
         reviewed_owner_type: charge.customer && charge.customer.owner_type,
         reviewed_owner_id: charge.customer && charge.customer.owner_id,
         currency: charge.currency,
         reviewed_amount_minor: charge.amount_cents,
         reviewed_status: charge.status,
         reviewed_refundable_minor: refundable_minor,
         amount_minor: amount_minor,
         reason: blank_to_nil(params["reason"]),
         source_event_id: source_event && source_event.id,
         source_webhook_event_id: source_event && source_event.caused_by_webhook_event_id
       }}
    else
      false -> {:error, "This charge is not currently eligible for a refund."}
      {:error, _reason} = error -> error
    end
  end

  defp selected_source_event(%{"source_event_id" => event_id}, events)
       when event_id not in [nil, ""] do
    Enum.find(events, fn event -> Integer.to_string(event.id) == event_id end)
  end

  defp selected_source_event(_params, _events), do: nil

  defp parse_amount_minor(nil, default) when is_integer(default) and default > 0,
    do: {:ok, default}

  defp parse_amount_minor("", default) when is_integer(default) and default > 0,
    do: {:ok, default}

  defp parse_amount_minor(nil, _default),
    do: {:error, "Refund amount is unavailable for this charge."}

  defp parse_amount_minor("", _default),
    do: {:error, "Refund amount is unavailable for this charge."}

  defp parse_amount_minor(value, max_amount) do
    case Integer.parse(value) do
      {amount, ""} when amount > 0 and amount <= max_amount ->
        {:ok, amount}

      {amount, ""} when amount > max_amount ->
        {:error, "Refund amount cannot exceed the remaining refundable balance."}

      {amount, ""} when amount <= 0 ->
        {:error, "Refund amount must be greater than zero."}

      _ ->
        {:error, "Refund amount must be a whole number in minor units."}
    end
  end

  defp dismiss_step_up_if_pending(socket) do
    if socket.assigns[:step_up_pending] do
      StepUp.dismiss_challenge(socket)
    else
      socket
    end
  end

  defp step_up_action(action) do
    %{
      type: "refund.issue",
      subject_type: "Charge",
      subject_id: action.charge_id,
      caused_by_event_id: action.source_event_id,
      caused_by_webhook_event_id: action.source_webhook_event_id
    }
  end

  defp execute_refund(socket, action) do
    case revalidate_refund(socket, action) do
      {:ok, charge} ->
        result =
          with_admin_context(socket.assigns.current_admin, fn operation_id ->
            opts = refund_opts(action, action.currency, operation_id)
            Billing.create_refund(charge, opts)
          end)

        case result do
          {:ok, %Refund{} = refund} ->
            result_kind = refund_outcome_kind(refund.status)

            socket
            |> record_admin_audit(action, refund.id)
            |> refresh_charge(charge.id)
            |> assign(:refund_outcome, refund_outcome(refund, action, result_kind))

          {:error, %Accrue.CardError{}} ->
            socket
            |> assign(:refund_outcome, refund_outcome(nil, action, :declined))

          {:error, _reason} ->
            socket
            |> assign(:refund_outcome, refund_outcome(nil, action, :unconfirmed))
        end

      {:changed, charge} ->
        socket
        |> assign_charge(charge)
        |> push_flash(:warning, "Charge details changed after review. No refund was submitted.")

      :not_found ->
        socket
        |> push_flash(:error, Copy.Locked.owner_access_denied())
        |> redirect(
          to:
            ScopedPath.build(
              socket.assigns.admin_mount_path,
              "/payments",
              socket.assigns.current_owner_scope
            )
        )

      :unauthorized ->
        socket
        |> push_flash(:error, Copy.Locked.owner_access_denied())
        |> redirect(
          to:
            ScopedPath.build(
              socket.assigns.admin_mount_path,
              "/payments",
              socket.assigns.current_owner_scope
            )
        )
    end
    |> assign(:pending_refund, nil)
    |> assign(:refund_drawer_open?, false)
  end

  defp revalidate_refund(socket, action) do
    with {:ok, owner_scope} <- reauthorize_scope(socket),
         {:ok, charge} <- Charges.detail(action.charge_id, owner_scope) do
      refundable = refundable_minor(charge, charge.refunds || [])

      if refund_eligible?(charge, charge.refunds || []) and
           charge.id == action.charge_id and
           charge.processor == action.reviewed_processor and
           charge.processor_id == action.reviewed_processor_id and
           charge.customer_id == action.reviewed_customer_id and
           charge.customer.owner_type == action.reviewed_owner_type and
           charge.customer.owner_id == action.reviewed_owner_id and
           charge.amount_cents == action.reviewed_amount_minor and
           charge.status == action.reviewed_status and
           charge.currency == action.currency and
           refundable == action.reviewed_refundable_minor and
           is_integer(refundable) and action.amount_minor <= refundable do
        {:ok, charge}
      else
        {:changed, charge}
      end
    else
      :not_found -> :not_found
      {:error, _reason} -> :unauthorized
    end
  end

  defp reauthorize_scope(socket) do
    original_scope = socket.assigns.current_owner_scope
    session = socket.assigns.accrue_admin_session

    params =
      if original_scope.mode == :organization,
        do: %{"org" => original_scope.organization_slug},
        else: %{}

    with {:ok, fresh_scope} <- OwnerScope.resolve(session, params),
         true <-
           Auth.actor_id(fresh_scope.current_admin) == Auth.actor_id(socket.assigns.current_admin),
         true <- fresh_scope.mode == original_scope.mode,
         true <- fresh_scope.organization_id == original_scope.organization_id do
      {:ok, fresh_scope}
    else
      _ -> {:error, :unauthorized}
    end
  end

  defp refund_opts(action, currency, operation_id) do
    []
    |> maybe_put_money(action.amount_minor, currency)
    |> maybe_put_reason(action.reason)
    |> Keyword.put(:operation_id, operation_id)
  end

  defp maybe_put_money(opts, nil, _currency), do: opts

  defp maybe_put_money(opts, amount_minor, currency) when is_integer(amount_minor) do
    Keyword.put(opts, :amount, Money.new(amount_minor, currency_atom(currency)))
  end

  defp maybe_put_reason(opts, nil), do: opts
  defp maybe_put_reason(opts, reason), do: Keyword.put(opts, :reason, reason)

  defp with_admin_context(user, fun) do
    operation_id = "admin-ui-" <> Ecto.UUID.generate()
    prior_operation_id = Actor.current_operation_id()

    try do
      Actor.with_actor(%{type: :admin, id: Auth.actor_id(user)}, fn ->
        Actor.put_operation_id(operation_id)
        fun.(operation_id)
      end)
    after
      Actor.put_operation_id(prior_operation_id)
    end
  end

  defp record_admin_audit(socket, action, refund_id) do
    {:ok, _event} =
      Events.record(%{
        type: "admin.charge.refund.completed",
        subject_type: "Charge",
        subject_id: socket.assigns.charge.id,
        actor_type: "admin",
        actor_id: Auth.actor_id(socket.assigns.current_admin),
        caused_by_event_id: action.source_event_id,
        caused_by_webhook_event_id: action.source_webhook_event_id,
        data: %{
          "action_type" => "refund",
          "refund_id" => refund_id
        }
      })

    socket
  end

  defp refresh_charge(socket, charge_id) do
    case Charges.detail(charge_id, socket.assigns.current_owner_scope) do
      {:ok, charge} ->
        reload_data? = socket.assigns.raw_json_loaded? or socket.assigns.raw_json_loading?
        socket = socket |> assign_charge(charge) |> load_payment_activity()
        if reload_data?, do: load_payment_data(socket), else: socket

      :not_found ->
        socket
        |> put_flash(:error, Copy.Locked.owner_access_denied())
        |> redirect(
          to:
            ScopedPath.build(
              socket.assigns.admin_mount_path,
              "/payments",
              socket.assigns.current_owner_scope
            )
        )
    end
  end

  attr(:charge, :map, required: true)
  attr(:customer, :map, required: true)
  attr(:related_items, :list, default: [])
  attr(:id_suffix, :string, default: "")
  slot(:action)

  def payment_overview(assigns) do
    assigns =
      assigns
      |> assign(:invoice, Enum.find(assigns.related_items, &(&1.label == "Invoice")))
      |> assign(:customer_link, Enum.find(assigns.related_items, &(&1.label == "Customer")))

    ~H"""
    <header class="ax-payment-overview" data-role="payment-overview" data-component-group="detail-header-metadata-actions">
      <div class="ax-payment-overview-heading">
        <div class="ax-payment-overview-identity">
          <div class="ax-payment-overview-title">
            <h1 class="ax-payment-heading">Payment</h1>
            <StatusBadge.status_badge status={status_badge(@charge.status)} label={humanize(@charge.status)} />
          </div>
          <p class="ax-payment-overview-id">
            <span>ID</span>
            <%= if @charge.processor_id not in [nil, ""] do %>
              <%= id_badge_value(@charge.processor_id, "charge-provider-id#{@id_suffix}", "Copy payment ID", "payment ID") %>
            <% else %>
              <span class="ax-payment-overview-id-missing">Not recorded</span>
            <% end %>
          </p>
        </div>
        <div :if={@action != []} class="ax-detail-action-band" data-ax-action-band>
          <%= render_slot(@action) %>
        </div>
      </div>
      <div class="ax-payment-overview-facts">
        <dl>
          <dt>Amount</dt>
          <dd class="ax-payment-overview-amount">
            <%= money_text(@charge.amount_cents, @charge.currency) %><span :if={@charge.currency} class="ax-payment-overview-currency"> (<%= String.upcase(@charge.currency) %>)</span>
          </dd>
        </dl>
        <div class="ax-payment-overview-context">
          <dl class="ax-payment-overview-customer-facts">
            <div>
              <dt>Customer</dt>
              <dd>
                <.link :if={@customer_link} class="ax-link" href={@customer_link.href}><%= customer_label(@customer) %></.link>
                <span :if={!@customer_link}><%= customer_label(@customer) %></span>
              </dd>
            </div>
            <div :if={@charge.inserted_at}>
              <dt>Recorded (UTC)</dt>
              <dd><time datetime={DateTime.to_iso8601(@charge.inserted_at)}><%= Calendar.strftime(@charge.inserted_at, "%b %d, %Y") %></time></dd>
            </div>
          </dl>
          <dl :if={@invoice || invoice_reference(@charge)}>
            <dt>Invoice</dt>
            <dd>
              <.link :if={@invoice} class="ax-link" href={@invoice.href}><%= @invoice.value %></.link>
              <span :if={!@invoice}><%= invoice_reference(@charge) %></span>
            </dd>
          </dl>
        </div>
      </div>
    </header>
    """
  end

  attr(:charge, :map, required: true)
  attr(:customer, :map, required: true)
  attr(:refunds, :list, required: true)
  attr(:id_suffix, :string, default: "")

  def payment_refunds(assigns) do
    refundable = refundable_minor(assigns.charge, assigns.refunds)

    unavailable_copy =
      cond do
        refundable == 0 ->
          exhausted_refund_balance_copy(assigns.charge, assigns.refunds)

        is_integer(refundable) and refundable > 0 and
            not refund_processor_supported?(assigns.charge.processor) ->
          Copy.charge_refund_unsupported_processor_info()

        true ->
          nil
      end

    assigns = assign(assigns, :unavailable_copy, unavailable_copy)

    ~H"""
    <section class="ax-payment-refunds ax-stack-sm" data-ax-drill-section="refunds" aria-label="Refunds">
      <h2 class="ax-detail-section-title">Refunds</h2>
      <div class="ax-stack-sm">
        <p :if={@unavailable_copy} class="ax-body ax-measure" data-role="refund-unavailable">
          <%= @unavailable_copy %>
        </p>
        <div :if={@charge.processor == "braintree"} class="ax-stack-sm">
          <p class="ax-body ax-measure"><%= Copy.charge_refund_braintree_eligibility_info() %></p>
          <p class="ax-body ax-measure"><%= Copy.charge_refund_not_final_truth_warning() %></p>
        </div>
        <ul :if={@refunds != []} class="ax-payment-refund-list" role="list">
          <li :for={refund <- @refunds} class="ax-payment-refund">
            <% fees = refund_history_fees(refund) %>
            <% reference = refund_history_reference(refund, @id_suffix) %>
            <div class="ax-payment-refund-amount">
              <MoneyFormatter.money_formatter amount_minor={refund.amount_minor} currency={refund.currency} customer={@customer} />
              <StatusBadge.status_badge status={status_badge(to_string(refund.status))} label={humanize(refund.status)} />
            </div>
            <p class="ax-payment-refund-id">
              <span><%= reference.label %></span>
              <%= reference.value %>
            </p>
            <% reason = refund_reason_label(refund.reason) %>
            <p :if={reason} class="ax-payment-refund-reason"><%= reason %></p>
            <Detail.detail_field_list :if={fees != []} class="ax-payment-refund-fees" fields={fees} />
          </li>
        </ul>
        <p :if={@refunds == [] and is_nil(@unavailable_copy)} class="ax-body">No refunds recorded.</p>
      </div>
    </section>
    """
  end

  defp refund_reason_label(nil), do: nil

  defp refund_reason_label(reason) do
    case String.trim(reason) do
      "" -> nil
      "requested_by_customer" -> "Requested by customer"
      "duplicate" -> "Duplicate charge"
      "fraudulent" -> "Reported as fraudulent"
      "expired_uncaptured_charge" -> "Authorization expired before capture"
      reason -> reason
    end
  end

  defp exhausted_refund_balance_copy(%{amount_cents: 0}, _refunds),
    do: "No refundable balance because the recorded payment amount is zero."

  defp exhausted_refund_balance_copy(charge, refunds) do
    succeeded = Enum.filter(refunds, &(&1.status in [:succeeded, "succeeded"]))

    with amount when is_integer(amount) and amount > 0 <- charge.amount_cents,
         {:ok, total} when total >= amount <-
           refunded_amount(succeeded, supported_currency_code(charge.currency)) do
      "This payment has been fully refunded."
    else
      _ -> "No refundable balance is available for this payment."
    end
  end

  defp refund_history_reference(refund, id_suffix) do
    provider_id = refund.processor_id || refund.stripe_id

    {label, compact_label} =
      if provider_id, do: {"Refund ID", "ID"}, else: {"Refund record ID", "Record ID"}

    field =
      refund_id_field(label, provider_id || refund.id, "refund-history#{id_suffix}", refund.id)

    %{field | label: compact_label}
  end

  defp refund_history_fees(refund) do
    [
      if(is_integer(refund.stripe_fee_refunded_amount_minor),
        do: %{
          label: "Stripe fee refunded",
          value: money_text(refund.stripe_fee_refunded_amount_minor, refund.currency)
        }
      ),
      if(is_integer(refund.merchant_loss_amount_minor),
        do: %{
          label: "Merchant loss",
          value: money_text(refund.merchant_loss_amount_minor, refund.currency)
        }
      )
    ]
    |> Enum.reject(&is_nil/1)
  end

  attr(:id_suffix, :string, default: "")
  attr(:events, :list, default: [])
  attr(:refunds, :list, default: [])
  attr(:customer, :map, default: nil)
  attr(:events_link, :map, default: nil)
  attr(:loaded?, :boolean, default: false)
  attr(:loading?, :boolean, default: false)
  attr(:error?, :boolean, default: false)
  attr(:preview?, :boolean, default: false)

  def payment_activity(assigns) do
    ~H"""
    <section
      id={"charge-activity#{@id_suffix}"}
      class="ax-payment-activity ax-stack-sm"
      data-role="payment-activity"
      data-ax-lazy-activity
      aria-label="Payment activity"
      aria-busy={to_string(@loading?)}
    >
      <h2 class="ax-detail-section-title">Payment activity</h2>
      <div id={"charge-activity-content#{@id_suffix}"} class="ax-stack-sm ax-payment-activity-content">
        <%= cond do %>
          <% @error? -> %>
            <p class="ax-body" role="alert">Payment activity couldn’t load.</p>
            <button :if={!@preview?} class="ax-button ax-button-secondary" type="button" phx-click="load_activity">Retry</button>
          <% @loaded? || (@preview? && !@loading?) -> %>
            <Timeline.timeline
              class="ax-payment-timeline"
              label="Payment activity"
              empty_label="No activity has been recorded for this payment."
              items={timeline_items(@events, @refunds, @customer)}
            />
          <% true -> %>
            <p class="ax-body" role="status" aria-live="polite">Loading payment activity…</p>
        <% end %>
        <p :if={@events_link} class="ax-body ax-payment-audit-link">
          <.link href={@events_link.href} class="ax-link">Payment audit log</.link>
        </p>
      </div>
    </section>
    """
  end

  attr(:charge, :map, required: true)
  attr(:customer, :map, required: true)
  attr(:current_owner_scope, :any, default: nil)
  attr(:id_suffix, :string, default: "")
  attr(:load_data?, :boolean, default: false)
  slot(:inner_block)

  def payment_diagnostics(assigns) do
    ~H"""
    <details
      id={"payment-diagnostics#{@id_suffix}"}
      class="ax-detail-section ax-payment-diagnostics"
      data-role="payment-diagnostics"
      phx-hook={if @load_data?, do: "PreserveDisclosure"}
    >
      <Disclosure.summary label="Payment diagnostics" phx-click={if @load_data?, do: "load_raw_json"} />
      <div class="ax-stack-md ax-payment-diagnostics-content">
        <Detail.detail_field_list fields={diagnostic_fields(@charge, @customer, @current_owner_scope, @id_suffix)} />
        <div :if={@charge.subscription_id || invoice_reference(@charge)} data-ax-drill-section="related-references">
          <Detail.detail_field_list fields={related_reference_fields(@charge, @id_suffix)} />
        </div>
        <div :if={@charge.last_stripe_event_id || @charge.last_stripe_event_ts} data-ax-drill-section="stored-provider-evidence">
          <Detail.detail_field_list fields={provider_evidence_fields(@charge, @id_suffix)} />
        </div>
        <%= render_slot(@inner_block) %>
      </div>
    </details>
    """
  end

  attr(:charge, :map, required: true)
  attr(:refunds, :list, default: [])
  attr(:id_suffix, :string, default: "")
  attr(:loaded?, :boolean, default: false)
  attr(:loading?, :boolean, default: false)
  attr(:error?, :boolean, default: false)
  attr(:payload, :map, default: nil)
  attr(:preview?, :boolean, default: false)

  def payment_data(assigns) do
    assigns =
      assign(
        assigns,
        :provider_data?,
        is_map(assigns.charge.data) and map_size(assigns.charge.data) > 0
      )

    ~H"""
    <section
      class="ax-payment-data ax-stack-sm"
      data-role="payment-data"
      data-ax-lazy-json
      aria-label="Payment data (JSON)"
      aria-busy={to_string(@loading?)}
    >
      <h3 class="ax-detail-section-title">Payment data (JSON)</h3>
      <%= cond do %>
        <% @error? -> %>
          <p class="ax-body" role="alert">Payment data couldn’t load.</p>
          <button :if={!@preview?} class="ax-button ax-button-secondary" type="button" phx-click="load_raw_json">Retry</button>
        <% @loading? -> %>
          <p class="ax-body" role="status" aria-live="polite">Loading payment data…</p>
        <% @preview? && !@provider_data? -> %>
          <p class="ax-body">No provider payload is on file for this payment.</p>
        <% @preview? || @loaded? -> %>
          <JsonViewer.json_viewer
            id={"charge-data#{@id_suffix}"}
            label="Payment data"
            show_heading={false}
            show_root={false}
            copy_button_label="Copy JSON"
            payload={@payload || charge_payload(@charge, @refunds)}
          />
        <% true -> %>
          <p class="ax-body" role="status" aria-live="polite">Loading payment data…</p>
      <% end %>
    </section>
    """
  end

  defp diagnostic_fields(charge, customer, scope, id_suffix) do
    [
      %{label: "Access scope", value: charge_scope_summary(scope)},
      %{label: "Account type", value: charge_owner_summary(customer)},
      %{
        label: "Billed account record ID",
        value:
          id_badge_value(
            customer.owner_id,
            "charge-owner-id#{id_suffix}",
            "Copy billed account record ID",
            "billed account record ID"
          )
      },
      %{
        label: "Payment record ID",
        value:
          id_badge_value(
            charge.id,
            "charge-record-id#{id_suffix}",
            "Copy payment record ID",
            "payment record ID"
          )
      },
      %{label: "Provider", value: charge.processor || unknown_evidence()},
      %{label: "Provider status", value: stored_charge_status(charge.status)},
      %{
        label: "Refund rows total",
        value: refund_rows_total(charge.refunds || [], charge.currency)
      },
      %{
        label: "Refundable balance",
        value:
          qualified_money_text(refundable_minor(charge, charge.refunds || []), charge.currency)
      },
      %{
        label: "Provider-created time",
        value: processor_created(charge.data && charge.data["created"], id_suffix)
      },
      %{label: "Recorded in Accrue", value: recorded_timestamp(charge.inserted_at, id_suffix)}
    ]
  end

  defp related_reference_fields(charge, id_suffix) do
    [
      %{
        label: "Subscription record ID",
        value:
          id_badge_value(
            charge.subscription_id,
            "charge-subscription-id#{id_suffix}",
            "Copy subscription record ID",
            "subscription record ID"
          )
      },
      %{label: "Provider invoice ID", value: invoice_context(charge, id_suffix)}
    ]
  end

  defp provider_evidence_fields(charge, id_suffix) do
    [
      %{
        label: "Provider event ID",
        value:
          id_badge_value(
            charge.last_stripe_event_id,
            "charge-provider-event-id#{id_suffix}",
            "Copy stored provider event ID",
            "stored provider event ID"
          )
      },
      %{
        label: "Provider event time",
        value: stored_provider_event_time(charge.last_stripe_event_ts, id_suffix)
      }
    ]
  end

  attr(:charge, :map, required: true)

  def payment_fees(assigns) do
    assigns = assign(assigns, :fields, fee_breakdown_fields(assigns.charge))

    ~H"""
    <section :if={@fields != []} class="ax-payment-fees" data-ax-drill-section="fee-breakdown">
      <h2 class="ax-detail-section-title">Fee breakdown</h2>
      <Detail.detail_field_list fields={@fields} />
    </section>
    """
  end

  defp fee_breakdown_fields(%{processor: "braintree"}), do: []

  defp fee_breakdown_fields(charge) do
    data = charge.data || %{}
    stripe_fee = charge.stripe_fee_amount_minor
    stripe_currency = charge.stripe_fee_currency || charge.currency
    platform_fee = data["application_fee_amount"]

    [
      %{label: "Stripe fee", value: fee_text(stripe_fee, stripe_currency)},
      if(is_integer(platform_fee) || data["application"] || data["transfer_data"],
        do: %{label: "Platform fee", value: fee_text(platform_fee, charge.currency)}
      ),
      recorded_net(data)
    ]
    |> Enum.reject(&is_nil/1)
  end

  defp recorded_net(%{"balance_transaction" => %{"net" => net, "currency" => currency}})
       when is_integer(net) and is_binary(currency) and byte_size(currency) == 3,
       do: %{label: "Net reported by Stripe", value: money_text(net, currency)}

  defp recorded_net(_data), do: nil

  defp fee_text(amount, currency) when is_integer(amount), do: money_text(amount, currency)
  defp fee_text(_amount, _currency), do: "Not recorded"

  defp processor_created(%DateTime{} = value, id_suffix),
    do: timestamp_field(value, "payment-processor-created-at#{id_suffix}")

  defp processor_created(value, id_suffix) when is_integer(value) do
    case DateTime.from_unix(value) do
      {:ok, instant} -> timestamp_field(instant, "payment-processor-created-at#{id_suffix}")
      _ -> unknown_evidence()
    end
  end

  defp processor_created(value, id_suffix) when is_binary(value) do
    case DateTime.from_iso8601(value) do
      {:ok, instant, _} -> timestamp_field(instant, "payment-processor-created-at#{id_suffix}")
      _ -> unknown_evidence()
    end
  end

  defp processor_created(_value, _id_suffix), do: unknown_evidence()

  defp stored_provider_event_time(%DateTime{} = value, id_suffix),
    do: timestamp_field(value, "payment-provider-event-at#{id_suffix}")

  defp stored_provider_event_time(_value, _id_suffix), do: unknown_evidence()

  defp invoice_context(charge, id_suffix),
    do:
      id_badge_value(
        invoice_reference(charge),
        "charge-invoice-id#{id_suffix}",
        "Copy invoice ID",
        "invoice ID"
      )

  defp invoice_reference(%{data: %{"invoice" => %{"id" => value}}})
       when is_binary(value) and value != "", do: value

  defp invoice_reference(%{data: %{"invoice" => value}}) when is_binary(value) and value != "",
    do: value

  defp invoice_reference(_charge), do: nil

  defp id_badge_value(value, id, label, copy_label) when is_binary(value) and value != "" do
    assigns = %{id: id, value: value, label: label, copy_label: copy_label}

    ~H"""
    <IdBadge.id_badge
      id={@id}
      id_value={@value}
      label={@label}
      copy_label={@copy_label}
      variant="plain"
    />
    """
  end

  defp id_badge_value(_value, _id, _label, _copy_label), do: unknown_evidence()

  defp charge_scope_summary(%OwnerScope{mode: :organization} = scope) do
    organization =
      scope.organization_display_name || scope.organization_slug || "selected organization"

    "Organization #{organization}"
  end

  defp charge_scope_summary(%OwnerScope{mode: :global}), do: "Global owner scope"
  defp charge_scope_summary(_scope), do: "Active owner scope"

  defp stored_charge_status(status) when is_binary(status) and status != "", do: status
  defp stored_charge_status(_status), do: unknown_evidence()

  defp refund_rows_total(refunds, currency) do
    with code when is_binary(code) <- supported_currency_code(currency),
         {:ok, amount} <- refunded_amount(refunds, code) do
      qualified_money_text(amount, currency)
    else
      _ -> unknown_evidence()
    end
  end

  defp qualified_money_text(amount, currency) when is_integer(amount) and is_binary(currency),
    do: "#{money_text(amount, currency)} (#{String.upcase(currency)})"

  defp qualified_money_text(_amount, _currency), do: unknown_evidence()

  defp unknown_evidence, do: Copy.charge_evidence_unknown()

  defp recorded_timestamp(value, id_suffix),
    do: timestamp_field(value, "payment-recorded-at#{id_suffix}")

  defp timestamp_field(value, id) do
    assigns = %{value: value, id: id}

    ~H"""
    <Timestamp.timestamp value={@value} id={@id} />
    """
  end

  defp billing_account_name(
         %{owner_type: "Organization", owner_id: owner_id},
         %{
           mode: :organization,
           organization_id: organization_id,
           organization_display_name: display_name
         }
       )
       when is_binary(owner_id) and owner_id != "" and owner_id == organization_id and
              is_binary(display_name) do
    case String.trim(display_name) do
      "" -> nil
      name -> name
    end
  end

  defp billing_account_name(_customer, _owner_scope), do: nil

  defp charge_owner_summary(customer), do: charge_owner_summary(customer, nil)

  defp charge_owner_summary(%{owner_type: owner_type} = customer, owner_scope)
       when is_binary(owner_type) and owner_type != "" do
    billing_account_name(customer, owner_scope) || owner_type
  end

  defp charge_owner_summary(_customer, _owner_scope), do: "Owner"

  defp refund_drawer_open?(open?, pending_refund), do: open? || not is_nil(pending_refund)

  defp refund_outcome(%Refund{} = refund, action, kind) do
    %{
      kind: kind,
      status: refund.status,
      payment_identity: action.charge_identity,
      payment_record_id: action.charge_id,
      requested_amount_minor: action.amount_minor,
      requested_currency: action.currency,
      recorded_amount_minor: refund.amount_minor,
      recorded_currency: refund.currency
    }
  end

  defp refund_outcome(nil, action, kind) when kind in [:declined, :unconfirmed] do
    %{
      kind: kind,
      status: kind,
      payment_identity: action.charge_identity,
      payment_record_id: action.charge_id,
      requested_amount_minor: action.amount_minor,
      requested_currency: action.currency,
      recorded_amount_minor: nil,
      recorded_currency: action.currency
    }
  end

  defp refund_outcome_amounts(outcome) do
    requested = %{
      label: "Requested refund",
      value: refund_review_amount(outcome.requested_amount_minor, outcome.requested_currency)
    }

    recorded = %{
      label: "Refund amount",
      value: refund_review_amount(outcome.recorded_amount_minor, outcome.recorded_currency)
    }

    cond do
      not is_integer(outcome.recorded_amount_minor) ->
        [requested]

      {outcome.recorded_amount_minor, outcome.recorded_currency} ==
          {outcome.requested_amount_minor, outcome.requested_currency} ->
        [recorded]

      true ->
        [%{recorded | label: "Recorded refund"}, requested]
    end
  end

  defp refund_outcome_kind(:succeeded), do: :created
  defp refund_outcome_kind(:pending), do: :pending
  defp refund_outcome_kind(_status), do: :unconfirmed

  defp refund_outcome_status(:created), do: {"moss", "Succeeded"}
  defp refund_outcome_status(:pending), do: {"cobalt", "Pending"}
  defp refund_outcome_status(:declined), do: {"danger", "Declined"}
  defp refund_outcome_status(:unconfirmed), do: {"amber", "Not confirmed"}

  defp refund_outcome_message(:created), do: Copy.charge_refund_created_info()
  defp refund_outcome_message(:pending), do: Copy.charge_refund_pending_info()
  defp refund_outcome_message(:declined), do: Copy.charge_refund_declined_info()
  defp refund_outcome_message(:unconfirmed), do: Copy.charge_refund_unconfirmed_info()

  defp timeline_items(events, refunds, customer) do
    refund_records =
      Enum.map(refunds, fn refund ->
        %{
          type: "refund.created",
          inserted_at: refund.inserted_at,
          data: %{"amount_minor" => refund.amount_minor, "currency" => refund.currency}
        }
      end)

    locale = customer && Map.get(customer, :preferred_locale)

    (events ++ refund_records)
    |> Enum.sort_by(& &1.inserted_at, DateTime)
    |> Enum.map(fn event ->
      presentation = AccrueAdmin.EventPresentation.for(event.type)

      %{
        title: presentation.label,
        at: format_datetime(event.inserted_at),
        datetime: event.inserted_at && DateTime.to_iso8601(event.inserted_at),
        tone: presentation.tone,
        body: timeline_amount(event, locale),
        details: if(presentation.family == :other, do: event.type),
        details_label: "Event type"
      }
    end)
  end

  defp timeline_amount(%{type: type, data: data}, locale)
       when type in ["charge.succeeded", "refund.created"] and is_map(data) do
    amount = data["amount_minor"] || data["amount_cents"]
    currency = supported_currency_code(data["currency"])

    if is_integer(amount) and currency, do: MoneyFormatter.format_money(amount, currency, locale)
  end

  defp timeline_amount(_event, _locale), do: nil

  defp raw_payload(charge, refunds), do: charge_payload(charge, refunds)

  defp charge_payload(charge, refunds) do
    %{
      "charge" => %{
        "processor_id" => charge.processor_id,
        "status" => charge.status,
        "amount_cents" => charge.amount_cents,
        "currency" => charge.currency,
        "stripe_fee_amount_minor" => charge.stripe_fee_amount_minor,
        "data" => charge.data || %{},
        "metadata" => charge.metadata || %{}
      },
      "refunds" =>
        Enum.map(refunds, fn refund ->
          %{
            "id" => refund.id,
            "stripe_id" => refund.stripe_id,
            "amount_minor" => refund.amount_minor,
            "status" => refund.status,
            "stripe_fee_refunded_amount_minor" => refund.stripe_fee_refunded_amount_minor,
            "merchant_loss_amount_minor" => refund.merchant_loss_amount_minor
          }
        end)
    }
  end

  defp status_badge("succeeded"), do: :paid
  defp status_badge("failed"), do: :warning
  defp status_badge("processing"), do: :processing
  defp status_badge(_), do: :info

  defp related_items(charge, customer, mount_path, scope, return_path) do
    customer_items =
      if customer do
        [
          %{
            icon: :users,
            label: "Customer",
            value: customer.name || customer.email,
            href:
              ScopedPath.build(mount_path, "/customers/#{customer.id}", scope, %{
                "return_to" => return_path
              })
          }
        ]
      else
        []
      end

    customer_items ++
      invoice_items(charge, mount_path, scope) ++
      [
        %{
          icon: :events,
          label: "Charge events",
          href:
            ScopedPath.build(mount_path, "/events", scope, %{
              "subject_type" => "Charge",
              "subject_id" => charge.id
            })
        }
      ]
  end

  defp invoice_items(charge, mount_path, scope) do
    with reference when is_binary(reference) <- invoice_reference(charge),
         %Invoice{} = invoice <-
           Repo.get_by(Invoice,
             customer_id: charge.customer_id,
             processor: charge.processor,
             processor_id: reference
           ) do
      [
        %{
          label: "Invoice",
          value: invoice.number || reference,
          href: ScopedPath.build(mount_path, "/invoices/#{invoice.id}", scope)
        }
      ]
    else
      _ -> []
    end
  end

  defp customer_label(customer),
    do: customer.name || customer.email || customer.processor_id || customer.id

  defp money_text(amount_minor, currency) when is_integer(amount_minor) do
    MoneyFormatter.format_money(amount_minor, currency)
  end

  defp money_text(_amount_minor, _currency), do: "Unavailable"

  defp refund_review_fields(action, charge, customer, owner_scope, prefix, dispatching?) do
    customer_name = customer_label(customer)
    account_name = billing_account_name(customer, owner_scope)

    available_amount =
      unless dispatching? do
        %{
          label: "Available to refund",
          value: qualified_money_text(action.reviewed_refundable_minor, action.currency)
        }
      end

    target = [
      %{label: "Customer", value: customer_name},
      refund_id_field("Payment ID", charge.processor_id || charge.id, prefix, "payment"),
      if(charge.status == "settling", do: %{label: "Payment status", value: "Settling"})
    ]

    %{
      target: Enum.reject(target, &is_nil/1),
      amount:
        Enum.reject(
          [
            %{
              label: "Requested refund",
              value: refund_review_amount(action.amount_minor, action.currency)
            },
            available_amount
          ],
          &is_nil/1
        ),
      record_ids:
        Enum.reject(
          [
            refund_id_field("Payment record ID", charge.id, prefix, "payment-record"),
            refund_id_field("Customer ID", customer.id, prefix, "customer"),
            if(action.source_event_id,
              do:
                refund_id_field(
                  "Related audit event ID",
                  to_string(action.source_event_id),
                  prefix,
                  "source-event"
                )
            )
          ],
          &is_nil/1
        ),
      billing_account:
        Enum.reject(
          [
            if(account_name && account_name != customer_name,
              do: %{label: "Billing account", value: account_name}
            ),
            if(customer.owner_id,
              do: refund_id_field("Billing account ID", customer.owner_id, prefix, "owner")
            )
          ],
          &is_nil/1
        )
    }
  end

  defp refund_review_amount(amount, currency) when is_integer(amount) and is_binary(currency) do
    assigns = %{amount: money_text(amount, currency), currency: String.upcase(currency)}

    ~H"""
    <%= @amount %><span class="ax-payment-overview-currency"> (<%= @currency %>)</span>
    """
  end

  defp refund_review_amount(_amount, _currency), do: unknown_evidence()

  defp refund_id_field(label, value, prefix, key) do
    copy_label = String.replace_suffix(String.downcase(label), " id", " ID")

    %{
      label: label,
      value: id_badge_value(value, "#{prefix}-#{key}", "Copy #{copy_label}", copy_label)
    }
  end

  defp charge_refund_error_copy(socket) do
    [
      Copy.resource_state_copy(:payments, :error,
        owner_scope: owner_scope_copy(socket.assigns.current_owner_scope)
      ).body,
      "Retry from the charge refund panel."
    ]
    |> Enum.join(" ")
  end

  defp owner_scope_copy(%{mode: :organization, organization_slug: slug}) when is_binary(slug),
    do: "organization #{slug}"

  defp owner_scope_copy(%{mode: :global}), do: "global owner scope"
  defp owner_scope_copy(_owner_scope), do: "the active organization scope"

  defp push_flash(socket, kind, message) do
    assign(socket, :flashes, [%{kind: kind, message: message} | socket.assigns.flashes])
  end

  defp refund_outcome_requires_reconciliation?(socket) do
    match?(%{kind: :unconfirmed}, socket.assigns[:refund_outcome])
  end

  defp require_refund_outcome_review(socket) do
    push_flash(socket, :warning, Copy.charge_refund_reconciliation_required_info())
  end

  defp blank_to_nil(nil), do: nil
  defp blank_to_nil(""), do: nil
  defp blank_to_nil(value), do: value

  defp refund_eligible?(charge, refunds) do
    remaining_minor = refundable_minor(charge, refunds)

    refund_processor_supported?(charge.processor) and
      charge.status in ["succeeded", "settling"] and
      is_integer(charge.amount_cents) and
      is_integer(remaining_minor) and remaining_minor > 0 and
      MoneyFormatter.format_money(charge.amount_cents, charge.currency) != "--"
  end

  defp refund_processor_supported?(processor), do: processor in ["stripe", "braintree", "fake"]

  defp refund_action_available?(charge, refunds, outcome) do
    refund_eligible?(charge, refunds) and not match?(%{kind: :unconfirmed}, outcome)
  end

  defp refundable_minor(charge, refunds) do
    with amount when is_integer(amount) <- charge.amount_cents,
         currency when is_binary(currency) <- supported_currency_code(charge.currency),
         {:ok, refunded} <- refunded_amount(refunds, currency) do
      max(amount - refunded, 0)
    else
      _ -> nil
    end
  end

  defp refunded_amount(refunds, currency) do
    Enum.reduce_while(refunds, {:ok, 0}, fn refund, {:ok, total} ->
      if is_integer(refund.amount_minor) and supported_currency_code(refund.currency) == currency do
        {:cont, {:ok, total + refund.amount_minor}}
      else
        {:halt, :error}
      end
    end)
  end

  defp supported_currency_code(currency) when is_binary(currency) do
    code = String.downcase(currency)

    case Elixir.Money.Currency.currency_for_code(code) do
      {:ok, _} -> code
      _ -> nil
    end
  end

  defp supported_currency_code(currency) when is_atom(currency), do: Atom.to_string(currency)
  defp supported_currency_code(_currency), do: nil

  defp currency_atom(currency) when is_atom(currency), do: currency
  defp currency_atom(currency), do: String.to_atom(String.downcase(currency))

  defp humanize(value) when is_atom(value), do: value |> Atom.to_string() |> humanize()

  defp humanize(value) when is_binary(value) do
    value
    |> String.replace("_", " ")
    |> String.split()
    |> Enum.map_join(" ", &String.capitalize/1)
  end

  defp format_datetime(%DateTime{} = value), do: Calendar.strftime(value, "%b %d, %Y %H:%M UTC")
  defp format_datetime(_value), do: "Unknown"

  defp admin_path(admin, suffix), do: (admin["mount_path"] || "/billing") <> suffix

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end
end
