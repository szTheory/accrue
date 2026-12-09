defmodule AccrueAdmin.Live.ChargeLive do
  @moduledoc false

  use Phoenix.LiveView

  alias Accrue.{Actor, Auth, Billing, Events, Money}
  alias Accrue.Billing.{Invoice, Refund}
  alias Accrue.Repo

  alias AccrueAdmin.Components.{
    AppShell,
    Button,
    Detail,
    Disclosure,
    FlashGroup,
    IdBadge,
    JsonViewer,
    MoneyFormatter,
    Overlay,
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

  @stripe_refund_reasons [
    {"Requested by customer", "requested_by_customer"},
    {"Duplicate payment", "duplicate"},
    {"Fraudulent payment", "fraudulent"}
  ]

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
         |> assign(:refund_form_values, %{})
         |> assign(:refund_form_error, nil)
         |> assign(:pending_refund, nil)
         |> assign(:refund_outcome, nil)}
    end
  end

  def handle_event("submit_refund", params, socket), do: prepare_refund(params, socket, true)
  def handle_event("prepare_refund", params, socket), do: prepare_refund(params, socket, false)

  def handle_event("edit_refund", _params, socket) do
    {:noreply, socket |> dismiss_step_up_if_pending() |> assign(:pending_refund, nil)}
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
    if socket.assigns.step_up_pending or
         socket.assigns[:refund_form_values][:confirmed?],
       do: {:noreply, socket},
       else: confirm_refund(socket)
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
    {:noreply, dismiss_refund_verification(socket)}
  end

  def handle_event("step_up_dismiss", _params, socket) do
    {:noreply, dismiss_refund_verification(socket)}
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
  attr(:refund_form_values, :map, default: %{})
  attr(:refund_form_error, :string, default: nil)
  attr(:step_up_pending, :boolean, default: false)
  attr(:step_up_challenge, :map, default: nil)
  attr(:step_up_error, :any, default: nil)
  attr(:storybook_static_preview?, :boolean, default: false)
  attr(:storybook_payment_list_href, :string, default: nil)
  attr(:storybook_refund_action_href, :string, default: nil)
  attr(:storybook_refund_request, :map, default: nil)
  attr(:storybook_refund_return_fragment, :string, default: nil)
  attr(:storybook_refund_result_example_href, :string, default: nil)
  attr(:payment_dom_suffix, :string, default: "")

  def payment_page(assigns) do
    payments_path =
      assigns[:storybook_payment_list_href] ||
        ScopedPath.build(assigns.admin_mount_path, "/payments", assigns[:current_owner_scope])

    assigns =
      assigns
      |> assign_new(:storybook_static_preview?, fn -> false end)
      |> assign_new(:refund_form_values, fn -> %{} end)
      |> assign_new(:refund_form_error, fn -> nil end)
      |> assign_new(:step_up_pending, fn -> false end)
      |> assign_new(:step_up_challenge, fn -> nil end)
      |> assign_new(:step_up_error, fn -> nil end)
      |> assign_new(:refund_outcome, fn -> nil end)
      |> assign_new(:refund_dispatching?, fn -> false end)
      |> then(fn assigns ->
        assign(
          assigns,
          show_refund_review?: assigns.pending_refund && !assigns.refund_form_values[:confirmed?],
          activity_href:
            if(assigns.storybook_static_preview?,
              do: "#charge-activity-content#{assigns.payment_dom_suffix}",
              else: "#charge-activity"
            )
        )
      end)
      |> assign(:payments_path, payments_path)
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
        <Detail.record_navigation
          list_label="Payments"
          list_path={@payments_path}
          title="Payment"
          return_path={@return_path}
          return_label={@return_label}
        />

        <.refund_feedback
          :if={@refund_outcome}
          outcome={@refund_outcome}
          id_suffix={@payment_dom_suffix}
          preview?={@storybook_static_preview?}
          activity_href={@activity_href}
        />

        <.payment_overview charge={@charge} customer={@customer} related_items={@related_items} id_suffix={@payment_dom_suffix}>
          <:action :if={
            @storybook_static_preview? and is_binary(@storybook_refund_action_href) and
              not @refund_dispatching? and
              refund_action_available?(@charge, @refunds, @refund_outcome)
          }>
            <Button.button
              href={@storybook_refund_action_href}
              data-role="storybook-static-refund-action"
              data-ax-primary-action
              aria-haspopup={if String.starts_with?(@storybook_refund_action_href, "#"), do: "dialog"}
              aria-label={Copy.action_hidden_context("Refund", resource: "charge", object: @charge.processor_id || @charge.id)}
            >
              Refund charge
            </Button.button>
          </:action>
          <:action :if={!@storybook_static_preview? && refund_action_available?(@charge, @refunds, @refund_outcome)}>
            <Button.button
              phx-click="open_refund_drawer"
              id="open-payment-refund"
              data-ax-primary-action
              aria-label={Copy.action_hidden_context("Refund", resource: "charge", object: @charge.processor_id || @charge.id)}
            >
              Refund charge
            </Button.button>
          </:action>
        </.payment_overview>

        <FlashGroup.flash_group flashes={@flashes} />

        <section class="ax-stack-xl ax-payment-details" aria-label="Payment details">
          <section
            :if={@storybook_static_preview? and @storybook_refund_request}
            data-role="storybook-static-refund-request"
          >
            <.refund_request_preview
              charge={@charge}
              customer={@customer}
              refundable_minor={refundable_minor(@charge, @refunds)}
              id_suffix={@payment_dom_suffix}
              preview={@storybook_refund_request}
              return_fragment={@storybook_refund_return_fragment}
              staged?={not is_nil(@storybook_refund_return_fragment)}
            />
          </section>
          <.storybook_refund_review_frame
            :if={@storybook_static_preview? and is_nil(@storybook_refund_request) and not is_nil(@pending_refund) and refund_eligible?(@charge, @refunds)}
            id={"refund-review#{@payment_dom_suffix}"}
          >
            <.refund_confirm_panel
              pending_refund={@pending_refund}
              charge={@charge}
              customer={@customer}
              id_prefix={"refund-review#{@payment_dom_suffix}"}
              activity_href={"#charge-activity-content#{@payment_dom_suffix}"}
              dispatching?={@refund_dispatching?}
              show_original_payment?={false}
              verification_message={if @step_up_pending, do: Copy.charge_refund_verification_message(@step_up_challenge)}
            />
            <:footer
              :if={
                is_binary(@storybook_refund_result_example_href) and not @step_up_pending and
                  not @refund_dispatching?
              }
            >
              <.refund_review_action
                preview_href={@storybook_refund_result_example_href}
                dispatching?={@refund_dispatching?}
                disabled?={@step_up_pending}
              />
            </:footer>
          </.storybook_refund_review_frame>
          <.payment_refunds
            charge={@charge}
            customer={@customer}
            refunds={@refunds}
            refund_outcome={@refund_outcome}
            activity_href={@activity_href}
            id_suffix={@payment_dom_suffix}
          />
        </section>

        <.payment_activity
          id_suffix={@payment_dom_suffix}
          events={@timeline_events}
          refunds={@refunds}
          customer={@customer}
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
          <p :if={@events_link} class="ax-body">
            <.link href={@events_link.href} class="ax-link" data-role="payment-audit-link">Audit events for this payment</.link>
          </p>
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

        <Overlay.overlay
          :if={not @storybook_static_preview?}
          id="charge-refund-drawer"
          open={refund_drawer_open?(@refund_drawer_open?, @pending_refund)}
          class="ax-refund-modal-shell"
          scroll_body
          title={if @show_refund_review?, do: "Review refund", else: "Refund payment"}
          subtitle={if !@show_refund_review?, do: customer_label(@customer)}
          close_icon?
          focus_return_to="#open-payment-refund"
          close_event="cancel_pending_refund"
          component_group="modal-confirm"
        >
          <%= if @show_refund_review? do %>
            <.refund_confirm_panel
              pending_refund={@pending_refund}
              charge={@charge}
              customer={@customer}
              dispatching?={@refund_dispatching?}
              show_title?={false}
            />
          <% else %>
            <.refund_form
              charge={@charge}
              refundable_minor={refundable_minor(@charge, @refunds)}
              values={@refund_form_values}
              error={@refund_form_error}
            />
          <% end %>

          <:footer :if={@show_refund_review?}>
            <button type="button" class="ax-button ax-button-secondary" phx-click="edit_refund" disabled={@step_up_pending or @refund_dispatching?}>
              Edit request
            </button>
            <.refund_review_action
              dispatching?={@refund_dispatching?}
              disabled?={@step_up_pending}
            />
          </:footer>
        </Overlay.overlay>

        <div
          :if={not @storybook_static_preview? and refund_drawer_open?(@refund_drawer_open?, @pending_refund)}
          hidden
          aria-hidden="true"
          data-role="charge-refund-drawer-test-mirror"
        >
          <section data-ax-overlay-panel data-presentation="modal">
            <%= if @show_refund_review? do %>
              <.refund_confirm_panel
                pending_refund={@pending_refund}
                charge={@charge}
                customer={@customer}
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
                <%= if @refund_dispatching?, do: "Submitting refund…", else: Copy.charge_refund_confirm_label() %>
              </button>
            <% else %>
              <.refund_form
                charge={@charge}
                refundable_minor={refundable_minor(@charge, @refunds)}
                id_suffix="-mirror"
                values={@refund_form_values}
                error={@refund_form_error}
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
            <p class="ax-body">Refund amount <%= refund_review_amount(@pending_refund.amount_minor, @pending_refund.currency) %></p>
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
        confirm_label:
          if(assigns.dispatching?,
            do: "Submitting refund…",
            else: Copy.charge_refund_confirm_label()
          ),
        blocked?: assigns.disabled? or assigns.dispatching?
      )

    ~H"""
    <%= if @preview_href do %>
      <button :if={@dispatching?} type="button" class="ax-button ax-button-primary" disabled>
        <%= @confirm_label %>
      </button>
      <a
        :if={!@blocked?}
        href={@preview_href}
        class="ax-button ax-button-primary"
        data-role="storybook-refund-result-example"
      >
        <%= @confirm_label %>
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
        phx-disable-with="Submitting refund…"
      >
        <%= @confirm_label %>
      </button>
    <% end %>
    """
  end

  attr(:pending_refund, :map, required: true)
  attr(:charge, :map, required: true)
  attr(:customer, :map, required: true)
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
          assigns.id_prefix,
          assigns.dispatching?
        )
      )

    ~H"""
    <section class="ax-refund-confirm-panel" data-role="confirm-panel">
      <header class="ax-refund-confirm-panel__header" data-role={if @verification_message, do: "storybook-static-step-up"}>
        <h2 :if={@show_title?} class="ax-detail-section-title"><%= if @verification_message, do: Copy.charge_refund_verification_title(), else: "Refund request" %></h2>
        <p :if={@dispatching?} role="status" class="ax-body ax-measure" data-role="refund-dispatch-status">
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
      <p :if={@pending_refund.reason == "fraudulent" && @charge.processor == "stripe"} class="ax-body ax-refund-fraud-note">
        Stripe will add the card and email from this payment to your block lists.
      </p>
      <div :if={@show_original_payment?} class="ax-refund-confirm-panel__group" role="group" aria-label="Original payment" data-role="refund-target">
        <p class="ax-refund-confirm-panel__group-title">Original payment</p>
        <Detail.detail_field_list fields={@review_fields.target} />
      </div>
    </section>
    """
  end

  attr(:charge, :map, required: true)
  attr(:customer, :map, required: true)
  attr(:refundable_minor, :integer, default: nil)
  attr(:id_suffix, :string, default: "")
  attr(:preview, :map, required: true)
  attr(:return_fragment, :string, default: nil)
  attr(:staged?, :boolean, default: false)

  def refund_request_preview(assigns) do
    ~H"""
    <Overlay.overlay
      id={"refund-payment-preview" <> @id_suffix}
      class="ax-refund-modal-shell"
      scroll_body
      close_icon?
      preview_fragment="#refund-request"
      preview_return={@return_fragment}
      preview_staged={@staged?}
      title="Refund payment"
      subtitle={customer_label(@customer)}
    >
      <.refund_form charge={@charge} refundable_minor={@refundable_minor} id_suffix={@id_suffix} preview={@preview} />
    </Overlay.overlay>
    """
  end

  attr(:id, :string, required: true)
  slot(:inner_block, required: true)
  slot(:footer)

  defp storybook_refund_review_frame(assigns) do
    ~H"""
    <section data-role="storybook-static-refund-review">
      <div id={@id} class="ax-refund-confirm-review">
        <%= render_slot(@inner_block) %>
        <footer :if={@footer != []} class="ax-detail-drawer-footer ax-refund-review-preview-footer"><%= render_slot(@footer) %></footer>
      </div>
    </section>
    """
  end

  attr(:charge, :map, required: true)
  attr(:refundable_minor, :integer, default: nil)
  attr(:id_suffix, :string, default: "")
  attr(:preview, :map, default: nil)
  attr(:values, :map, default: %{})
  attr(:error, :string, default: nil)

  defp refund_form(assigns) do
    preview_error =
      if assigns.preview && assigns.preview.show_error? do
        case parse_refund_amount(
               assigns.preview.amount,
               assigns.charge.currency,
               assigns.refundable_minor
             ) do
          {:error, message} -> message
          {:ok, _amount} -> nil
        end
      end

    assigns =
      assign(assigns,
        field_error: assigns.error || preview_error,
        editable_preview?: assigns.preview[:editable?] == true,
        preview_validation:
          if(assigns.preview[:editable?],
            do: preview_refund_validation(assigns.charge.currency, assigns.refundable_minor)
          ),
        amount:
          assigns.preview[:amount] || assigns.values["amount"] ||
            MoneyFormatter.decimal_input(assigns.refundable_minor, assigns.charge.currency),
        currency: String.upcase(to_string(assigns.charge.currency || "")),
        reason: assigns.preview[:reason] || assigns.values["reason"] || "",
        reasons: @stripe_refund_reasons
      )

    ~H"""
    <section class="ax-stack-md ax-refund-request">
      <div :if={@charge.processor == "braintree"} class="ax-stack-sm">
        <p class="ax-body ax-measure"><%= Copy.charge_refund_braintree_eligibility_info() %></p>
        <p class="ax-body ax-measure"><%= Copy.charge_refund_not_final_truth_warning() %></p>
      </div>

      <.dynamic_tag
        tag_name={if @preview && !@editable_preview?, do: "div", else: "form"}
        {if @editable_preview?, do: %{method: "dialog"}, else: %{}}
        id={"charge-refund-form" <> @id_suffix}
        phx-submit={if !@preview, do: "submit_refund"}
        class="ax-stack-md"
        data-role="refund-form"
        data-ax-action-drawer-form={!@preview}
        data-storybook-refund-validation={@preview_validation}
      >
        <div class="ax-field">
          <label class="ax-label" for={"refund-amount" <> @id_suffix}>Refund amount <span class="ax-muted">(<%= @currency %>)</span></label>
          <input
            id={"refund-amount" <> @id_suffix}
            type="text"
            inputmode="decimal"
            name="amount"
            value={@amount}
            class="ax-input"
            disabled={not is_integer(@refundable_minor) or @refundable_minor <= 0}
            readonly={not is_nil(@preview) and !@editable_preview?}
            required={is_nil(@preview)}
            data-storybook-input={not is_nil(@preview)}
            aria-invalid={if @field_error, do: "true"}
            aria-describedby={if @field_error, do: "refund-amount-error" <> @id_suffix, else: "refund-amount-hint" <> @id_suffix}
          />
          <p id={"refund-amount-hint" <> @id_suffix} class="ax-refund-field-hint">
            <%= money_text(@refundable_minor, @charge.currency) %> available to refund
          </p>
          <p :if={@field_error || @editable_preview?} id={"refund-amount-error" <> @id_suffix} class="ax-refund-field-error" role="alert"><%= @field_error %></p>
        </div>

        <div :if={@charge.processor == "stripe"} class="ax-field">
          <label class="ax-label" for={"refund-reason" <> @id_suffix}>Reason <span class="ax-muted">(optional)</span></label>
          <select
            id={"refund-reason" <> @id_suffix}
            name="reason"
            class="ax-select"
            disabled={not is_nil(@preview) and !@editable_preview?}
          >
            <option value="">Select a reason</option>
            <option
              :for={{label, value} <- @reasons}
              value={value}
              selected={@reason == value}
              data-refund-history-label={if @editable_preview?, do: refund_reason_label(value)}
            ><%= label %></option>
          </select>
        </div>

        <p :if={@charge.processor == "stripe"} class="ax-body ax-refund-fraud-note">
          Stripe will add the card and email from this payment to your block lists.
        </p>

        <div class="ax-detail-actions-row">
          <a
            :if={@preview && @preview.confirmation_href && !@field_error}
            href={@preview.confirmation_href}
            class="ax-button ax-button-primary"
            data-role="storybook-refund-request-confirm"
          ><%= Copy.charge_refund_confirm_label() %></a>

          <button
            :if={!@preview || @editable_preview? || @field_error}
            type={if @preview && !@editable_preview?, do: "button", else: "submit"}
            id={if !@preview and @id_suffix == "", do: "charge-refund-confirm"}
            class="ax-button ax-button-primary"
            data-role="prepare-refund"
            data-ax-action-drawer-prepare={!@preview}
            disabled={not is_nil(@preview) and !@editable_preview?}
            phx-disable-with={if !@preview, do: "Submitting refund…"}
          >
            <%= Copy.charge_refund_confirm_label() %>
          </button>
        </div>
      </.dynamic_tag>
    </section>
    """
  end

  @refund_amount_required "Enter a refund amount."
  @refund_amount_positive "Refund amount must be greater than zero."
  @refund_amount_balance "Refund amount cannot exceed the remaining refundable balance."

  defp preview_refund_validation(currency, max_amount) do
    {:ok, %{iso_digits: digits}} = Elixir.Money.Currency.currency_for_code(currency)

    Jason.encode!(%{
      currency: String.upcase(currency),
      digits: digits,
      max: Integer.to_string(max_amount),
      required: @refund_amount_required,
      precision: refund_amount_precision_error(currency),
      positive: @refund_amount_positive,
      balance: @refund_amount_balance
    })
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
         {:ok, amount_minor} <- requested_refund_amount(params, charge.currency, refundable_minor),
         {:ok, reason} <- requested_refund_reason(charge.processor, params["reason"]) do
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
         reason: reason,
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

  defp requested_refund_amount(%{"amount_minor" => amount}, _currency, max_amount),
    do: parse_amount_minor(amount, max_amount)

  defp requested_refund_amount(params, currency, max_amount),
    do: parse_refund_amount(Map.get(params, "amount", ""), currency, max_amount)

  defp parse_refund_amount(amount, currency, max_amount) when is_binary(amount) do
    amount = String.trim(amount)

    if amount == "" do
      {:error, @refund_amount_required}
    else
      with true <-
             byte_size(amount) <= 32 and
               Regex.match?(~r/\A-?(?:[0-9]+(?:[.,][0-9]+)?|[.,][0-9]+)\z/, amount),
           {:ok, %{iso_digits: digits}} when is_integer(digits) <-
             Elixir.Money.Currency.currency_for_code(currency),
           {%Decimal{exp: exponent} = decimal, ""} when exponent >= -digits <-
             Decimal.parse(String.replace(amount, ",", ".")) do
        minor = Money.from_decimal(decimal, currency_atom(currency)).amount_minor
        parse_amount_minor(Integer.to_string(minor), max_amount)
      else
        _ -> {:error, refund_amount_precision_error(currency)}
      end
    end
  end

  defp parse_refund_amount(_amount, _currency, _max_amount),
    do: {:error, "Enter a valid refund amount."}

  defp refund_amount_precision_error(currency),
    do: "Enter an amount with valid decimal places for #{String.upcase(currency)}."

  defp requested_refund_reason("stripe", reason) when reason not in [nil, ""] do
    if Enum.any?(@stripe_refund_reasons, fn {_label, value} -> value == reason end),
      do: {:ok, reason},
      else: {:error, "Select one of the available refund reasons."}
  end

  defp requested_refund_reason(_processor, _reason), do: {:ok, nil}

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
        {:error, @refund_amount_balance}

      {amount, ""} when amount <= 0 ->
        {:error, @refund_amount_positive}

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

  defp dismiss_refund_verification(socket) do
    if socket.assigns.step_up_pending and socket.assigns.refund_form_values[:confirmed?] do
      socket |> dismiss_step_up_if_pending() |> assign(:pending_refund, nil)
    else
      dismiss_step_up_if_pending(socket)
    end
  end

  defp prepare_refund(params, socket, confirm?) do
    params = Map.put(params, :confirmed?, confirm?)

    cond do
      refund_outcome_requires_reconciliation?(socket) ->
        {:noreply, require_refund_outcome_review(socket)}

      socket.assigns.step_up_pending or (confirm? and not socket.assigns.refund_drawer_open?) ->
        {:noreply, socket}

      true ->
        socket = ensure_timeline_events(socket)

        case build_refund_action(
               params,
               socket.assigns.charge,
               socket.assigns.refunds,
               socket.assigns.timeline_events
             ) do
          {:ok, action} ->
            socket =
              assign(socket,
                refund_drawer_open?: true,
                refund_form_values: params,
                refund_form_error: nil,
                pending_refund: action
              )

            if confirm?, do: confirm_refund(socket), else: {:noreply, socket}

          {:error, reason} when socket.assigns.refund_drawer_open? ->
            {:noreply, assign(socket, refund_form_values: params, refund_form_error: reason)}

          {:error, reason} ->
            {:noreply, push_flash(socket, :error, reason)}
        end
    end
  end

  defp confirm_refund(socket) do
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
    <Detail.summary_card title="Payment" class="ax-payment-overview" actions_label="Payment actions" data-role="payment-overview">
      <:status>
        <StatusBadge.status_badge status={status_badge(@charge.status)} label={humanize(@charge.status)} />
      </:status>

      <:facts>
        <p class="ax-payment-overview-id">
          <span>ID</span>
          <%= if @charge.processor_id not in [nil, ""] do %>
            <%= id_badge_value(@charge.processor_id, "charge-provider-id#{@id_suffix}", "Copy payment ID", "payment ID") %>
          <% else %>
            <span class="ax-payment-overview-id-missing">Not recorded</span>
          <% end %>
        </p>

        <div class="ax-payment-overview-facts">
          <div class="ax-payment-totals">
            <dl>
              <div>
                <dt>Amount</dt>
                <dd class="ax-payment-overview-amount">
                  <%= money_text(@charge.amount_cents, @charge.currency) %><span :if={@charge.currency} class="ax-payment-overview-currency"> (<%= String.upcase(@charge.currency) %>)</span>
                </dd>
              </div>
            </dl>
            <.payment_fees charge={@charge} />
          </div>
          <dl class="ax-payment-context">
            <div>
              <dt>Customer</dt>
              <dd>
                <.link :if={@customer_link} class="ax-link" href={@customer_link.href}><%= customer_label(@customer) %></.link>
                <span :if={!@customer_link}><%= customer_label(@customer) %></span>
              </dd>
            </div>
            <div :if={@invoice || invoice_reference(@charge)}>
              <dt>Invoice</dt>
              <dd>
                <.link :if={@invoice} class="ax-link" href={@invoice.href}><%= @invoice.value %></.link>
                <span :if={!@invoice}><%= invoice_reference(@charge) %></span>
              </dd>
            </div>
            <div :if={@charge.inserted_at} class="ax-payment-recorded-at">
              <dt>Payment recorded</dt>
              <dd><Timestamp.timestamp id={"payment-overview-recorded#{@id_suffix}"} value={@charge.inserted_at} show_zone={false} /></dd>
            </div>
          </dl>
        </div>
      </:facts>

      <:actions :if={@action != []}>
        <%= render_slot(@action) %>
      </:actions>
    </Detail.summary_card>
    """
  end

  attr(:outcome, :map, required: true)
  attr(:id_suffix, :string, required: true)
  attr(:preview?, :boolean, required: true)
  attr(:activity_href, :string, required: true)

  defp refund_feedback(assigns) do
    amount =
      money_text(assigns.outcome.requested_amount_minor, assigns.outcome.requested_currency)

    {kind, message} =
      case assigns.outcome.kind do
        :created ->
          {:success, "#{amount} refund succeeded."}

        :pending ->
          {:info, "The payment processor is still processing the #{amount} refund."}

        :declined ->
          {:error, "The payment processor declined the #{amount} refund."}

        :unconfirmed ->
          {:warning,
           "We couldn’t confirm whether the payment processor accepted the #{amount} refund."}
      end

    assigns =
      assign(assigns,
        kind: kind,
        message: message,
        recorded?: assigns.outcome.kind in [:created, :pending]
      )

    ~H"""
    <FlashGroup.notice
      id={"refund-feedback#{@id_suffix}"}
      kind={@kind}
      message={@message}
      data-role="refund-feedback"
      tabindex={if !@preview?, do: "-1"}
      phx-mounted={if !@preview?, do: Phoenix.LiveView.JS.focus()}
    >
      <:actions>
        <a :if={@recorded?} class="ax-link" href={"#charge-refunds#{@id_suffix}"}>View refunds</a>
        <a :if={!@recorded?} class="ax-link" href={@activity_href}>View payment activity</a>
      </:actions>
    </FlashGroup.notice>
    """
  end

  attr(:charge, :map, required: true)
  attr(:customer, :map, required: true)
  attr(:refunds, :list, required: true)
  attr(:refund_outcome, :map, default: nil)
  attr(:activity_href, :string, default: nil)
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

    refunds =
      Enum.sort_by(
        assigns.refunds,
        fn refund ->
          {if(refund.inserted_at,
             do: DateTime.to_unix(refund.inserted_at, :microsecond),
             else: 0
           ), refund.id}
        end,
        :desc
      )

    new_refund_id = assigns.refund_outcome[:refund_id]

    assigns =
      assign(assigns,
        unavailable_copy: unavailable_copy,
        refunds: refunds,
        new_refund_id: new_refund_id,
        show_outcome_note?:
          assigns.refund_outcome && !Enum.any?(refunds, &(&1.id == new_refund_id))
      )

    ~H"""
    <section id={"charge-refunds#{@id_suffix}"} class="ax-payment-refunds ax-stack-sm" data-ax-drill-section="refunds" aria-label="Refunds" tabindex="-1">
      <h2 class="ax-detail-section-title">Refunds</h2>
      <div class="ax-stack-sm">
        <.refund_outcome_note :if={@show_outcome_note?} outcome={@refund_outcome} activity_href={@activity_href} />
        <p :if={@unavailable_copy} class="ax-body ax-measure" data-role="refund-unavailable">
          <%= @unavailable_copy %>
        </p>
        <div :if={@charge.processor == "braintree"} class="ax-stack-sm">
          <p class="ax-body ax-measure"><%= Copy.charge_refund_braintree_eligibility_info() %></p>
          <p class="ax-body ax-measure"><%= Copy.charge_refund_not_final_truth_warning() %></p>
        </div>
        <ul :if={@refunds != []} class="ax-payment-refund-list" role="list">
          <li
            :for={refund <- @refunds}
            class="ax-payment-refund"
            id={"payment-refund#{@id_suffix}-#{refund.id}"}
            data-refund-status={refund.status}
            data-new-refund={refund.id == @new_refund_id}
            data-role={if refund.id == @new_refund_id, do: "refund-outcome"}
            data-status={if refund.id == @new_refund_id, do: refund.status}
          >
            <% fees = refund_history_fees(refund) %>
            <% reference = refund_history_reference(refund, @id_suffix) %>
            <div class="ax-payment-refund-summary">
              <p :if={refund.id == @new_refund_id} class="ax-payment-refund-new-label">Just submitted</p>
              <div class="ax-payment-refund-amount">
                <MoneyFormatter.money_formatter amount_minor={refund.amount_minor} currency={refund.currency} customer={@customer} />
                <StatusBadge.status_badge status={status_badge(to_string(refund.status))} label={humanize(refund.status)} />
              </div>
              <% reason = refund_reason_label(refund.reason) %>
              <p :if={reason} class="ax-payment-refund-reason"><%= reason %></p>
              <.refund_outcome_note
                :if={refund.id == @new_refund_id and @refund_outcome.kind == :unconfirmed}
                outcome={@refund_outcome}
                activity_href={@activity_href}
                inline?
              />
            </div>
            <div class="ax-payment-refund-details">
              <p class="ax-payment-refund-id">
                <span><%= reference.label %></span>
                <%= reference.value %>
              </p>
              <Detail.detail_field_list :if={fees != []} class="ax-payment-refund-fees" fields={fees} />
            </div>
          </li>
        </ul>
        <p :if={@refunds == [] and is_nil(@unavailable_copy)} class="ax-body">No refunds recorded.</p>
      </div>
    </section>
    """
  end

  attr(:outcome, :map, required: true)
  attr(:activity_href, :string, default: nil)
  attr(:inline?, :boolean, default: false)

  defp refund_outcome_note(assigns) do
    {tone, label} = refund_outcome_status(assigns.outcome.kind)
    assigns = assign(assigns, tone: tone, label: label)

    ~H"""
    <div class="ax-stack-sm" role="status" data-role={if !@inline?, do: "refund-outcome"} data-status={@outcome.status}>
      <StatusBadge.status_badge :if={!@inline?} status={@outcome.status} tone={@tone} label={@label} />
      <p class="ax-body ax-measure" data-role="refund-outcome-message">
        <%= money_text(@outcome.requested_amount_minor, @outcome.requested_currency) %> refund.
        <%= refund_outcome_message(@outcome.kind) %>
        <a :if={@activity_href && @outcome.kind in [:declined, :unconfirmed]} class="ax-link" href={@activity_href}>View payment activity</a>
      </p>
    </div>
    """
  end

  defp refund_reason_label(nil), do: nil

  defp refund_reason_label(reason) do
    case String.trim(reason) do
      "" -> nil
      "requested_by_customer" -> "Requested by customer"
      "duplicate" -> "Duplicate payment"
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
          label: "Processing fee not returned",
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
              variant={:compact}
              label="Payment activity"
              empty_label="No activity has been recorded for this payment."
              items={timeline_items(@events, @refunds, @customer)}
              id_suffix={@id_suffix}
              show_zone={false}
            />
          <% true -> %>
            <p class="ax-body" role="status" aria-live="polite">Loading payment activity…</p>
        <% end %>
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
    <div :if={@fields != []} class="ax-payment-fees" role="group" aria-label="Fee breakdown" data-ax-drill-section="fee-breakdown">
      <Detail.detail_field_list fields={@fields} />
    </div>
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
      refund_id: refund.id,
      requested_amount_minor: action.amount_minor,
      requested_currency: action.currency
    }
  end

  defp refund_outcome(nil, action, kind) when kind in [:declined, :unconfirmed] do
    %{
      kind: kind,
      status: kind,
      requested_amount_minor: action.amount_minor,
      requested_currency: action.currency
    }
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
          id: refund.id,
          type: "refund.created",
          inserted_at: refund.inserted_at,
          data: %{"amount_minor" => refund.amount_minor, "currency" => refund.currency}
        }
      end)

    locale = customer && Map.get(customer, :preferred_locale)

    (events ++ refund_records)
    |> Enum.sort_by(& &1.inserted_at, {:desc, DateTime})
    |> Enum.map(fn event ->
      presentation = AccrueAdmin.EventPresentation.for(event.type)

      %{
        id: event.id,
        title: presentation.label,
        at: event.inserted_at,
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

  defp refund_review_fields(action, charge, customer, prefix, dispatching?) do
    full_refund? = action.amount_minor == action.reviewed_refundable_minor

    available_amount =
      unless dispatching? or full_refund? do
        %{
          label: "Available to refund",
          value: qualified_money_text(action.reviewed_refundable_minor, action.currency)
        }
      end

    target = [
      %{label: "Customer", value: customer_label(customer)},
      refund_id_field("Payment ID", charge.processor_id || charge.id, prefix, "payment"),
      if(charge.status == "settling", do: %{label: "Payment status", value: "Settling"})
    ]

    %{
      target: Enum.reject(target, &is_nil/1),
      amount:
        Enum.reject(
          [
            %{
              label: if(full_refund?, do: "Full available refund", else: "Requested refund"),
              value: refund_review_amount(action.amount_minor, action.currency)
            },
            available_amount,
            if(charge.processor == "stripe" && action.reason,
              do: %{label: "Reason", value: refund_reason_label(action.reason)}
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

  defp admin_path(admin, suffix), do: (admin["mount_path"] || "/billing") <> suffix

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end
end
