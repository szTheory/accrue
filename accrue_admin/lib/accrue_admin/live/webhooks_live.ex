defmodule AccrueAdmin.Live.WebhooksLive do
  @moduledoc false

  use Phoenix.LiveView

  alias Accrue.{Auth, Events}
  alias Accrue.Webhook.WebhookEvent
  alias Accrue.Webhooks.DLQ

  alias AccrueAdmin.Components.{
    AppShell,
    DataTable,
    FilterChipBar,
    FlashGroup,
    IdBadge,
    PageHeader,
    StepUpAuthModal,
    Timestamp
  }

  alias AccrueAdmin.Copy
  alias AccrueAdmin.Queries.Webhooks
  alias AccrueAdmin.ScopedPath
  alias AccrueAdmin.StepUp

  @replay_status_filter "failed,dead"
  @default_mode "true"

  @impl true
  def mount(_params, session, socket) do
    admin = Map.get(session, "accrue_admin", %{})

    {:ok,
     socket
     |> assign_shell(admin)
     |> assign(:params, collection_params(%{}))
     |> assign(
       :current_path,
       scoped_path(
         admin["mount_path"] || "/billing",
         "/webhooks",
         socket.assigns.current_owner_scope
       )
     )
     |> assign(
       :table_path,
       scoped_path(
         admin["mount_path"] || "/billing",
         "/webhooks",
         socket.assigns.current_owner_scope
       )
     )
     |> assign(:status_counts, %{})
     |> assign(:flashes, [])
     |> assign(:bulk_replay_result, nil)
     |> assign(:pending_bulk_replay, nil)
     |> assign(:step_up_pending, false)
     |> assign(:step_up_action, nil)
     |> assign(:step_up_challenge, nil)
     |> assign(:step_up_error, nil)
     |> assign(:step_up_continuation, nil)}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    params = collection_params(params)

    {:noreply,
     socket
     |> assign(:params, params)
     |> assign(
       :status_counts,
       Webhooks.status_counts(socket.assigns.current_owner_scope, Webhooks.decode_filter(params))
     )}
  end

  @doc false
  def collection_params(params) do
    Map.update(params, "livemode", @default_mode, fn
      "false" -> "false"
      _ -> @default_mode
    end)
  end

  @impl true
  def handle_info({:data_table_bulk_action, "retry_selected", ids}, socket) do
    ids = canonical_ids(ids)

    if ids == [] do
      {:noreply, push_flash(socket, :warning, Copy.webhooks_retry_no_selection_warning())}
    else
      reviewed = review_bulk_selection(ids, socket)

      {:noreply,
       socket
       |> assign(:bulk_replay_result, nil)
       |> assign(:pending_bulk_replay, reviewed)}
    end
  end

  @impl true
  def handle_event("data_table_filter", params, socket) do
    options = AccrueAdmin.DataTableNav.filter_patch_options(params)

    filters =
      params
      |> Enum.reject(fn {key, _value} ->
        key in ["_target", "_csrf_token"] or String.starts_with?(key, "_unused_")
      end)
      |> Map.new()

    {:noreply,
     AccrueAdmin.DataTableNav.patch_with_filters(
       socket,
       socket.assigns.table_path,
       filters,
       options
     )}
  end

  def handle_event("cancel_bulk_replay", _params, socket) do
    {:noreply, assign(socket, :pending_bulk_replay, nil)}
  end

  def handle_event(
        "confirm_retry_selected",
        params,
        %{assigns: %{pending_bulk_replay: %{ids: ids} = review}} = socket
      ) do
    socket = assign(socket, :pending_bulk_replay, nil)

    selection_matches? = reviewed_selection_matches?(params, ids)

    case StepUp.require_fresh(
           socket,
           bulk_step_up_action(),
           &execute_bulk_replay(&1, review, selection_matches?)
         ) do
      {:ok, socket} ->
        {:noreply, socket}

      {:challenge, socket} ->
        {:noreply, socket}

      {:error, _reason, socket} ->
        {:noreply,
         socket
         |> clear_step_up()
         |> push_flash(:error, Copy.webhook_replay_step_up_unavailable())}
    end
  end

  def handle_event("confirm_retry_selected", _params, socket) do
    {:noreply, push_flash(socket, :warning, Copy.webhooks_retry_no_selection_warning())}
  end

  def handle_event("step_up_submit", params, %{assigns: %{step_up_pending: true}} = socket) do
    case StepUp.verify(socket, params) do
      {:ok, socket} -> {:noreply, socket}
      {:error, _reason, socket} -> {:noreply, socket}
    end
  end

  def handle_event("step_up_submit", _params, socket), do: {:noreply, socket}

  def handle_event("step_up_escape", _params, socket), do: {:noreply, dismiss_step_up(socket)}
  def handle_event("step_up_dismiss", _params, socket), do: {:noreply, dismiss_step_up(socket)}

  defp execute_bulk_replay(socket, review, selection_matches?) do
    result =
      if selection_matches? and
           review.scope_key == scope_key(socket.assigns.current_owner_scope) and
           review.actor_id == Auth.actor_id(socket.assigns.current_admin) do
        replay_scoped_rows(review, socket.assigns.current_owner_scope)
      else
        denied_bulk_result(review)
      end

    socket
    |> record_bulk_replay(result)
    |> assign(
      :status_counts,
      Webhooks.status_counts(
        socket.assigns.current_owner_scope,
        Webhooks.decode_filter(socket.assigns.params)
      )
    )
    |> assign(:bulk_replay_result, bulk_replay_result_rows(result, socket))
    |> push_flash(:info, Copy.webhooks_retry_result(result))
  end

  defp bulk_replay_result_rows(result, socket) do
    Enum.map(result.outcomes, fn outcome ->
      detail_available? =
        outcome[:detail_available?] == true and outcome.outcome != :denied and
          outcome[:reread] != :unknown

      %{
        selected_id: outcome.selected_id,
        outcome: Copy.webhooks_retry_outcome(outcome.outcome, outcome.attempted),
        href:
          if detail_available? do
            scoped_path(
              socket.assigns.admin_mount_path,
              "/webhooks/#{outcome.selected_id}",
              socket.assigns.current_owner_scope
            )
          end,
        next_step:
          if outcome.outcome == :unknown or outcome[:reread] == :unknown do
            if detail_available?,
              do: Copy.webhooks_retry_unknown_next_step(),
              else: Copy.webhooks_retry_detail_unavailable()
          end
      }
    end)
  end

  defp reviewed_selection_matches?(params, ids) do
    case Map.get(params, "reviewed_ids") || Map.get(params, "reviewed-ids") do
      nil ->
        true

      reviewed_ids when is_binary(reviewed_ids) ->
        canonical_ids(String.split(reviewed_ids, ",")) == ids

      _other ->
        false
    end
  end

  defp review_bulk_selection(ids, socket) do
    owner_scope = socket.assigns.current_owner_scope

    rows =
      Enum.zip(ids, Enum.map(ids, &selected_replay_row(&1, owner_scope)))
      |> Enum.map(fn {selected_id, row} -> Map.put(row, :selected_id, selected_id) end)

    %{
      ids: ids,
      count: length(ids),
      rows: rows,
      scope_key: scope_key(owner_scope),
      scope_label: owner_scope_label(owner_scope),
      eligible_count: Enum.count(rows, &(&1.status in [:dead, :failed])),
      actor_id: Auth.actor_id(socket.assigns.current_admin)
    }
  end

  defp replay_scoped_rows(%{ids: ids, rows: reviewed_rows}, owner_scope) do
    selected_rows =
      ids
      |> Enum.zip(reviewed_rows)
      |> Enum.map(fn {id, reviewed} ->
        current = selected_replay_row(id, owner_scope)

        Map.merge(current, %{
          selected_id: id,
          reviewed_status: reviewed[:status],
          reviewed_id: reviewed[:id]
        })
      end)
      |> Enum.sort_by(
        fn %{id: id, row: row} ->
          received_at =
            if row && row.received_at,
              do: DateTime.to_unix(row.received_at, :microsecond),
              else: 0

          {received_at, id || ""}
        end,
        :desc
      )

    eligible =
      Enum.count(selected_rows, fn %{row: row} -> row && row.status in [:failed, :dead] end)

    outcomes =
      Enum.map(selected_rows, &replay_outcome(&1, owner_scope))

    queued = Enum.count(outcomes, &(&1.outcome == :queued))

    %{
      selected: length(ids),
      eligible: eligible,
      attempted: Enum.count(outcomes, & &1.attempted),
      queued: queued,
      skipped: Enum.count(outcomes, &(&1.outcome == :skipped)),
      denied: Enum.count(outcomes, &(&1.outcome == :denied)),
      failed: Enum.count(outcomes, &(&1.outcome == :failed)),
      unknown: Enum.count(outcomes, &(&1.outcome == :unknown)),
      reread_unknown: Enum.count(outcomes, &(&1[:reread] == :unknown)),
      outcomes: outcomes
    }
  end

  defp denied_bulk_result(review) do
    outcomes =
      Enum.map(review.ids, &%{id: &1, selected_id: &1, outcome: :denied, attempted: false})

    %{
      selected: length(review.ids),
      eligible: 0,
      attempted: 0,
      queued: 0,
      skipped: 0,
      denied: length(review.ids),
      failed: 0,
      unknown: 0,
      reread_unknown: 0,
      outcomes: outcomes
    }
  end

  defp selected_replay_row(id, owner_scope) do
    case replay_detail(id, owner_scope) do
      {:ok, row} -> %{id: row.id, row: row, status: row.status, authorized?: true}
      _inaccessible -> %{id: nil, row: nil, status: nil, authorized?: false}
    end
  rescue
    _read_error -> %{id: nil, row: nil, status: nil, authorized?: false, read_failed?: true}
  end

  defp replay_detail(id, owner_scope) do
    if Mix.env() == :test do
      case Application.get_env(:accrue_admin, :webhook_replay_detail_fun) do
        fun when is_function(fun, 2) -> fun.(id, owner_scope)
        _configured_fun -> Webhooks.detail(id, owner_scope)
      end
    else
      Webhooks.detail(id, owner_scope)
    end
  end

  defp replay_outcome(selection, owner_scope) do
    selection
    |> do_replay_outcome(owner_scope)
    |> Map.put_new(:selected_id, selection.selected_id)
    |> Map.put_new(:detail_available?, selection[:authorized?])
  end

  defp do_replay_outcome(%{read_failed?: true}, _owner_scope),
    do: %{id: nil, outcome: :unknown, attempted: false}

  defp do_replay_outcome(%{id: nil}, _owner_scope),
    do: %{id: nil, outcome: :skipped, attempted: false}

  defp do_replay_outcome(%{id: id, row: %{status: status}}, _owner_scope)
       when status not in [:failed, :dead],
       do: %{id: id, outcome: :skipped, attempted: false, reread: :not_applicable}

  defp do_replay_outcome(
         %{id: id, row: %{status: status}, reviewed_status: reviewed},
         _owner_scope
       )
       when status != reviewed,
       do: %{id: id, outcome: :skipped, attempted: false, reread: :not_applicable}

  defp do_replay_outcome(%{id: id} = selection, owner_scope) do
    enqueue_result =
      try do
        requeue_delivery(id, owner_scope)
      rescue
        _queue_error -> :unknown_dispatch_outcome
      end

    case enqueue_result do
      {:ok, _queued} ->
        %{
          id: id,
          selected_id: selection.selected_id,
          detail_available?: selection[:authorized?],
          outcome: :queued,
          attempted: true,
          reread: post_enqueue_status(id, owner_scope)
        }

      {:error, :out_of_scope} ->
        %{
          id: nil,
          selected_id: selection.selected_id,
          outcome: :denied,
          attempted: false,
          reread: :not_applicable
        }

      {:error, reason} when reason in [:already_replayed, :not_dead_lettered, :not_found] ->
        %{
          id: id,
          selected_id: selection.selected_id,
          detail_available?: selection[:authorized?],
          outcome: :skipped,
          attempted: false,
          reread: :not_applicable
        }

      {:error, _reason} ->
        %{
          id: id,
          selected_id: selection.selected_id,
          detail_available?: selection[:authorized?],
          outcome: :failed,
          attempted: true,
          reread: :not_applicable
        }

      _unclassifiable ->
        %{
          id: id,
          selected_id: selection.selected_id,
          detail_available?: selection[:authorized?],
          outcome: :unknown,
          attempted: true,
          reread: :not_applicable
        }
    end
  end

  defp post_enqueue_status(id, owner_scope) do
    case selected_replay_row(id, owner_scope) do
      %{row: %{status: status}} -> status
      _unavailable -> :unknown
    end
  rescue
    _read_error -> :unknown
  end

  defp scope_key(%{mode: mode, organization_id: organization_id, organization_slug: slug}),
    do: {mode, organization_id, slug}

  defp scope_key(_scope), do: :global

  defp owner_scope_label(%{mode: :organization, organization_slug: slug}) when is_binary(slug),
    do: "Organization #{slug}"

  defp owner_scope_label(_scope), do: "Global admin"

  defp canonical_ids(ids) do
    ids
    |> Enum.filter(&is_binary/1)
    |> Enum.uniq()
    |> Enum.sort()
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

  defp bulk_step_up_action do
    %{type: "admin.webhook.bulk_replay", subject_type: "WebhookBatch", subject_id: "selected"}
  end

  defp dismiss_step_up(socket) do
    if socket.assigns[:step_up_pending], do: StepUp.dismiss_challenge(socket), else: socket
  end

  defp clear_step_up(socket) do
    socket
    |> assign(:step_up_pending, false)
    |> assign(:step_up_action, nil)
    |> assign(:step_up_challenge, nil)
    |> assign(:step_up_error, nil)
    |> assign(:step_up_continuation, nil)
  end

  @impl true
  def render(assigns) do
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
      <section class="ax-page">
        <.page_header {assigns} />

        <FlashGroup.flash_group flashes={@flashes} />

        <section
          :if={@bulk_replay_result}
          id="bulk-replay-results"
          class="ax-card"
          data-role="bulk-replay-results"
          aria-label="Bulk replay results"
        >
          <h2 class="ax-heading">Delivery results</h2>
          <ul class="ax-bulk-replay-results" role="list">
            <li
              :for={item <- @bulk_replay_result}
              class="ax-list-row"
              data-delivery-id={item.selected_id}
            >
              <div class="ax-bulk-replay-result-copy">
                <p class="ax-detail-section-title"><%= item.outcome %></p>
                <p :if={item.next_step} class="ax-body ax-muted"><%= item.next_step %></p>
                <IdBadge.id_badge
                  id={"bulk-replay-result-#{item.selected_id}"}
                  id_value={item.selected_id}
                  copy_label="delivery record ID"
                  label="Copy delivery record ID"
                  variant="plain"
                />
              </div>
              <a :if={item.href} href={item.href} class="ax-link">Open delivery</a>
            </li>
          </ul>
        </section>

        <section
          :if={@pending_bulk_replay}
          id="bulk-replay-confirm"
          class="ax-card"
          data-role="bulk-replay-confirm"
          phx-hook="FocusTrap"
          data-focus-trap-active="false"
          data-focus-trap-return-to="[data-role='bulk-action']"
          data-focus-trap-initial="#confirm-retry-selected"
        >
          <p class="ax-body">
            <%= Copy.webhooks_retry_confirm_question(@pending_bulk_replay.count) %>
          </p>
          <p class="ax-body" data-role="bulk-replay-review-scope">
            Reviewed for <%= @pending_bulk_replay.scope_label %>.
            <%= @pending_bulk_replay.eligible_count %> of
            <%= @pending_bulk_replay.count %> currently eligible.
          </p>
          <ul class="ax-list" data-role="bulk-replay-reviewed-deliveries">
            <li :for={reviewed <- @pending_bulk_replay.rows} class="ax-body">
              <IdBadge.id_badge
                id={"bulk-replay-review-#{reviewed.selected_id}"}
                id_value={reviewed.selected_id}
                copy_label="delivery record ID"
                label="Copy delivery record ID"
                variant="plain"
              />
              <span class="ax-body-sm">
                <%= if reviewed.row, do: Copy.webhook_delivery_status_label(reviewed.status), else: "Unavailable in this scope" %>
              </span>
            </li>
          </ul>
          <div class="ax-page-header">
            <button
              type="button"
              phx-click="confirm_retry_selected"
              phx-value-reviewed-ids={Enum.join(@pending_bulk_replay.ids, ",")}
              class="ax-button ax-button-primary"
              id="confirm-retry-selected"
              data-role="confirm-retry-selected"
            >
              <%= Copy.webhooks_retry_queue_label() %>
            </button>
            <button
              type="button"
              phx-click="cancel_bulk_replay"
              class="ax-button ax-button-ghost"
            >
              <%= Copy.webhooks_retry_cancel_label() %>
            </button>
          </div>
        </section>

        <StepUpAuthModal.step_up_auth_modal
          pending={@step_up_pending}
          challenge={@step_up_challenge}
          error={@step_up_error}
        />

        <div :if={@step_up_pending} hidden aria-hidden="true" data-role="step-up-test-mirror">
          <form phx-submit="step_up_submit">
            <input type="text" name="code" value="" />
            <button type="submit" data-role="step-up-submit"><%= Copy.step_up_submit_label() %></button>
          </form>
        </div>

        <.live_component
          module={DataTable}
          id="webhooks"
          query_module={assigns[:storybook_query_module] || Webhooks}
          current_owner_scope={@current_owner_scope}
          path={@table_path}
          params={@params}
          list_id="webhooks"
          list_state={list_state(@params, @status_counts)}
          empty_reason={empty_reason(@params, @status_counts)}
          loading_fixture={phase197_loading_fixture?(@params)}
          loading_label={list_state_copy(:loading).heading}
          render_filter_toolbar={false}
          clear_href={reset_href(@table_path)}
          empty_action_href={empty_action_href(@table_path, @params, @status_counts)}
          empty_action_label={empty_action_label(@params, @status_counts)}
          selectable={true}
          row_label={{"delivery", "deliveries"}}
          bulk_action_label={Copy.webhooks_retry_selected_label()}
          bulk_action_event="retry_selected"
          columns={[
            %{label: "Event", render: &webhook_link(&1, @admin_mount_path, @current_owner_scope, @params, :table)},
            %{label: "Status", width: 20, render: &status_summary/1},
            %{label: "Endpoint", width: 18, render: &endpoint_summary/1},
            %{label: "Received", width: 24, render: fn row -> received_summary(row, :table) end}
          ]}
          card_title={&webhook_link(&1, @admin_mount_path, @current_owner_scope, @params, :card)}
          card_fields={[
            %{label: "Status", render: &status_summary/1},
            %{label: "Endpoint", render: &endpoint_summary/1},
            %{label: "Received", render: fn row -> received_summary(row, :card) end}
          ]}
          filter_fields={webhook_filter_fields(@current_owner_scope, @params, @status_counts, assigns[:storybook_event_types])}
          empty_title={empty_title(@params, @status_counts)}
          empty_copy={empty_copy(@params, @status_counts)}
          filtered_empty_title={empty_title(@params, @status_counts)}
          filtered_empty_copy={empty_copy(@params, @status_counts)}
          table_caption={Copy.webhooks_index_table_caption()}
        >
          <:list_status :let={status}>
            <FilterChipBar.result_count
              count={status.result_count}
              labels={Copy.webhooks_list_result_label_pair()}
            />
          </:list_status>
        </.live_component>
      </section>
    </AppShell.app_shell>
    """
  end

  defp assign_shell(socket, admin) do
    socket
    |> assign(:page_title, "Webhooks")
    |> assign(:brand, admin["brand"] || default_brand())
    |> assign(:theme, admin["theme"] || "system")
    |> assign(:csp_nonce, admin["csp_nonce"])
    |> assign(:brand_css_path, admin["brand_css_path"])
    |> assign(:assets_css_path, admin["assets_css_path"])
    |> assign(:assets_js_path, admin["assets_js_path"])
    |> assign(:admin_mount_path, admin["mount_path"] || "/billing")
    |> assign(:current_path, admin_path(admin, "/webhooks"))
  end

  # Status filter options carry their live count in the label and disable zero-count
  # statuses (the active value is never disabled — handled in DataTable.filter_input/1).
  defp webhook_filter_fields(owner_scope, params, counts, event_types) do
    [
      %{
        id: :type,
        label: "Event type",
        type: :datalist,
        grow: true,
        placeholder: "e.g. invoice.payment_failed",
        options:
          event_types ||
            Webhooks.distinct_types(
              owner_scope,
              Map.take(Webhooks.decode_filter(params), [:livemode])
            )
      },
      %{
        id: :status,
        label: "Status",
        type: :select,
        all_label: counted_label("All statuses", Enum.sum(Map.values(counts))),
        options: status_filter_options(counts)
      },
      %{
        id: :livemode,
        label: "Mode",
        type: :segmented,
        secondary: true,
        options: [{"true", "Live"}, {"false", "Test"}]
      }
    ]
  end

  defp status_filter_options(counts) do
    replay_count = Map.get(counts, :failed, 0) + Map.get(counts, :dead, 0)

    statuses =
      Enum.map(WebhookEvent.statuses(), fn status ->
        status_option(
          Atom.to_string(status),
          Copy.webhook_delivery_status_label(status),
          Map.get(counts, status, 0)
        )
      end)

    statuses ++
      [status_option(@replay_status_filter, "Failed or retries exhausted", replay_count)]
  end

  defp status_option(value, label, count),
    do: %{value: value, label: counted_label(label, count), disabled: count == 0}

  defp counted_label(label, 0), do: label
  defp counted_label(label, count), do: "#{label} (#{count})"

  defp filter_params(params) do
    params
    |> collection_params()
    |> Webhooks.decode_filter()
    |> Webhooks.encode_filter()
    |> Map.new(fn {key, value} -> {to_string(key), to_string(value)} end)
  end

  defp reset_href(table_path) do
    AccrueAdmin.DataTableNav.merge_query(table_path, %{
      "view" => nil,
      "type" => nil,
      "status" => nil,
      "livemode" => nil,
      "cursor" => nil,
      "phase197_state" => nil
    })
  end

  defp filter_active?(params), do: filter_params(params) != %{"livemode" => @default_mode}

  defp empty_action_href(path, params, counts) do
    path = reset_href(path)

    if first_run_empty?(params, counts) and params["livemode"] == @default_mode,
      do: AccrueAdmin.DataTableNav.merge_query(path, %{"livemode" => "false"}),
      else: path
  end

  defp empty_action_label(params, counts) do
    cond do
      not first_run_empty?(params, counts) -> "Reset filters"
      params["livemode"] == @default_mode -> "View test deliveries"
      true -> "View live deliveries"
    end
  end

  defp list_state(params, counts) do
    cond do
      phase197_loading_fixture?(params) -> "loading-skeleton"
      first_run_empty?(params, counts) -> "first-run-empty"
      true -> nil
    end
  end

  defp empty_reason(params, summary) do
    cond do
      phase197_loading_fixture?(params) -> nil
      first_run_empty?(params, summary) -> "first-run"
      queue_active?(params) -> "queue"
      filter_active?(params) -> "filter"
      true -> nil
    end
  end

  defp queue_active?(params), do: Map.get(params, "status") == @replay_status_filter

  defp empty_title(params, summary) do
    params
    |> empty_state(summary)
    |> list_state_copy()
    |> Map.fetch!(:heading)
  end

  defp empty_copy(params, summary) do
    params
    |> empty_state(summary)
    |> list_state_copy()
    |> Map.fetch!(:body)
  end

  defp empty_state(params, summary) do
    cond do
      first_run_empty?(params, summary) -> :first_run_empty
      queue_active?(params) -> :queue_empty
      filter_active?(params) -> :filtered_empty
      true -> :first_run_empty
    end
  end

  defp list_state_copy(state), do: Copy.resource_state_copy(:webhooks, state)

  defp first_run_empty?(params, counts),
    do: map_size(counts) == 0 and Map.drop(filter_params(params), ["livemode"]) == %{}

  defp phase197_loading_fixture?(params) do
    Application.get_env(:accrue_admin, :env) == :test and
      Map.get(params, "phase197_state") == "loading-skeleton"
  end

  defp record_bulk_replay(socket, result) do
    current_admin = socket.assigns.current_admin
    scoped_ids = result.outcomes |> Enum.map(& &1.id) |> Enum.reject(&is_nil/1)
    scoped_outcomes = Enum.reject(result.outcomes, &is_nil(&1.id))

    {:ok, _event} =
      Events.record(%{
        type: "admin.webhook.bulk_replay.completed",
        subject_type: "WebhookBatch",
        subject_id: "selected",
        actor_type: "admin",
        actor_id: Auth.actor_id(current_admin),
        data: %{
          "selected" => result.selected,
          "eligible" => result.eligible,
          "attempted" => result.attempted,
          "queued" => result.queued,
          "skipped" => result.skipped,
          "denied" => result.denied,
          "failed" => result.failed,
          "unknown" => result.unknown,
          "reread_unknown" => result.reread_unknown,
          "ids" => scoped_ids,
          "outcomes" =>
            Enum.map(scoped_outcomes, fn outcome ->
              %{
                "id" => outcome.id,
                "outcome" => Atom.to_string(outcome.outcome),
                "reread" => outcome[:reread] && to_string(outcome.reread)
              }
            end)
        }
      })

    :ok =
      Auth.log_audit(current_admin, %{
        type: "admin.webhook.bulk_replay.completed",
        selected: result.selected,
        eligible: result.eligible,
        attempted: result.attempted,
        queued: result.queued,
        skipped: result.skipped,
        denied: result.denied,
        failed: result.failed,
        unknown: result.unknown,
        reread_unknown: result.reread_unknown,
        ids: scoped_ids,
        source: :accrue_admin
      })

    socket
  end

  defp push_flash(socket, kind, message) do
    assign(socket, :flashes, [%{kind: kind, message: message} | socket.assigns.flashes])
  end

  defp webhook_link(row, mount_path, owner_scope, params, presentation) do
    {id_value, id_kind} = webhook_identifier(row)

    return_path =
      ScopedPath.build(
        mount_path,
        "/webhooks",
        owner_scope,
        Map.take(params, ~w(view type status livemode))
      )

    assigns = %{
      href:
        ScopedPath.build(mount_path, "/webhooks/#{row.id}", owner_scope, %{
          "return_to" => return_path
        }),
      label: row.type,
      link_label: "View webhook delivery: #{row.type}",
      badge_id:
        "ax-id-badge-webhook-event-#{row.id}#{if presentation == :card, do: "-card", else: ""}",
      id_value: to_string(id_value),
      id_kind: id_kind
    }

    ~H"""
    <DataTable.identity_cell label={@label}>
      <:primary><.link href={@href} class="ax-link" aria-label={@link_label}><%= @label %></.link></:primary>
      <:secondary>
        <span :if={@id_kind == "Webhook record ID"} class="ax-label">Delivery ID</span>
        <IdBadge.id_badge
          id={@badge_id}
          id_value={@id_value}
          label={"Copy " <> @id_kind}
          copy_label={@id_kind}
          variant="plain"
        />
      </:secondary>
    </DataTable.identity_cell>
    """
  end

  defp webhook_identifier(%{processor_event_id: event_id, processor: processor})
       when is_binary(event_id) and event_id != "" do
    kind = if processor == "stripe", do: "Stripe event ID", else: "Processor event ID"
    {event_id, kind}
  end

  defp webhook_identifier(row), do: {row.id, "Webhook record ID"}

  defp status_summary(row), do: Copy.webhook_delivery_status_label(row.status)

  defp endpoint_summary(row) do
    assigns = %{webhook: row}

    ~H"""
    <AccrueAdmin.Components.WebhookEndpoint.endpoint webhook={@webhook} />
    """
    |> Phoenix.HTML.Safe.to_iodata()
    |> Phoenix.HTML.raw()
  end

  defp received_summary(%{received_at: %DateTime{} = value} = row, surface) do
    assigns = %{value: value, id: "webhook-#{surface}-received-#{row.id}"}

    ~H"""
    <Timestamp.timestamp value={@value} id={@id} show_zone={false} />
    """
    |> Phoenix.HTML.Safe.to_iodata()
    |> IO.iodata_to_binary()
    |> Phoenix.HTML.raw()
  end

  defp received_summary(_row, _surface), do: "Unknown"

  defp admin_path(admin, suffix), do: (admin["mount_path"] || "/billing") <> suffix

  defp scoped_path(mount_path, suffix, %{mode: :organization, organization_slug: slug})
       when is_binary(slug) do
    mount_path <> suffix <> "?org=" <> URI.encode_www_form(slug)
  end

  defp scoped_path(mount_path, suffix, _owner_scope), do: mount_path <> suffix

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end

  @doc false
  def page_header(assigns) do
    ~H"""
    <PageHeader.page_header
      title={Copy.webhooks_list_heading()}
    >

      <:filter_toolbar>
        <DataTable.filter_toolbar
          static_preview?={assigns[:storybook_header_preview?] == true}
          id="webhooks"
          filter_fields={webhook_filter_fields(@current_owner_scope, @params, @status_counts, assigns[:storybook_event_types])}
          filter_params={filter_params(@params)}
          filters_open={@params["livemode"] == "false"}
          path={@table_path}
          clear_href={reset_href(@table_path)}
          clear_visible={filter_active?(@params)}
          clear_label="Reset filters"
        />
      </:filter_toolbar>
    </PageHeader.page_header>
    """
  end
end
