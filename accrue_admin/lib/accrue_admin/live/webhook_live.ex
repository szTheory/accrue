defmodule AccrueAdmin.Live.WebhookLive do
  @moduledoc false

  use Phoenix.LiveView

  import Ecto.Query

  alias Accrue.{Auth, Events}
  alias Accrue.Events.Event
  alias Accrue.Repo
  alias Accrue.Webhook.WebhookEvent
  alias Accrue.Webhooks.DLQ

  alias AccrueAdmin.Components.{
    AppShell,
    Button,
    Breadcrumbs,
    Detail,
    DetailDrawer,
    EmptyState,
    FlashGroup,
    IdBadge,
    JsonViewer,
    StatusBadge,
    StepUpAuthModal,
    Timeline,
    Timestamp,
    WebhookEndpoint
  }

  alias AccrueAdmin.Copy
  alias AccrueAdmin.Queries.Webhooks
  alias AccrueAdmin.ScopedPath
  alias AccrueAdmin.StepUp

  @active_attempt_refresh_ms 2_000
  @waiting_attempt_refresh_ms 15_000

  @impl true
  def mount(%{"id" => webhook_id} = params, session, socket) do
    admin = Map.get(session, "accrue_admin", %{})

    return_destination =
      ScopedPath.return_destination(
        admin["mount_path"] || "/billing",
        Map.get(params, "return_to"),
        socket.assigns.current_owner_scope,
        nil,
        "/webhooks"
      )

    case fetch_webhook(webhook_id, socket.assigns.current_owner_scope) do
      :unavailable ->
        {:ok,
         socket
         |> assign_shell(admin)
         |> assign(:return_destination, return_destination)
         |> assign(:requested_webhook_id, webhook_id)
         |> assign(:webhook, nil)
         |> assign(:attempt_history, [])
         |> assign(:derived_events, [])
         |> assign(:flashes, [])
         |> assign_detail_state()
         |> assign(:detail_unavailable?, true)
         |> assign(:replay_state, :unavailable)}

      :not_found ->
        {:ok,
         socket
         |> put_flash(:error, Copy.Locked.owner_access_denied())
         |> redirect(
           to: scoped_admin_path(admin, socket.assigns.current_owner_scope, "/webhooks")
         )}

      {:ok, webhook, attempts, events} ->
        {:ok,
         socket
         |> assign_shell(admin)
         |> assign(:return_destination, return_destination)
         |> assign(:requested_webhook_id, webhook_id)
         |> assign(:flashes, [])
         |> assign_detail_state()
         |> assign_webhook(webhook, attempts, events)
         |> assign(:detail_unavailable?, false)}

      {:ambiguous, proof_context} ->
        {:ok,
         socket
         |> assign_shell(admin)
         |> assign(:return_destination, return_destination)
         |> assign(:requested_webhook_id, webhook_id)
         |> assign(:webhook, nil)
         |> assign(:attempt_history, [])
         |> assign(:derived_events, [])
         |> assign(:flashes, [])
         |> assign_detail_state()
         |> assign(:replay_state, {:ambiguous, proof_context})
         |> assign(:detail_unavailable?, false)}
    end
  end

  @impl true
  def handle_params(params, _uri, socket) do
    {:noreply,
     assign(
       socket,
       :return_destination,
       ScopedPath.return_destination(
         socket.assigns.admin_mount_path,
         Map.get(params, "return_to"),
         socket.assigns.current_owner_scope,
         nil,
         "/webhooks"
       )
     )}
  end

  def handle_event("retry_read", _params, socket) do
    case fetch_webhook(socket.assigns.requested_webhook_id, socket.assigns.current_owner_scope) do
      {:ok, webhook, attempts, events} ->
        {:noreply,
         socket
         |> assign(:flashes, Enum.reject(socket.assigns.flashes, &(&1.kind == :warning)))
         |> assign(:detail_unavailable?, false)
         |> assign_webhook(webhook, attempts, events)}

      :unavailable ->
        {:noreply,
         socket
         |> clear_webhook_evidence()
         |> assign(:detail_unavailable?, true)
         |> assign(:replay_state, :unavailable)}

      :not_found ->
        {:noreply,
         socket
         |> put_flash(:error, Copy.Locked.owner_access_denied())
         |> redirect(
           to:
             scoped_admin_path(
               %{"mount_path" => socket.assigns.admin_mount_path},
               socket.assigns.current_owner_scope,
               "/webhooks"
             )
         )}

      {:ambiguous, proof_context} ->
        {:noreply,
         socket
         |> clear_webhook_evidence()
         |> assign(:detail_unavailable?, false)
         |> assign(:replay_state, {:ambiguous, proof_context})}
    end
  end

  @impl true
  def handle_event("prepare_replay", _params, %{assigns: %{replay_state: :allowed}} = socket) do
    {:noreply,
     socket
     |> assign(:drawer_action_type, "replay")
     |> assign(:pending_replay, %{webhook_id: socket.assigns.webhook.id})}
  end

  def handle_event("prepare_replay", _params, socket) do
    {:noreply, push_flash(socket, :warning, Copy.Locked.replay_blocked())}
  end

  def handle_event("cancel_replay", _params, socket) do
    {:noreply, clear_replay_drawer(socket)}
  end

  def handle_event("confirm_replay", _params, %{assigns: %{webhook: webhook}} = socket) do
    case StepUp.require_fresh(socket, step_up_action(webhook), &execute_replay(&1, webhook.id)) do
      {:ok, socket} ->
        {:noreply, socket}

      {:challenge, socket} ->
        {:noreply, socket}

      {:error, _reason, socket} ->
        {:noreply,
         socket
         |> clear_replay_drawer()
         |> push_flash(:error, Copy.webhook_replay_step_up_unavailable())}
    end
  end

  def handle_event("step_up_submit", params, socket) do
    case StepUp.verify(socket, params) do
      {:ok, socket} -> {:noreply, socket}
      {:error, _reason, socket} -> {:noreply, socket}
    end
  end

  def handle_event("step_up_escape", _params, socket) do
    {:noreply, dismiss_step_up_if_pending(socket)}
  end

  def handle_event("step_up_dismiss", _params, socket) do
    {:noreply, dismiss_step_up_if_pending(socket)}
  end

  @impl true
  def handle_info(:refresh_webhook_activity, socket) do
    {:noreply,
     socket
     |> assign(:activity_refresh_timer, nil)
     |> refresh_webhook(socket.assigns.requested_webhook_id)}
  end

  @impl true
  def render(assigns) do
    assigns =
      assigns
      |> assign_new(:replay_preview?, fn -> false end)
      |> assign_new(:replay_verification_preview, fn -> nil end)

    assigns = assign(assigns, :payload, if(assigns.webhook, do: payload_for(assigns.webhook)))

    ~H"""
    <AppShell.app_shell
      brand={@brand}
      current_path={@current_path}
      mount_path={@admin_mount_path}
      page_title={@page_title}
      theme={@theme}
      current_owner_scope={assigns[:current_owner_scope]}
      active_organization_name={@active_organization_name}
    >
      <section class="ax-page" phx-window-keydown="step_up_escape" phx-key="escape">
        <.page_header {assigns} />

        <EmptyState.empty_state
          :if={@detail_unavailable?}
          icon={:exclamation_triangle}
          title="Webhook history unavailable"
          title_tag="h1"
          body="Try again to check this delivery’s current status and attempt history."
          class="ax-card ax-data-table-read-error"
          data-role="webhook-unavailable"
          role="alert"
        >
          <:actions>
            <button type="button" phx-click="retry_read" class="ax-button ax-button-secondary" data-role="retry-webhook-read">Retry read</button>
          </:actions>
        </EmptyState.empty_state>

        <EmptyState.empty_state
          :if={match?({:ambiguous, _}, @replay_state)}
          icon={:exclamation_triangle}
          title="Replay unavailable"
          title_tag="h1"
          body={ambiguous_replay_blocked()}
          class="ax-card"
          data-role="replay-blocked-copy"
        />

        <section :if={@webhook} class="ax-stack-sm" data-role="webhook-activity" aria-labelledby="webhook-activity-heading">
          <h2 id="webhook-activity-heading" class="ax-detail-section-title">Webhook activity</h2>
          <Timeline.timeline
            variant={:compact}
            label="Delivery history"
            empty_label="No activity has been recorded for this webhook."
            items={activity_items(@attempt_history, @derived_events, @admin_mount_path, @current_owner_scope)}
            show_zone={false}
          >
            <:details :let={item}>
              <.webhook_activity_evidence id={item.id <> "-evidence"} evidence={item.details} />
            </:details>
          </Timeline.timeline>
        </section>

        <section :if={@webhook} id="webhook-raw-payload" class="ax-detail-section ax-webhook-payload ax-stack-sm" aria-labelledby="webhook-payload-heading">
          <h2 id="webhook-payload-heading" class="ax-detail-section-title">Webhook payload</h2>
          <div id="webhook-payload-content">
            <JsonViewer.json_viewer
              :if={@payload != nil}
              id="webhook-payload"
              label="Webhook payload"
              show_heading={false}
              active_tab="raw"
              payload={@payload}
            />
            <p :if={@payload == nil} class="ax-body">No payload was recorded for this delivery.</p>
          </div>
        </section>

        <DetailDrawer.detail_drawer
          id="webhook-replay-drawer"
          class="ax-replay-drawer"
          open={drawer_open?(@drawer_action_type, @pending_replay)}
          preview_fragment={if @replay_preview?, do: "#webhook-confirmation"}
          preview_return={if @replay_preview?, do: "#webhook-review"}
          preview_staged={@replay_preview?}
          title={Copy.webhook_replay_drawer_title()}
          subtitle={Copy.webhook_replay_consequence()}
          close_event={if !@replay_preview?, do: "cancel_replay"}
          close_label="Cancel replay"
          show_close_button={false}
        >
          <.replay_drawer_form
            webhook={@webhook}
            current_owner_scope={@current_owner_scope}
            preview?={@replay_preview?}
            confirm_href={if @replay_preview?, do: "#webhook-verification"}
          />
        </DetailDrawer.detail_drawer>

        <div
          :if={!@replay_preview? && drawer_open?(@drawer_action_type, @pending_replay)}
          hidden
          aria-hidden="true"
          data-role="webhook-replay-drawer-test-mirror"
        >
          <section data-ax-overlay-panel data-presentation="drawer">
            <.replay_drawer_form
              webhook={@webhook}
              current_owner_scope={@current_owner_scope}
            />
          </section>
        </div>

        <StepUpAuthModal.step_up_auth_modal
          pending={@step_up_pending}
          challenge={@step_up_challenge}
          error={@step_up_error}
          preview={@replay_verification_preview}
        />

        <div :if={@step_up_pending && !@replay_verification_preview} hidden aria-hidden="true" data-role="step-up-test-mirror">
          <form phx-submit="step_up_submit">
            <input type="text" name="code" value="" />
            <button type="submit" data-role="step-up-submit"><%= Copy.step_up_submit_label() %></button>
          </form>
        </div>
      </section>
    </AppShell.app_shell>
    """
  end

  defp assign_shell(socket, admin) do
    socket
    |> assign(:page_title, "Webhook")
    |> assign(:brand, admin["brand"] || default_brand())
    |> assign(:theme, admin["theme"] || "system")
    |> assign(:csp_nonce, admin["csp_nonce"])
    |> assign(:brand_css_path, admin["brand_css_path"])
    |> assign(:assets_css_path, admin["assets_css_path"])
    |> assign(:assets_js_path, admin["assets_js_path"])
    |> assign(:admin_mount_path, admin["mount_path"] || "/billing")
    |> assign(
      :current_path,
      scoped_admin_path(admin, socket.assigns.current_owner_scope, "/webhooks")
    )
  end

  defp assign_detail_state(socket) do
    socket
    |> assign(:drawer_action_type, nil)
    |> assign(:pending_replay, nil)
    |> assign(:step_up_pending, false)
    |> assign(:step_up_action, nil)
    |> assign(:step_up_challenge, nil)
    |> assign(:step_up_error, nil)
    |> assign(:step_up_continuation, nil)
    |> assign(:detail_unavailable?, false)
  end

  defp assign_webhook(socket, webhook, attempts, events) do
    socket
    |> assign(:webhook, webhook)
    |> assign(
      :current_path,
      scoped_mount_path(
        socket.assigns.admin_mount_path,
        "/webhooks",
        socket.assigns.current_owner_scope,
        %{}
      )
    )
    |> assign(:attempt_history, attempts)
    |> assign(:derived_events, events)
    |> assign(:replay_state, replay_state_for(webhook))
    |> schedule_activity_refresh(attempts)
  end

  defp schedule_activity_refresh(socket, attempts) do
    if connected?(socket) and is_nil(socket.assigns[:activity_refresh_timer]) do
      delay =
        case List.last(attempts) do
          %{state: state} when state in ["available", "executing"] -> @active_attempt_refresh_ms
          %{state: state} when state in ["scheduled", "retryable"] -> @waiting_attempt_refresh_ms
          _terminal_or_missing -> nil
        end

      if delay do
        assign(
          socket,
          :activity_refresh_timer,
          Process.send_after(self(), :refresh_webhook_activity, delay)
        )
      else
        socket
      end
    else
      socket
    end
  end

  defp clear_webhook_evidence(socket) do
    socket
    |> assign(:webhook, nil)
    |> assign(:attempt_history, [])
    |> assign(:derived_events, [])
  end

  defp refresh_webhook(socket, webhook_id) do
    case fetch_webhook(webhook_id, socket.assigns.current_owner_scope) do
      {:ok, webhook, attempts, events} ->
        socket
        |> assign(:detail_unavailable?, false)
        |> assign_webhook(webhook, attempts, events)

      _unavailable_or_inaccessible ->
        socket
        |> dismiss_step_up_if_pending()
        |> clear_replay_drawer()
        |> clear_webhook_evidence()
        |> assign(:detail_unavailable?, true)
        |> assign(:replay_state, :unavailable)
    end
  end

  defp fetch_webhook(webhook_id, owner_scope) do
    try do
      if Application.get_env(:accrue_admin, :env) == :test and
           Application.get_env(:accrue_admin, :phase238_read_failure_fixture) == :webhook_detail do
        raise DBConnection.ConnectionError, message: "fixture database unavailable"
      end

      case read_webhook_detail(webhook_id, owner_scope) do
        {:ok, webhook} ->
          {:ok, webhook, attempt_history(webhook.id), derived_events(webhook.id)}

        result ->
          result
      end
    rescue
      _error in DBConnection.ConnectionError -> :unavailable
    end
  end

  defp read_webhook_detail(webhook_id, owner_scope) do
    if Mix.env() == :test do
      case Application.get_env(:accrue_admin, :webhook_detail_fun) do
        fun when is_function(fun, 2) -> fun.(webhook_id, owner_scope)
        _configured_fun -> Webhooks.detail(webhook_id, owner_scope)
      end
    else
      Webhooks.detail(webhook_id, owner_scope)
    end
  rescue
    _error in DBConnection.ConnectionError -> :unavailable
  end

  defp webhook_heading(webhook) do
    webhook.type
    |> String.replace([".", "_"], " ")
    |> String.capitalize()
  end

  defp processor_event_id_available?(%WebhookEvent{processor_event_id: value}),
    do: is_binary(value) and value != ""

  defp processor_event_copy_label(%WebhookEvent{processor: "stripe"}), do: "Stripe event ID"
  defp processor_event_copy_label(%WebhookEvent{processor: "braintree"}), do: "Braintree event ID"
  defp processor_event_copy_label(_webhook), do: "Processor event ID"

  defp webhook_breadcrumbs(assigns) do
    [
      %{label: "Webhooks", href: assigns.return_destination.path},
      %{label: webhook_breadcrumb_label(assigns.webhook, assigns[:requested_webhook_id])}
    ]
  end

  defp webhook_breadcrumb_label(nil, requested_id) when is_binary(requested_id),
    do: "Webhook #{requested_id}"

  defp webhook_breadcrumb_label(nil, _requested_id), do: "Webhook"

  defp webhook_breadcrumb_label(webhook, _requested_id) do
    id =
      if processor_event_id_available?(webhook), do: webhook.processor_event_id, else: webhook.id

    "Webhook #{id}"
  end

  defp replay_state_for(webhook) do
    if replayable?(webhook), do: :allowed, else: {:blocked, webhook.status}
  end

  defp replayable?(%WebhookEvent{status: status}), do: status in [:failed, :dead]
  defp replayable?(_webhook), do: false

  defp failure_summary(attempts) do
    case List.last(attempts) do
      %{errors: [_ | _] = errors} ->
        error_message(List.last(errors)) ||
          "A dispatch attempt failed. Check Webhook activity for details."

      _ ->
        nil
    end
  end

  defp owner_scope_label(%{mode: :organization, organization_slug: slug}) when is_binary(slug),
    do: "Organization #{slug}"

  defp owner_scope_label(%{mode: :organization}), do: "Active organization"
  defp owner_scope_label(_owner_scope), do: "Global admin"

  defp execute_replay(socket, webhook_id) do
    owner_scope = socket.assigns.current_owner_scope

    with {:ok, webhook} <- read_webhook_detail(webhook_id, owner_scope),
         true <- replayable?(webhook),
         {:ok, replayed} <- requeue_delivery(webhook.id, owner_scope) do
      socket
      |> record_single_replay(replayed)
      |> refresh_webhook(replayed.id)
      |> clear_replay_drawer()
      |> push_replay_outcome(owner_scope)
    else
      :not_found ->
        replay_blocked(socket)

      {:ambiguous, _proof_context} ->
        replay_blocked(socket)

      false ->
        replay_blocked(socket)

      {:error, :out_of_scope} ->
        replay_blocked(socket)

      :unavailable ->
        socket
        |> clear_replay_drawer()
        |> push_flash(
          :warning,
          "Replay was not queued because current delivery ownership could not be verified."
        )

      {:error, reason} ->
        _ = reason

        socket
        |> clear_replay_drawer()
        |> push_flash(
          :error,
          "Replay could not be queued. Confirm the delivery is still eligible and try again."
        )
    end
  end

  defp requeue_delivery(id, owner_scope) do
    authorize_fun = &Webhooks.owner_scope_allows_replay?(&1, owner_scope)

    if Mix.env() == :test do
      case Application.get_env(:accrue_admin, :webhook_requeue_fun) do
        fun when is_function(fun, 2) -> fun.(id, authorize_fun)
        _configured_fun -> DLQ.requeue(id, authorize_fun)
      end
    else
      DLQ.requeue(id, authorize_fun)
    end
  end

  defp replay_blocked(socket) do
    socket
    |> clear_replay_drawer()
    |> push_flash(:warning, Copy.Locked.replay_blocked())
  end

  defp clear_replay_drawer(socket) do
    socket
    |> assign(:drawer_action_type, nil)
    |> assign(:pending_replay, nil)
  end

  defp dismiss_step_up_if_pending(socket) do
    socket
    |> StepUp.dismiss_challenge()
    |> clear_replay_drawer()
  end

  defp drawer_open?("replay", %{webhook_id: _webhook_id}), do: true
  defp drawer_open?(_action_type, _pending_replay), do: false

  attr(:webhook, :map, required: true)
  attr(:current_owner_scope, :any, required: true)
  attr(:preview?, :boolean, default: false)
  attr(:confirm_href, :string, default: nil)

  defp replay_drawer_form(assigns) do
    ~H"""
    <section data-ax-action-drawer-form data-role="replay-confirm" class="ax-stack-md">
      <div class="ax-replay-context">
        <h3 class="ax-detail-section-title"><%= webhook_heading(@webhook) %></h3>
        <p class="ax-body-sm">
          <WebhookEndpoint.endpoint webhook={@webhook} />
        </p>
      </div>

      <dl class="ax-field-list ax-replay-target" data-role="webhook-replay-identifiers">
        <div class="ax-field">
          <dt class="ax-label" data-role="webhook-replay-processor-event-label">Processor event ID</dt>
          <dd class="ax-field-value" data-role="webhook-replay-processor-event-id"><code><%= @webhook.processor_event_id %></code></dd>
        </div>

        <div class="ax-field">
          <dt class="ax-label">Replay scope</dt>
          <dd class="ax-field-value" data-role="webhook-replay-scope"><%= owner_scope_label(@current_owner_scope) %></dd>
        </div>

        <div class="ax-field ax-col-span-full">
          <dt class="ax-label" data-role="webhook-replay-delivery-label">Webhook delivery ID</dt>
          <dd class="ax-field-value" data-role="webhook-replay-delivery-id"><code><%= @webhook.id %></code></dd>
        </div>
      </dl>

      <div class="ax-replay-controls">
        <p class="ax-body-sm">You may need to verify your identity.</p>
        <div class="ax-page-header-actions">
          <a :if={@confirm_href} href={@confirm_href} data-static-action="confirm-replay" class="ax-button ax-button-primary">
            Confirm replay
          </a>
          <button
            :if={!@confirm_href}
            type="button"
            phx-click={if !@preview?, do: "confirm_replay"}
            class="ax-button ax-button-primary"
            data-ax-action-drawer-confirm
            data-role="confirm-replay"
          >
            Confirm replay
          </button>
          <button type="button" phx-click={if !@preview?, do: "cancel_replay"} data-storybook-dialog-close={@preview?} autofocus={@preview?} class="ax-button ax-button-ghost">
            Cancel replay
          </button>
        </div>
      </div>
    </section>
    """
  end

  defp step_up_action(webhook) do
    %{
      type: "admin.webhook.replay",
      subject_type: "WebhookEvent",
      subject_id: webhook.id,
      caused_by_webhook_event_id: webhook.id
    }
  end

  defp ambiguous_replay_blocked, do: Copy.Locked.ambiguous_replay_blocked()

  defp push_replay_outcome(%{assigns: %{detail_unavailable?: true}} = socket, _owner_scope) do
    push_flash(
      socket,
      :warning,
      "Replay request accepted. Current processing status is unknown because delivery history could not be loaded. Retry read to check current status."
    )
  end

  defp push_replay_outcome(socket, _owner_scope) do
    notice = Copy.webhook_replay_queued_notice()
    assign(socket, :flashes, [notice | socket.assigns.flashes])
  end

  defp attempt_history(webhook_id) do
    from(job in Oban.Job,
      where:
        job.worker == "Accrue.Webhook.DispatchWorker" and
          fragment("?->>'webhook_event_id' = ?", job.args, ^webhook_id),
      order_by: [asc: job.inserted_at, asc: job.id]
    )
    |> Repo.all()
  end

  defp derived_events(webhook_id) do
    from(event in Event,
      where: event.caused_by_webhook_event_id == ^webhook_id,
      order_by: [asc: event.inserted_at, asc: event.id]
    )
    |> Repo.all()
  end

  defp record_single_replay(socket, webhook) do
    current_admin = socket.assigns.current_admin

    {:ok, _event} =
      Events.record(%{
        type: "admin.webhook.replay.completed",
        subject_type: "WebhookEvent",
        subject_id: webhook.id,
        actor_type: "admin",
        actor_id: Auth.actor_id(current_admin),
        caused_by_webhook_event_id: webhook.id,
        data: %{
          "processor_event_id" => webhook.processor_event_id,
          "status" => Atom.to_string(webhook.status)
        }
      })

    :ok =
      Auth.log_audit(current_admin, %{
        type: "admin.webhook.replay.completed",
        webhook_event_id: webhook.id,
        source: :accrue_admin
      })

    socket
  end

  defp activity_items(jobs, events, mount_path, owner_scope) do
    (Enum.map(jobs, &attempt_item/1) ++ derived_event_timeline(events, mount_path, owner_scope))
    |> Enum.sort_by(& &1.at, {:desc, DateTime})
  end

  defp attempt_item(job) do
    queued? = job.attempt in [0, nil] and job.state in ["available", "scheduled"]

    %{
      id: "webhook-attempt-#{job.id}",
      title:
        if(queued?,
          do: "Delivery queued",
          else: "Attempt #{job.attempt || 1} of #{job.max_attempts || 25}"
        ),
      at:
        job.discarded_at || job.completed_at || job.cancelled_at || job.attempted_at ||
          job.inserted_at,
      body: if(queued?, do: "Waiting to run", else: humanize(job.state || "available")),
      tone: attempt_tone(job.state),
      details_label: "Attempt details",
      details: attempt_details(job)
    }
  end

  defp attempt_details(job) do
    error = List.last(job.errors || [])

    %{
      label: "Attempt JSON",
      message: error_message(error),
      fields: [{"Queued", job.inserted_at}, {"Started", job.attempted_at}],
      json: %{
        attempt: job.attempt,
        max_attempts: job.max_attempts,
        state: job.state,
        queued_at: job.inserted_at,
        started_at: job.attempted_at,
        completed_at: job.completed_at,
        discarded_at: job.discarded_at,
        cancelled_at: job.cancelled_at,
        error: error
      }
    }
  end

  defp error_message(%{"error" => message}), do: error_message(message)
  defp error_message(%{error: message}), do: error_message(message)
  defp error_message(message) when is_binary(message) and message != "", do: message
  defp error_message(_error), do: nil

  defp derived_event_timeline(events, mount_path, owner_scope) do
    Enum.map(events, fn event ->
      %{
        id: "webhook-derived-event-#{event.id}",
        title: Copy.billing_event_label(event.type),
        at: event.inserted_at,
        tone: if(event.actor_type == "admin", do: :cobalt, else: :slate),
        details_label: "Audit event details",
        details: event_evidence(event),
        href: ScopedPath.build(mount_path, "/events/#{event.id}", owner_scope),
        href_label: "Open event"
      }
    end)
  end

  defp event_evidence(event) do
    subject_id =
      if event.subject_id != event.caused_by_webhook_event_id, do: event.subject_id

    %{
      label: "Audit event JSON",
      fields: [
        {"Event type", event.type},
        {"Event ID", event.id},
        {"Actor", Copy.billing_event_actor_label(event.actor_type)},
        {"Actor ID", event.actor_id},
        {"Subject ID", subject_id}
      ],
      json:
        Map.take(event, [
          :id,
          :type,
          :actor_type,
          :actor_id,
          :subject_type,
          :subject_id,
          :caused_by_webhook_event_id,
          :inserted_at
        ])
    }
  end

  defp webhook_activity_evidence(assigns) do
    ~H"""
    <div class="ax-timeline-evidence">
      <p :if={@evidence[:message]} class="ax-body"><%= @evidence.message %></p>
      <dl class="ax-field-list ax-field-list-compact">
        <div :for={{field, value} <- @evidence.fields} :if={!is_nil(value)} class="ax-field">
          <dt class="ax-field-label"><%= field %></dt>
          <dd class="ax-field-value">
            <Timestamp.timestamp :if={match?(%DateTime{}, value)} value={value} id={"#{@id}-#{String.downcase(field)}"} show_zone={false} />
            <span :if={!match?(%DateTime{}, value)}><%= value %></span>
          </dd>
        </div>
      </dl>
      <details>
        <summary>View JSON</summary>
        <JsonViewer.json_viewer
          id={@id <> "-json"}
          payload={Map.reject(@evidence.json, fn {_key, value} -> is_nil(value) end)}
          raw_only={true}
          label={@evidence.label}
          show_heading={false}
          copy_button_label="Copy JSON"
        />
      </details>
    </div>
    """
  end

  defp scoped_mount_path(
         mount_path,
         suffix,
         %{mode: :organization, organization_slug: slug},
         params
       )
       when is_binary(slug) do
    mount_path <> suffix <> "?" <> URI.encode_query(Map.put(params, "org", slug))
  end

  defp scoped_mount_path(mount_path, suffix, _owner_scope, params) when map_size(params) > 0 do
    mount_path <> suffix <> "?" <> URI.encode_query(params)
  end

  defp scoped_mount_path(mount_path, suffix, _owner_scope, _params), do: mount_path <> suffix

  defp payload_for(%WebhookEvent{raw_body: raw_body, data: data}) do
    case decode_raw_body(raw_body) do
      nil when data in [nil, %{}] -> nil
      nil -> data
      decoded -> decoded
    end
  end

  defp decode_raw_body(raw_body) when is_binary(raw_body) do
    with {:ok, text} <- safe_utf8(raw_body),
         {:ok, payload} <- Jason.decode(text) do
      payload
    else
      _ -> nil
    end
  end

  defp decode_raw_body(_raw_body), do: nil

  defp safe_utf8(raw_body) do
    try do
      case :unicode.characters_to_binary(raw_body) do
        text when is_binary(text) -> {:ok, text}
        _error_or_incomplete -> :error
      end
    rescue
      ArgumentError -> :error
    end
  end

  defp attempt_tone(state) when state in ["completed"], do: :moss
  defp attempt_tone(state) when state in ["executing", "available", "scheduled"], do: :cobalt
  defp attempt_tone(state) when state in ["retryable", "discarded", "cancelled"], do: :amber
  defp attempt_tone(_state), do: :slate

  defp push_flash(socket, kind, message) do
    assign(socket, :flashes, [%{kind: kind, message: message} | socket.assigns.flashes])
  end

  defp humanize(value) when is_atom(value), do: value |> Atom.to_string() |> humanize()

  defp humanize(value) when is_binary(value) do
    value
    |> String.replace("_", " ")
    |> String.split()
    |> Enum.map_join(" ", &String.capitalize/1)
  end

  defp admin_path(admin, suffix), do: (admin["mount_path"] || "/billing") <> suffix

  defp scoped_admin_path(admin, %_{organization_slug: nil}, suffix), do: admin_path(admin, suffix)

  defp scoped_admin_path(admin, %{organization_slug: slug}, suffix) when is_binary(slug) do
    admin_path(admin, suffix) <> "?org=" <> slug
  end

  defp scoped_admin_path(admin, _owner_scope, suffix), do: admin_path(admin, suffix)

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end

  @doc false
  def page_header(assigns) do
    assigns = assign(assigns, :last_error, failure_summary(assigns.attempt_history))

    ~H"""
    <Breadcrumbs.breadcrumbs items={webhook_breadcrumbs(assigns)} />
    <FlashGroup.flash_group flashes={assigns[:flashes] || []} />

    <Detail.summary_card
      :if={@webhook}
      title={webhook_heading(@webhook)}
      class="ax-webhook-summary"
      actions_label="Webhook actions"
      id={"webhook-summary-#{@webhook.id}"}
      data-role="webhook-page-header"
    >
      <:status>
        <span data-role="webhook-observed-status">
          <StatusBadge.status_badge status={@webhook.status} label={Copy.webhook_delivery_status_label(@webhook.status)} tone={if replayable?(@webhook), do: "amber"} />
        </span>
      </:status>
      <:facts>
        <div class="ax-webhook-identity" data-role="webhook-identity">
          <span :if={processor_event_id_available?(@webhook)} class="ax-label" data-role="webhook-processor-event-label">Event ID</span>
          <IdBadge.id_badge
            :if={processor_event_id_available?(@webhook)}
            id={"ax-id-badge-webhook-event-#{@webhook.id}"}
            id_value={@webhook.processor_event_id}
            label={"Copy " <> processor_event_copy_label(@webhook)}
            copy_label={processor_event_copy_label(@webhook)}
            variant="plain"
            data-role="webhook-processor-event-id"
          />
          <span :if={!processor_event_id_available?(@webhook)} class="ax-body" data-role="webhook-processor-event-unavailable">Event ID unavailable</span>
        </div>

        <div :if={@last_error || replayable?(@webhook)} class="ax-field ax-webhook-delivery-error">
          <p class="ax-label">Last error</p>
          <p class="ax-body"><%= @last_error || "No error recorded" %></p>
        </div>

        <dl class="ax-webhook-delivery-facts">
          <div class="ax-field">
            <dt class="ax-label">Endpoint</dt>
            <dd><WebhookEndpoint.endpoint webhook={@webhook} /></dd>
          </div>
          <div class="ax-field">
            <dt class="ax-label">Received</dt>
            <dd><Timestamp.timestamp value={@webhook.received_at} id={"webhook-summary-received-#{@webhook.id}"} show_zone={false} /></dd>
          </div>
          <div :if={@webhook.processed_at} class="ax-field">
            <dt class="ax-label">Processed</dt>
            <dd><Timestamp.timestamp value={@webhook.processed_at} id={"webhook-summary-processed-#{@webhook.id}"} show_zone={false} /></dd>
          </div>
        </dl>

        <p :if={match?({:blocked, _}, @replay_state)} class="ax-body">
          <%= Copy.webhook_replay_unavailable_status(@webhook.status) %>
        </p>
      </:facts>
      <:actions :if={@replay_state == :allowed}>
        <Button.button phx-click="prepare_replay" data-ax-primary-action data-role="replay-single">
          Replay webhook
        </Button.button>
      </:actions>
    </Detail.summary_card>
    """
  end
end
