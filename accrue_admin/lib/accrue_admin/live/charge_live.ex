defmodule AccrueAdmin.Live.ChargeLive do
  @moduledoc false

  use Phoenix.LiveView

  alias Accrue.{Actor, Auth, Billing, Events, Money}
  alias Accrue.Billing.Refund

  alias AccrueAdmin.Components.{
    AppShell,
    Breadcrumbs,
    Detail,
    DetailDrawer,
    FlashGroup,
    IdBadge,
    JsonViewer,
    MoneyFormatter,
    RelatedResources,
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

  def handle_event("load_activity", _params, socket) do
    if socket.assigns.timeline_events_loaded? or socket.assigns.timeline_events_loading? do
      {:noreply, socket}
    else
      charge_id = socket.assigns.charge.id
      request_ref = make_ref()

      {:noreply,
       socket
       |> assign(:timeline_events_loading?, true)
       |> assign(:timeline_events_error?, false)
       |> assign(:timeline_events_loading_id, {charge_id, request_ref})
       |> start_async(:load_activity, fn ->
         {charge_id, request_ref, timeline_events(charge_id)}
       end)}
    end
  end

  def handle_event("load_raw_json", _params, socket) do
    if socket.assigns.raw_json_loaded? or socket.assigns.raw_json_loading? do
      {:noreply, socket}
    else
      charge = socket.assigns.charge
      refunds = socket.assigns.refunds
      request_ref = make_ref()

      {:noreply,
       socket
       |> assign(:raw_json_loading?, true)
       |> assign(:raw_json_error?, false)
       |> assign(:raw_json_loading_id, {charge.id, request_ref})
       |> start_async(:load_raw_json, fn ->
         {charge.id, request_ref, raw_payload(charge, refunds)}
       end)}
    end
  end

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
                 Copy.charge_refund_step_up_message(action.charge_identity)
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
  attr(:current_admin, :any, default: nil)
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

  def payment_page(assigns) do
    assigns =
      assigns
      |> assign_new(:storybook_static_preview?, fn -> false end)
      |> assign_new(:step_up_pending, fn -> false end)
      |> assign_new(:step_up_challenge, fn -> nil end)
      |> assign_new(:step_up_error, fn -> nil end)
      |> assign_new(:refund_outcome, fn -> nil end)
      |> assign_new(:refund_dispatching?, fn -> false end)
      |> assign(:breakdown, fee_breakdown(assigns.charge))

    ~H"""
    <AppShell.app_shell
      brand={@brand}
      current_path={@current_path}
      global_search_id={assigns[:storybook_global_search_id] || "global-search"}
      mount_path={@admin_mount_path}
      page_title={@page_title}
      theme={@theme}
      current_owner_scope={assigns[:current_owner_scope]}
      active_organization_name={@active_organization_name}
    >
      <section
        class="ax-page"
        phx-window-keydown={if @storybook_static_preview?, do: nil, else: "step_up_escape"}
        phx-key={if @storybook_static_preview?, do: nil, else: "escape"}
      >
        <Breadcrumbs.breadcrumbs
          group="Billing"
          items={[
            %{
              label: "Payments",
              href: ScopedPath.build(@admin_mount_path, "/payments", @current_owner_scope)
            },
            %{label: @charge.processor_id || @charge.id}
          ]}
        />
        <p class="ax-detail-back-link">
          <a class="ax-link" href={@return_path}><%= @return_label %></a>
        </p>

        <Detail.summary_card eyebrow="Payment detail" title={@charge.processor_id || @charge.id}>
          <:status><StatusBadge.status_badge status={status_badge(@charge.status)} label={humanize(@charge.status)} /></:status>
          <:facts>
            <span><strong>Charge amount</strong> <%= money_text(@charge.amount_cents, @charge.currency) %></span>
            <span><strong>Billed customer</strong> <%= customer_label(@customer) %></span>
          </:facts>
        </Detail.summary_card>

        <Detail.summary_list rows={summary_rows(@charge, @customer, @breakdown, @current_owner_scope)} />

        <FlashGroup.flash_group :if={is_nil(@refund_outcome)} flashes={@flashes} />

        <section class="ax-stack-xl" aria-label="Charge details">
          <details class="ax-detail-section" data-ax-drill-section="fee-breakdown" open>
            <summary class="ax-detail-section-head">
              <span class="ax-detail-section-title">Fee breakdown</span>
            </summary>
            <Detail.detail_field_list fields={fee_breakdown_fields(@charge, @customer, @breakdown)} />
          </details>

          <details class="ax-detail-section" data-ax-drill-section="refunds" open>
            <summary class="ax-detail-section-head">
              <span class="ax-detail-section-title">Refunds</span>
            </summary>

            <div class="ax-stack-md">
              <p
                :if={is_integer(refundable_minor(@charge, @refunds)) and refundable_minor(@charge, @refunds) == 0}
                class="ax-body ax-measure"
                data-role="refund-unavailable"
              >
                No refundable balance is available for this payment.
              </p>
              <p
                :if={
                  refund_eligible?(@charge, @refunds) and
                    (not @storybook_static_preview? or
                       (is_integer(refundable_minor(@charge, @refunds)) and
                          refundable_minor(@charge, @refunds) > 0))
                }
                class="ax-body ax-measure"
              >
                Leave the amount blank to refund the remaining refundable balance.
              </p>
              <div :if={@charge.processor == "braintree"} class="ax-stack-sm">
                <p class="ax-body ax-measure"><%= Copy.charge_refund_braintree_eligibility_info() %></p>
                <p class="ax-body ax-measure"><%= Copy.charge_refund_not_final_truth_warning() %></p>
              </div>

              <div :for={refund <- @refunds} class="ax-list-row">
                <div>
                  <p class="ax-label"><%= refund.processor_id || refund.stripe_id || refund.id %></p>
                  <p class="ax-body">
                    <%= humanize(refund.status) %>
                    <span :if={refund.reason}> · <%= refund.reason %></span>
                  </p>
                </div>
                <div class="ax-stack-sm">
                  <MoneyFormatter.money_formatter amount_minor={refund.amount_minor} currency={refund.currency} customer={@customer} />
                  <p class="ax-body">
                    fee refunded
                    <%= money_text(refund.stripe_fee_refunded_amount_minor, refund.currency) %>
                    · merchant loss
                    <%= money_text(refund.merchant_loss_amount_minor, refund.currency) %>
                  </p>
                </div>
              </div>

              <p :if={@refunds == []} class="ax-body"><%= charge_refunds_empty_copy() %></p>
            </div>
          </details>
        </section>

        <div data-ax-related-resources>
          <RelatedResources.related_resources items={@related_items} />
        </div>

        <details class="ax-detail-section" data-ax-drill-section="related-references">
          <summary class="ax-detail-section-head">
            <span class="ax-detail-section-title">Related billing references</span>
          </summary>
          <Detail.detail_field_list fields={related_reference_fields(@charge)} />
        </details>

        <details
          :if={@charge.processor != "braintree"}
          class="ax-detail-section"
          data-ax-drill-section="stored-provider-evidence"
        >
          <summary class="ax-detail-section-head">
            <span class="ax-detail-section-title">Stored provider evidence</span>
          </summary>
          <Detail.detail_field_list fields={provider_evidence_fields(@charge)} />
        </details>

        <details
          class="ax-detail-section"
          id="charge-activity"
          data-ax-lazy-activity
          aria-busy={if(@timeline_events_loading?, do: "true", else: "false")}
          phx-click={if @storybook_static_preview?, do: nil, else: "load_activity"}
          open={
            @timeline_events_loaded? || @timeline_events_loading? || @timeline_events_error? ||
              (@storybook_static_preview? and not is_nil(@refund_outcome))
          }
        >
          <summary class="ax-detail-section-head">
            <span class="ax-detail-section-title">Activity</span>
          </summary>
          <%= if @timeline_events_loaded? do %>
            <Timeline.timeline
              label="Charge events"
              empty_label="No charge-scoped events yet"
              items={timeline_items(@timeline_events)}
            />
          <% else %>
            <p :if={@timeline_events_loading?} class="ax-body" role="status" aria-live="polite">Loading charge activity…</p>
            <p
              :if={
                @storybook_static_preview? and @charge.processor != "braintree" and
                  @charge.last_stripe_event_id == nil
              }
              class="ax-body"
            >
              No provider event was stored for this payment in this static sample.
            </p>
            <p
              :if={@storybook_static_preview? and @charge.processor == "braintree"}
              class="ax-body"
            >
              Braintree activity is not loaded in this static sample.
            </p>
            <p
              :if={
                @storybook_static_preview? and @charge.processor != "braintree" and
                  @charge.last_stripe_event_id != nil
              }
              class="ax-body"
            >
              Charge activity is not loaded in this static sample.
            </p>
            <p :if={!@storybook_static_preview? && !@timeline_events_loading? && !@timeline_events_error?} class="ax-body">Open this section to load charge activity.</p>
            <p :if={@timeline_events_error?} class="ax-body" role="alert">Charge activity could not be loaded. Open the section to try again.</p>
          <% end %>
        </details>

        <details
          class="ax-detail-section"
          data-ax-lazy-json
          aria-busy={if(@raw_json_loading?, do: "true", else: "false")}
          phx-click={if @storybook_static_preview?, do: nil, else: "load_raw_json"}
          open={@raw_json_loaded? || @raw_json_loading? || @raw_json_error?}
        >
          <summary class="ax-detail-section-head">
            <span class="ax-detail-section-title">Raw JSON</span>
          </summary>
          <%= if @raw_json_loaded? do %>
            <JsonViewer.json_viewer id="charge-data" label="Charge payload" payload={@raw_json_payload} />
          <% else %>
            <p :if={@raw_json_loading?} class="ax-body" role="status" aria-live="polite">Loading charge payload…</p>
            <p
              :if={@storybook_static_preview? and @charge.data == %{}}
              class="ax-body"
            >
              No provider payload was stored for this payment in this static sample.
            </p>
            <p
              :if={@storybook_static_preview? and @charge.data != %{}}
              class="ax-body"
            >
              Stored provider payload is not loaded in this static sample.
            </p>
            <p :if={!@storybook_static_preview? && !@raw_json_loading? && !@raw_json_error?} class="ax-body">Open this section to load the escaped charge payload.</p>
            <p :if={@raw_json_error?} class="ax-body" role="alert">Charge payload could not be loaded. Open the section to try again.</p>
          <% end %>
        </details>

        <section
          :if={@refund_outcome}
          class="ax-card ax-refund-outcome"
          data-role="refund-outcome"
          data-status={@refund_outcome.status}
          data-kind={@refund_outcome.kind}
        >
          <h2 class="ax-heading"><%= refund_outcome_heading(@refund_outcome.kind) %></h2>
          <FlashGroup.flash_group flashes={@flashes} />
          <Detail.summary_list
            rows={refund_outcome_rows(@refund_outcome, @customer, @current_owner_scope)}
          />
          <p :if={not @storybook_static_preview?} class="ax-body">
            <a class="ax-link" href="#charge-activity" phx-click="load_activity">View payment activity</a>
          </p>
          <p :if={@storybook_static_preview?} class="ax-body">
            This static sample does not load provider events.
            <a class="ax-link" href="#charge-activity">View payment activity</a>
            to review the available evidence.
          </p>
        </section>

        <section :if={refund_action_available?(@charge, @refunds, @refund_outcome)} class="ax-card ax-detail-action-band" data-ax-action-band>
          <header class="ax-page-header">
            <div>
              <h2 class="ax-heading">Refund payment</h2>
              <p class="ax-body ax-measure">
                Review the refundable amount before submitting a refund.
              </p>
            </div>
            <div class="ax-page-actions">
              <button
                :if={refund_action_available?(@charge, @refunds, @refund_outcome) and not @storybook_static_preview?}
                type="button"
                class="ax-button ax-button-primary"
                phx-click="open_refund_drawer"
                data-ax-primary-action
                aria-label={Copy.action_hidden_context("Refund", resource: "charge", object: @charge.processor_id || @charge.id)}
              >
                Refund charge
              </button>
              <p
                :if={@storybook_static_preview? and is_integer(refundable_minor(@charge, @refunds)) and refundable_minor(@charge, @refunds) > 0}
                class="ax-body"
                data-role="storybook-static-refund-action"
              >
                This static sample shows refund eligibility; it does not submit a refund.
              </p>
            </div>
          </header>
        </section>

        <div
          :if={
            @storybook_static_preview? and not is_nil(@pending_refund) and
              refund_eligible?(@charge, @refunds)
          }
          class="ax-refund-confirm-review"
          data-role="storybook-static-refund-review"
        >
          <p class="ax-label">Static sample · refund review</p>
          <.refund_confirm_panel
            pending_refund={@pending_refund}
            charge={@charge}
            customer={@customer}
            current_admin={@current_admin}
            current_owner_scope={@current_owner_scope}
            dispatching?={@refund_dispatching?}
          />
        </div>

        <section
          :if={@storybook_static_preview? and @step_up_pending}
          class="ax-card"
          data-role="storybook-static-step-up"
        >
          <h2 class="ax-heading"><%= Copy.step_up_title() %></h2>
          <p class="ax-body ax-measure">
            <%= get_in(@step_up_challenge || %{}, [:message]) || Copy.step_up_default_challenge_message() %>
          </p>
          <p class="ax-body ax-measure">
            This static sample shows the verification boundary; verification is only available on a mounted payment.
          </p>
        </section>

        <DetailDrawer.detail_drawer
          :if={not @storybook_static_preview?}
          id="charge-refund-drawer"
          open={refund_drawer_open?(@refund_drawer_open?, @pending_refund)}
          title={refund_drawer_title(@pending_refund)}
          subtitle="Review the refund request before confirming it."
          close_event="cancel_pending_refund"
        >
          <%= if @pending_refund do %>
            <.refund_confirm_panel
              pending_refund={@pending_refund}
              charge={@charge}
              customer={@customer}
              current_admin={@current_admin}
              current_owner_scope={@current_owner_scope}
              dispatching?={@refund_dispatching?}
            />
          <% else %>
            <.refund_form
              charge={@charge}
              events={@timeline_events}
              refundable_minor={refundable_minor(@charge, @refunds)}
            />
          <% end %>

          <:footer>
            <button
              :if={@pending_refund}
              id="charge-refund-confirm"
              phx-click="confirm_refund"
              class="ax-button ax-button-primary"
              data-role="confirm-refund"
              data-ax-action-drawer-confirm
              disabled={@step_up_pending or @refund_dispatching?}
              phx-disable-with="Submitting refund..."
            >
              <%= if @refund_dispatching?, do: "Submitting refund…", else: "Confirm refund" %>
            </button>
            <button phx-click="cancel_pending_refund" class="ax-button ax-button-ghost">Back to payment</button>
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
                current_admin={@current_admin}
                current_owner_scope={@current_owner_scope}
                dispatching?={@refund_dispatching?}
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
        />

        <div :if={not @storybook_static_preview? and @step_up_pending} hidden aria-hidden="true" data-role="step-up-test-mirror">
          <p><%= Copy.step_up_title() %></p>
          <form phx-submit="step_up_submit">
            <input type="text" name="code" value="" />
            <button type="submit" data-role="step-up-submit"><%= Copy.step_up_submit_label() %></button>
          </form>
        </div>
      </section>
    </AppShell.app_shell>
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

  attr(:pending_refund, :map, required: true)
  attr(:charge, :map, required: true)
  attr(:customer, :map, required: true)
  attr(:current_admin, :any, default: nil)
  attr(:current_owner_scope, :any, default: nil)
  attr(:dispatching?, :boolean, default: false)

  defp refund_confirm_panel(assigns) do
    assigns =
      assign(
        assigns,
        :review_fields,
        refund_review_fields(
          assigns.pending_refund,
          assigns.charge,
          assigns.customer,
          assigns.current_admin,
          assigns.current_owner_scope
        )
      )

    ~H"""
    <section class="ax-refund-confirm-panel" data-role="confirm-panel">
      <h3 class="ax-refund-confirm-panel__title">Review refund</h3>
      <p class="ax-body ax-measure ax-refund-confirm-panel__summary"><%= refund_copy(@pending_refund, @charge) %></p>
      <p
        :if={@dispatching?}
        class="ax-body"
        role="status"
        aria-live="polite"
        data-role="refund-dispatch-status"
      >
        <%= Copy.charge_refund_dispatching_info(@pending_refund.charge_identity) %>
      </p>
      <section
        class="ax-refund-confirm-panel__group"
        role="group"
        aria-label="Payment target"
        data-role="refund-target"
      >
        <h4 class="ax-refund-confirm-panel__group-title">Payment target</h4>
        <Detail.detail_field_list fields={@review_fields.target} />
      </section>
      <section
        class="ax-refund-confirm-panel__group"
        role="group"
        aria-label="Refund amount"
        data-role="refund-amount"
      >
        <h4 class="ax-refund-confirm-panel__group-title">Refund amount</h4>
        <Detail.detail_field_list fields={@review_fields.amount} />
      </section>
      <p class="ax-body ax-measure ax-refund-confirm-panel__caveat" data-role="refund-settlement-caveat">
        This creates a refund request in Accrue. Provider acceptance or a new refund record does not confirm settlement; check charge activity for the observed result.
      </p>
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
            |> push_flash(
              refund_outcome_flash_kind(result_kind),
              refund_outcome_message(result_kind)
            )

          {:error, %Accrue.CardError{}} ->
            socket
            |> assign(:refund_outcome, refund_outcome(nil, action, :declined))
            |> push_flash(:error, refund_outcome_message(:declined))

          {:error, _reason} ->
            socket
            |> assign(:refund_outcome, refund_outcome(nil, action, :unconfirmed))
            |> push_flash(:warning, refund_outcome_message(:unconfirmed))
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
        assign_charge(socket, charge)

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

  defp summary_rows(charge, customer, _breakdown, scope) do
    [
      %{label: Copy.charge_scope_label(), value: charge_scope_summary(scope)},
      %{label: "Billed customer", value: customer_label(customer)},
      %{label: "Billed owner", value: charge_owner_summary(customer, scope)},
      %{
        label: "Billed owner record ID",
        value:
          id_badge_value(
            customer.owner_id,
            "charge-owner-id",
            "Copy billed owner record ID",
            "billed owner record ID"
          )
      },
      %{
        label: "Charge record ID",
        value:
          id_badge_value(
            charge.id,
            "charge-record-id",
            "Copy charge record ID",
            "charge record ID"
          )
      },
      %{
        label: Copy.charge_provider_id_label(),
        value:
          id_badge_value(
            charge.processor_id,
            "charge-provider-id",
            "Copy provider charge ID",
            "provider charge ID"
          )
      },
      %{label: "Provider", value: charge.processor || unknown_evidence()},
      %{label: "Provider status", value: stored_charge_status(charge.status)},
      %{
        label: "Charge amount",
        value: qualified_money_text(charge.amount_cents, charge.currency)
      },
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
        value: processor_created(charge.data && charge.data["created"])
      },
      %{label: "Recorded in Accrue", value: recorded_timestamp(charge.inserted_at)}
    ]
  end

  defp related_reference_fields(charge) do
    [
      %{
        label: "Subscription context",
        value:
          id_badge_value(
            charge.subscription_id,
            "charge-subscription-id",
            "Copy subscription record ID",
            "subscription record ID"
          )
      },
      %{label: "Invoice context", value: invoice_context(charge)}
    ]
  end

  defp provider_evidence_fields(charge) do
    [
      %{
        label: "Stored provider event ID",
        value:
          id_badge_value(
            charge.last_stripe_event_id,
            "charge-provider-event-id",
            "Copy stored provider event ID",
            "stored provider event ID"
          )
      },
      %{
        label: "Stored provider event time",
        value: stored_provider_event_time(charge.last_stripe_event_ts)
      }
    ]
  end

  defp fee_breakdown_fields(charge, customer, breakdown) do
    charge_amount = %{
      label: "Charge amount",
      value: money_text(charge.amount_cents, charge.currency)
    }

    account_type = %{label: "Account type", value: charge_owner_summary(customer)}

    if charge.processor == "braintree" do
      [charge_amount, account_type]
    else
      [
        charge_amount,
        %{label: "Stripe fee", value: money_text(breakdown.stripe_fee_minor, charge.currency)},
        %{
          label: "Platform fee",
          value: platform_fee_summary(breakdown.platform_fee_minor, charge.currency)
        },
        %{label: "Net", value: money_text(breakdown.net_amount_minor, charge.currency)},
        account_type
      ]
    end
  end

  defp processor_created(%DateTime{} = value),
    do: timestamp_field(value, "payment-processor-created-at")

  defp processor_created(value) when is_integer(value) do
    case DateTime.from_unix(value) do
      {:ok, instant} -> timestamp_field(instant, "payment-processor-created-at")
      _ -> unknown_evidence()
    end
  end

  defp processor_created(value) when is_binary(value) do
    case DateTime.from_iso8601(value) do
      {:ok, instant, _} -> timestamp_field(instant, "payment-processor-created-at")
      _ -> unknown_evidence()
    end
  end

  defp processor_created(_value), do: unknown_evidence()

  defp stored_provider_event_time(%DateTime{} = value),
    do: timestamp_field(value, "payment-provider-event-at")

  defp stored_provider_event_time(_value), do: unknown_evidence()

  defp invoice_context(%{data: data}) when is_map(data) do
    invoice_id =
      case Map.get(data, "invoice") do
        value when is_binary(value) and value != "" -> value
        %{"id" => value} when is_binary(value) and value != "" -> value
        _ -> nil
      end

    id_badge_value(invoice_id, "charge-invoice-id", "Copy invoice ID", "invoice ID")
  end

  defp invoice_context(_charge), do: unknown_evidence()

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

  defp recorded_timestamp(value), do: timestamp_field(value, "payment-recorded-at")

  defp timestamp_field(value, id) do
    assigns = %{value: value, id: id}

    ~H"""
    <Timestamp.timestamp value={@value} id={@id} />
    """
  end

  defp charge_owner_summary(customer), do: charge_owner_summary(customer, nil)

  defp charge_owner_summary(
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
      "" -> "Organization"
      name -> name
    end
  end

  defp charge_owner_summary(%{owner_type: owner_type}, _owner_scope)
       when is_binary(owner_type) and owner_type != "" do
    owner_type
  end

  defp charge_owner_summary(_customer, _owner_scope), do: "Owner"

  defp refund_drawer_open?(open?, pending_refund), do: open? || not is_nil(pending_refund)

  defp refund_drawer_title(nil), do: "Confirm refund"
  defp refund_drawer_title(_pending_refund), do: "Confirm refund"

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

  defp refund_outcome_rows(outcome, customer, owner_scope) do
    [
      %{label: "Payment", value: outcome.payment_identity},
      %{label: "Payment record ID", value: outcome.payment_record_id},
      %{label: "Refund status", value: humanize(outcome.status)},
      %{
        label: "Requested amount",
        value: qualified_money_text(outcome.requested_amount_minor, outcome.requested_currency)
      },
      %{
        label: "Recorded refund amount",
        value: qualified_money_text(outcome.recorded_amount_minor, outcome.recorded_currency)
      },
      %{label: "Billed customer", value: customer_label(customer)},
      %{label: "Billed owner", value: charge_owner_summary(customer, owner_scope)},
      %{label: "Billed owner record ID", value: customer.owner_id || unknown_evidence()},
      %{label: Copy.charge_scope_label(), value: charge_scope_summary(owner_scope)}
    ]
  end

  defp refund_outcome_kind(:succeeded), do: :created
  defp refund_outcome_kind(:pending), do: :pending
  defp refund_outcome_kind(_status), do: :unconfirmed

  defp refund_outcome_heading(:created), do: Copy.charge_refund_created_heading()
  defp refund_outcome_heading(:pending), do: Copy.charge_refund_pending_heading()
  defp refund_outcome_heading(:declined), do: Copy.charge_refund_declined_heading()
  defp refund_outcome_heading(:unconfirmed), do: Copy.charge_refund_unconfirmed_heading()

  defp refund_outcome_message(:created), do: Copy.charge_refund_created_info()
  defp refund_outcome_message(:pending), do: Copy.charge_refund_pending_info()
  defp refund_outcome_message(:declined), do: Copy.charge_refund_declined_info()
  defp refund_outcome_message(:unconfirmed), do: Copy.charge_refund_unconfirmed_info()

  defp refund_outcome_flash_kind(kind) when kind in [:pending, :unconfirmed], do: :warning
  defp refund_outcome_flash_kind(:created), do: :success
  defp refund_outcome_flash_kind(_kind), do: :info

  defp fee_breakdown(charge) do
    stripe_fee = charge.stripe_fee_amount_minor
    platform_fee = get_platform_fee_minor(charge)

    net =
      if is_integer(charge.amount_cents) and is_integer(stripe_fee) and is_integer(platform_fee) do
        max(charge.amount_cents - stripe_fee - platform_fee, 0)
      end

    %{
      stripe_fee_minor: stripe_fee,
      platform_fee_minor: platform_fee,
      net_amount_minor: net
    }
  end

  defp get_platform_fee_minor(charge) do
    data = charge.data || %{}
    data["application_fee_amount"] || get_in(data, ["transfer_data", "amount"])
  end

  defp timeline_items(events) do
    Enum.map(events, fn event ->
      %{
        title: event.type,
        at: format_datetime(event.inserted_at),
        body: event.subject_type <> " " <> event.subject_id,
        status: event.actor_type,
        tone: tone(event),
        meta: "event ##{event.id}"
      }
    end)
  end

  defp tone(%{actor_type: "admin"}), do: :cobalt

  defp tone(%{type: type})
       when type in ["charge.refunded", "refund.created", "refund.fees_settled"] do
    :amber
  end

  defp tone(%{status: "succeeded"}), do: :moss
  defp tone(_event), do: :slate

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

  defp platform_fee_summary(nil, _currency), do: "Platform fee unavailable"

  defp platform_fee_summary(amount_minor, currency),
    do: money_text(amount_minor, currency) <> " platform fee"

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
          },
          %{
            icon: :payments,
            label: "Other payments for this customer",
            href:
              ScopedPath.build(mount_path, "/payments", scope, %{
                "customer_id" => customer.id,
                "return_to" => return_path
              })
          }
        ]
      else
        []
      end

    customer_items ++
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

  defp customer_label(customer),
    do: customer.name || customer.email || customer.processor_id || customer.id

  defp money_text(amount_minor, currency) when is_integer(amount_minor) do
    MoneyFormatter.format_money(amount_minor, currency)
  end

  defp money_text(_amount_minor, _currency), do: "Unavailable"

  defp refund_copy(action, charge) do
    amount = money_text(action.amount_minor, charge.currency)

    Copy.charge_refund_confirm_message(
      charge_id: action.charge_identity,
      amount: amount,
      audit_subject: "a refund ledger row",
      source_event_id: action.source_event_id
    )
  end

  defp refund_review_fields(action, charge, customer, current_admin, owner_scope) do
    %{
      target: [
        %{label: "Payment", value: charge.processor_id || charge.id},
        %{label: "Payment record ID", value: charge.id},
        %{label: Copy.charge_scope_label(), value: charge_scope_summary(owner_scope)},
        %{label: "Billed customer", value: customer_label(customer)},
        %{label: "Customer ID", value: customer.id},
        %{label: "Billed owner", value: charge_owner_summary(customer, owner_scope)},
        %{
          label: "Billed owner record ID",
          value: customer.owner_id || "Unavailable"
        },
        %{label: "Acting Admin", value: current_admin_summary(current_admin)},
        %{label: "Current payment state", value: humanize(charge.status)}
      ],
      amount: [
        %{label: "Refund amount", value: money_text(action.amount_minor, action.currency)},
        %{
          label: "Remaining refundable before this request",
          value: money_text(action.reviewed_refundable_minor, action.currency)
        },
        %{
          label: "Requested amount in minor units",
          value: Integer.to_string(action.amount_minor)
        },
        %{label: "Currency", value: String.upcase(action.currency)}
      ]
    }
  end

  defp current_admin_summary(nil), do: "Signed-in Admin"

  defp current_admin_summary(admin) do
    case Auth.actor_id(admin) do
      id when is_binary(id) and id != "" -> "Admin user #{id}"
      _ -> "Signed-in Admin"
    end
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

  defp charge_refunds_empty_copy do
    [
      Copy.resource_state_copy(:payments, :queue_empty).body,
      "No refunds have been issued for this charge yet."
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

    charge.processor in ["stripe", "braintree", "fake"] and
      charge.status in ["succeeded", "settling"] and
      is_integer(charge.amount_cents) and
      is_integer(remaining_minor) and remaining_minor > 0 and
      MoneyFormatter.format_money(charge.amount_cents, charge.currency) != "--"
  end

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
