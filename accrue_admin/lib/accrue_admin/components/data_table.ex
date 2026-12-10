defmodule AccrueAdmin.Components.DataTable do
  @moduledoc """
  Shared stateful list primitive for admin pages.
  """

  use Phoenix.LiveComponent

  alias AccrueAdmin.Components.{EmptyState, FlashGroup, Icon}
  alias AccrueAdmin.Copy

  attr(:layout, :string, values: ["stacked", "inline"], default: "stacked")
  attr(:label, :string, default: nil)
  slot(:primary, required: true)
  slot(:secondary)

  def identity_cell(assigns) do
    ~H"""
    <span class={["ax-data-table-identity", "ax-data-table-identity-" <> @layout]} data-role="identity-cell">
      <span class="ax-data-table-identity-primary" title={@label}><%= render_slot(@primary) %></span>
      <span :if={@secondary != []} class="ax-data-table-identity-secondary"><%= render_slot(@secondary) %></span>
    </span>
    """
  end

  @default_limit 25

  @impl true
  def update(assigns, socket) do
    previous = socket.assigns
    params = Map.get(assigns, :params, %{})
    params_signature = signature(params)
    query_signature = signature(Map.drop(params, ["cursor", :cursor]))
    action = Map.get(assigns, :action, :sync)

    has_loaded_cursor_page =
      if previous[:query_signature] == query_signature do
        previous[:has_loaded_cursor_page] || cursor_present?(params)
      else
        cursor_present?(params)
      end

    socket =
      socket
      |> assign(assigns)
      |> assign(:query_signature, query_signature)
      |> assign(:has_loaded_cursor_page, has_loaded_cursor_page)
      |> assign(
        :filter_submit_label,
        Map.get(assigns, :filter_submit_label) ||
          previous[:filter_submit_label] ||
          Copy.data_table_filter_submit_label()
      )
      |> assign(:table_caption, Map.get(assigns, :table_caption, previous[:table_caption]))
      |> assign(
        :list_id,
        Map.get(assigns, :list_id) || previous[:list_id] || Map.get(assigns, :id)
      )
      |> assign(:loading_fixture, loading_fixture?(assigns, previous))
      |> assign(:clear_href, clear_href(assigns, previous))
      |> assign(
        :render_filter_toolbar,
        Map.get(assigns, :render_filter_toolbar, Map.get(previous, :render_filter_toolbar, true))
      )
      |> assign_new(:selected_ids, fn -> MapSet.new() end)
      |> assign_new(:filter_fields, fn -> [] end)
      |> assign_new(:list_status, fn -> [] end)
      |> assign_new(:loading_identity, fn -> [] end)
      |> assign_new(:show_list_status_on_initial_error, fn -> false end)
      |> assign_new(:card_fields, fn -> [] end)
      |> assign_new(:card_title, fn -> nil end)
      |> assign_new(:empty_title, fn -> Copy.data_table_default_empty_title() end)
      |> assign_new(:empty_copy, fn -> Copy.data_table_default_empty_copy() end)
      |> assign_new(:filtered_empty_title, fn -> nil end)
      |> assign_new(:filtered_empty_copy, fn -> nil end)
      |> assign_new(:loading_label, fn -> "Loading" end)
      |> assign_new(:cursor_field, fn -> :inserted_at end)
      |> assign_new(:row_id, fn -> :id end)
      |> assign_new(:resource_plural, fn -> "rows" end)
      |> assign_new(:selectable, fn -> false end)
      |> assign_new(:bulk_action_label, fn -> nil end)
      |> assign_new(:bulk_action_event, fn -> nil end)
      |> assign_new(:row_label, fn -> {"result", "results"} end)
      |> assign_new(:show_pagination_summary, fn -> true end)
      |> assign(:total_count, Map.get(assigns, :total_count, previous[:total_count]))
      |> assign_new(:show_empty_clear, fn -> true end)
      |> assign_new(:empty_action_href, fn -> nil end)
      |> assign_new(:empty_action_label, fn -> Copy.data_table_clear_filters_label() end)
      |> assign_new(:enable_polling, fn -> true end)
      |> assign_new(:static_preview?, fn -> false end)
      |> assign_new(:poll_interval_ms, fn -> 5_000 end)
      |> assign_new(:rows_reloaded_message, fn -> nil end)
      |> assign_new(:newer_count, fn -> 0 end)
      |> assign_new(:poll_error?, fn -> false end)
      |> assign_new(:read_error, fn -> nil end)
      |> assign_new(:failed_cursor, fn -> nil end)
      |> assign_new(:unavailable_title, fn -> "History unavailable" end)
      |> assign_new(:unavailable_copy, fn -> "This history could not be loaded. Try again." end)
      |> assign_new(:unavailable_action_label, fn -> "Retry" end)
      |> assign_new(
        :partial_load_copy,
        fn -> "Some results could not be loaded. The rows shown may be incomplete. Try again." end
      )
      |> assign(
        :limit,
        normalize_positive(
          Map.get(assigns, :limit, previous[:limit] || @default_limit),
          @default_limit
        )
      )

    socket =
      cond do
        action == :poll ->
          poll_newer(socket)

        socket.assigns[:params_signature] != params_signature ->
          reload(socket, params, reset_selection?: false, params_signature: params_signature)

        true ->
          socket
      end

    socket =
      socket
      |> resolve_list_state()
      |> resolve_empty_state()
      |> assign_render_flags()

    {:ok, maybe_schedule_poll(socket)}
  end

  defp resolve_list_state(socket) do
    list_state =
      if socket.assigns[:read_error] == :initial do
        "unavailable"
      else
        case normalize_marker(socket.assigns[:list_state]) do
          "unavailable" -> derive_list_state(socket)
          nil -> derive_list_state(socket)
          state -> state
        end
      end

    empty_reason =
      normalize_marker(socket.assigns[:empty_reason]) ||
        derive_empty_reason(list_state, socket)

    assign(socket, list_state: list_state, empty_reason: empty_reason)
  end

  defp derive_list_state(socket) do
    cond do
      socket.assigns[:loading_fixture] == true ->
        "loading-skeleton"

      !Enum.empty?(socket.assigns[:rows] || []) ->
        "populated"

      any_filter_active?(socket.assigns[:filter_params] || %{}) ->
        "filtered-empty"

      true ->
        "first-run-empty"
    end
  end

  defp derive_empty_reason("first-run-empty", _socket), do: "first-run"

  defp derive_empty_reason("filtered-empty", socket) do
    if any_filter_active?(socket.assigns[:filter_params] || %{}), do: "filter", else: nil
  end

  defp derive_empty_reason(_list_state, _socket), do: nil

  defp assign_render_flags(socket) do
    rows = socket.assigns[:rows] || []
    loading? = loading_fixture_enabled?(socket.assigns)
    empty? = Enum.empty?(rows) and !loading? and socket.assigns[:read_error] != :initial
    populated? = !Enum.empty?(rows) and !loading?

    result_count =
      if populated? and socket.assigns[:list_state] == "populated" and
           socket.assigns[:read_error] != :partial do
        length(rows)
      end

    render_pagination_summary =
      socket.assigns[:show_pagination_summary] and
        (socket.assigns[:list_status] == [] or not is_nil(socket.assigns[:next_cursor]) or
           socket.assigns[:has_loaded_cursor_page])

    assign(socket,
      render_loading_fixture: loading?,
      render_empty_state: empty?,
      render_rows: populated?,
      result_count: result_count,
      render_pagination_summary: render_pagination_summary
    )
  end

  defp refresh_state(socket) do
    socket
    |> resolve_list_state()
    |> resolve_empty_state()
    |> assign_render_flags()
  end

  # Derive the empty-state title/copy: when filters are active AND the page opted
  # into filtered-empty copy, use it; otherwise fall back to the truly-empty copy.
  # Defaulting filter_params to %{} keeps poll/first-render falling back safely.
  defp resolve_empty_state(socket) do
    filtered? =
      socket.assigns[:list_state] == "filtered-empty" or
        any_filter_active?(socket.assigns[:filter_params] || %{})

    resolved_empty_title =
      if filtered? and socket.assigns.filtered_empty_title,
        do: socket.assigns.filtered_empty_title,
        else: socket.assigns.empty_title

    resolved_empty_copy =
      if filtered? and socket.assigns.filtered_empty_copy,
        do: socket.assigns.filtered_empty_copy,
        else: socket.assigns.empty_copy

    assign(socket,
      resolved_empty_title: resolved_empty_title,
      resolved_empty_copy: resolved_empty_copy
    )
  end

  @impl true
  def handle_event("load-more", _params, socket) do
    if is_nil(socket.assigns.next_cursor) do
      {:noreply, socket}
    else
      query_opts =
        query_opts(
          socket.assigns.filter,
          socket.assigns.next_cursor,
          socket.assigns.limit,
          Map.get(socket.assigns, :current_owner_scope)
        )

      case read_page(socket.assigns.query_module, query_opts) do
        {:ok, {rows, next_cursor}} ->
          merged_rows = socket.assigns.rows ++ rows

          {:noreply,
           socket
           |> assign(:rows, merged_rows)
           |> assign(:next_cursor, next_cursor)
           |> assign(:has_loaded_cursor_page, true)
           |> assign(:read_error, nil)
           |> assign(:failed_cursor, nil)
           |> prune_selected_ids()
           |> refresh_state()}

        :unavailable ->
          {:noreply,
           socket
           |> assign(:read_error, :partial)
           |> assign(:failed_cursor, socket.assigns.next_cursor)
           |> refresh_state()}
      end
    end
  end

  def handle_event("retry-read", _params, %{assigns: %{read_error: :partial}} = socket) do
    cursor = socket.assigns.failed_cursor

    opts =
      query_opts(
        socket.assigns.filter,
        cursor,
        socket.assigns.limit,
        Map.get(socket.assigns, :current_owner_scope)
      )

    case read_page(socket.assigns.query_module, opts) do
      {:ok, {rows, next_cursor}} ->
        merged_rows = socket.assigns.rows ++ rows

        {:noreply,
         socket
         |> assign(:rows, merged_rows)
         |> assign(:next_cursor, next_cursor)
         |> assign(:has_loaded_cursor_page, true)
         |> assign(:read_error, nil)
         |> assign(:failed_cursor, nil)
         |> prune_selected_ids()
         |> refresh_state()}

      :unavailable ->
        {:noreply, socket}
    end
  end

  def handle_event("retry-read", _params, socket) do
    {:noreply,
     socket
     |> reload(socket.assigns.params,
       reset_selection?: true,
       params_signature: socket.assigns.params_signature
     )
     |> refresh_state()}
  end

  def handle_event("toggle-row", %{"id" => row_id}, socket) do
    {:noreply, assign(socket, :selected_ids, toggle_id(socket.assigns.selected_ids, row_id))}
  end

  def handle_event("toggle-all", _params, socket) do
    visible_ids = visible_row_ids(socket)

    selected_ids =
      if all_visible_selected?(socket) do
        Enum.reduce(visible_ids, socket.assigns.selected_ids, &MapSet.delete(&2, &1))
      else
        Enum.reduce(visible_ids, socket.assigns.selected_ids, &MapSet.put(&2, &1))
      end

    {:noreply, assign(socket, :selected_ids, selected_ids)}
  end

  def handle_event("bulk-action", _params, socket) do
    # Do NOT mutate selection here — notify the parent LiveView so it owns the side
    # effect (confirm + action). Standard LiveComponent→parent message pattern.
    send(
      self(),
      {:data_table_bulk_action, socket.assigns.bulk_action_event,
       MapSet.to_list(socket.assigns.selected_ids)}
    )

    {:noreply, socket}
  end

  def handle_event("load-newer", _params, socket) do
    socket =
      socket
      |> reload(socket.assigns.params,
        reset_selection?: false,
        params_signature: socket.assigns.params_signature
      )
      |> assign(:newer_count, 0)
      |> refresh_state()

    if is_nil(socket.assigns.read_error) and socket.assigns[:rows_reloaded_message] do
      send(self(), socket.assigns.rows_reloaded_message)
    end

    {:noreply, socket}
  end

  def handle_event("retry-poll", _params, socket) do
    {:noreply, socket |> poll_newer() |> refresh_state()}
  end

  slot(:list_status)
  slot(:loading_identity)
  attr(:show_list_status_on_initial_error, :boolean, default: false)

  @impl true
  def render(assigns) do
    ~H"""
    <section
      id={@id}
      class="ax-data-table"
      data-role="data-table"
      data-phase191-focus="data-table"
      data-component-group="table-empty-loading-error-pagination"
      data-ax-list={@list_id}
      data-ax-state={@list_state}
      data-ax-empty-reason={empty_reason_marker(@list_state, @empty_reason)}
      aria-busy={@render_loading_fixture && "true"}
    >
      <header :if={@render_filter_toolbar} class="ax-data-table-header">
        <.filter_toolbar
          id={@id}
          filter_fields={@filter_fields}
          filter_params={@filter_params}
          filter_submit_label={@filter_submit_label}
          path={@path}
          clear_href={@clear_href}
          clear_visible={any_filter_active?(@filter_params)}
        />
      </header>

      <div
        :if={@newer_count > 0}
        class="ax-card ax-data-table-poll-banner"
        data-role="poll-banner"
        data-poll-ms={@poll_interval_ms}
      >
        <p class="ax-body"><%= "#{@newer_count} new rows - click to load" %></p>
        <button
          type="button"
          phx-click="load-newer"
          phx-target={@myself}
          class="ax-button ax-button-secondary"
          data-role="load-newer"
          data-phase191-focus="load-newer"
        >
          Load newer rows
        </button>
      </div>

      <FlashGroup.notice
        :if={@poll_error?}
        kind={:warning}
        role="alert"
        data-role="poll-read-error"
        message="Could not check for newer rows. The rows shown remain available, and polling will retry automatically."
      >
        <:actions>
          <button type="button" phx-click="retry-poll" phx-target={@myself} class="ax-button ax-button-secondary ax-button-sm" data-role="retry-poll">
            Retry check
          </button>
        </:actions>
      </FlashGroup.notice>

      <div
        :if={(@list_status != [] and
          (@read_error != :initial or @show_list_status_on_initial_error)) or
          (@render_rows and @selectable)}
        class={["ax-data-table-list-status", (@render_rows and @selectable) && "ax-data-table-list-status-with-selection"]}
        data-role="list-status"
      >
        <%= render_slot(@list_status, %{
          visible_count: length(@rows),
          result_count: @result_count,
          list_state: @list_state
        }) %>
        <div :if={@render_rows and @selectable} class="ax-data-table-selection" data-role="selection-bar">
          <div class="ax-data-table-selection-count">
            <.select_visible_checkbox
              mobile
              checked={all_visible_selected?(assigns)}
              label={toggle_all_label(assigns)}
              target={@myself}
            />
            <p
              class={["ax-body-sm", MapSet.size(@selected_ids) == 0 && "ax-visually-hidden"]}
              data-phase191-focus="selection-status"
              role="status"
              aria-live="polite"
              data-role="selected-count"
            ><%= "#{MapSet.size(@selected_ids)} selected" %></p>
          </div>
          <button
            :if={@bulk_action_event && MapSet.size(@selected_ids) > 0}
            type="button"
            phx-click="bulk-action"
            phx-target={@myself}
            class="ax-button ax-button-primary"
            data-role="bulk-action"
          >
            <%= @bulk_action_label %>
          </button>
        </div>
      </div>

      <EmptyState.empty_state
        :if={@read_error == :initial}
        icon={:exclamation_triangle}
        title={@unavailable_title}
        body={@unavailable_copy}
        class="ax-card ax-data-table-read-error"
        data-role="unavailable-state"
        role="alert"
      >
        <:actions>
          <button type="button" phx-click={if !@static_preview?, do: "retry-read"} phx-target={if !@static_preview?, do: @myself} disabled={@static_preview?} class="ax-button ax-button-secondary" data-role="retry-read">
            <%= @unavailable_action_label %>
          </button>
        </:actions>
      </EmptyState.empty_state>

      <FlashGroup.notice
        :if={@read_error == :partial}
        kind={:warning}
        role="alert"
        data-role="partial-read-error"
        message={@partial_load_copy}
      >
        <:actions>
          <button type="button" phx-click="retry-read" phx-target={@myself} class="ax-button ax-button-secondary ax-button-sm" data-role="retry-read">
            Retry loading remaining rows
          </button>
        </:actions>
      </FlashGroup.notice>

      <div :if={@render_loading_fixture} class="ax-data-table-loading" data-role="loading-skeleton">
        <p class="ax-visually-hidden" role="status"><%= @loading_label %></p>

        <div class="ax-card ax-data-table-shell ax-data-table-skeleton-shell" aria-hidden="true">
          <table class={["ax-data-table-grid", Enum.any?(@columns, &Map.has_key?(&1, :width)) && "ax-data-table-grid-fixed"]}>
          <colgroup :if={Enum.any?(@columns, &Map.has_key?(&1, :width))}>
            <col :if={@selectable} class="ax-data-table-select-column" />
            <col :for={column <- @columns} data-width={column[:width]} />
          </colgroup>
            <caption :if={@table_caption} class="ax-visually-hidden"><%= @table_caption %></caption>
            <thead>
              <tr>
                <th :if={@selectable} scope="col" class="ax-label ax-data-table-select-cell"><span class="ax-visually-hidden">Select</span></th>
                <th :for={column <- @columns} scope="col" class="ax-label"><%= column_label(column) %></th>
              </tr>
            </thead>
            <tbody>
              <tr :for={row_index <- 1..3} data-skeleton-row={row_index}>
                <td :if={@selectable} class="ax-data-table-select-cell">
                  <span class="ax-skeleton ax-data-table-skeleton-check" aria-hidden="true"></span>
                </td>
                <td :for={{_column, column_index} <- Enum.with_index(@columns)}>
                  <%= if column_index == 0 and @loading_identity != [] do %>
                    <%= render_slot(@loading_identity) %>
                  <% else %>
                    <span class={["ax-skeleton ax-data-table-skeleton-cell", skeleton_width_class(column_index)]}></span>
                  <% end %>
                </td>
              </tr>
            </tbody>
          </table>
        </div>

        <div class="ax-data-table-cards ax-data-table-skeleton-cards" aria-hidden="true">
          <article :for={row_index <- 1..2} class="ax-card ax-data-table-card ax-data-table-skeleton-card" data-skeleton-card={row_index}>
            <header class="ax-data-table-card-header">
              <div>
                <%= if @loading_identity == [] do %>
                  <span class="ax-skeleton ax-data-table-skeleton-eyebrow"></span>
                  <span class="ax-skeleton ax-data-table-skeleton-title"></span>
                <% else %>
                  <%= render_slot(@loading_identity) %>
                <% end %>
              </div>
            </header>
            <dl class="ax-data-table-card-fields">
              <%= if @loading_identity == [] do %>
                <div :for={_ <- 1..3} class="ax-data-table-card-field">
                  <dt><span class="ax-skeleton ax-data-table-skeleton-label"></span></dt>
                  <dd><span class="ax-skeleton ax-data-table-skeleton-value"></span></dd>
                </div>
              <% else %>
                <div :for={field <- card_fields(@card_fields, @columns, @card_title)} class="ax-data-table-card-field">
                  <dt class="ax-label"><%= column_label(field) %></dt>
                  <dd class="ax-body"><span class="ax-skeleton ax-data-table-skeleton-value"></span></dd>
                </div>
              <% end %>
            </dl>
          </article>
        </div>
      </div>

      <div :if={@render_empty_state} class="ax-card ax-empty ax-data-table-empty" data-role="empty-state">
        <Icon.icon name={:inbox} size="lg" class="ax-empty-icon ax-empty-icon-muted" />
        <div class="ax-empty-content">
          <p class="ax-empty-title"><%= @resolved_empty_title %></p>
          <p class="ax-body ax-empty-copy"><%= @resolved_empty_copy %></p>
          <.link
            :if={any_filter_active?(@filter_params) and @show_empty_clear}
            patch={@empty_action_href || @clear_href}
            class="ax-button ax-button-secondary"
            data-role="clear-filters"
            data-phase191-focus="clear-filters"
          >
            <%= @empty_action_label %>
          </.link>
        </div>
      </div>

      <div
        :if={@render_rows}
        class="ax-card ax-data-table-shell"
      >
        <table class={["ax-data-table-grid", Enum.any?(@columns, &Map.has_key?(&1, :width)) && "ax-data-table-grid-fixed"]}>
          <colgroup :if={Enum.any?(@columns, &Map.has_key?(&1, :width))}>
            <col :if={@selectable} class="ax-data-table-select-column" />
            <col :for={column <- @columns} data-width={column[:width]} />
          </colgroup>
          <caption :if={@table_caption} class="ax-visually-hidden"><%= @table_caption %></caption>
          <thead>
            <tr>
              <th :if={@selectable} scope="col" class="ax-label ax-data-table-select-cell">
                <.select_visible_checkbox
                  checked={all_visible_selected?(assigns)}
                  label={toggle_all_label(assigns)}
                  target={@myself}
                />
              </th>
              <th :for={column <- @columns} scope="col" class="ax-label"><%= column_label(column) %></th>
            </tr>
          </thead>
          <tbody>
            <tr :for={row <- @rows} id={row_dom_id(@id, row, @row_id)} data-row-id={row_identity(row, @row_id)}>
              <td :if={@selectable} class="ax-data-table-select-cell">
                <.selection_checkbox
                  id={row_identity(row, @row_id)}
                  selected={selected?(@selected_ids, row_identity(row, @row_id))}
                  target={@myself}
                  label={selection_label(@selected_ids, row, @row_id, @card_title, @columns)}
                />
              </td>
              <td :for={column <- @columns}><%= cell_value(column, row) %></td>
            </tr>
          </tbody>
        </table>
      </div>

      <div :if={@render_rows} class="ax-data-table-cards" data-role="card-list">
        <article :for={row <- @rows} class="ax-card ax-data-table-card" data-row-id={row_identity(row, @row_id)}>
          <header class="ax-data-table-card-header">
            <div>
              <p class="ax-heading"><%= card_title(@card_title, row, @columns) %></p>
            </div>
            <.selection_checkbox
              :if={@selectable}
              id={row_identity(row, @row_id)}
              selected={selected?(@selected_ids, row_identity(row, @row_id))}
              target={@myself}
              label={selection_label(@selected_ids, row, @row_id, @card_title, @columns)}
            />
          </header>

          <dl class="ax-data-table-card-fields">
            <div :for={field <- card_fields(@card_fields, @columns, @card_title)} class="ax-data-table-card-field">
              <dt class="ax-label"><%= column_label(field) %></dt>
              <dd class="ax-body"><%= cell_value(field, row) %></dd>
            </div>
          </dl>
        </article>
      </div>

      <footer
        :if={@render_rows && (@render_pagination_summary || @next_cursor)}
        id={@id <> "-scroll-container"}
        class="ax-data-table-footer"
        phx-hook={if @static_preview?, do: nil, else: "Pagination"}
        data-pagination-target={if @static_preview?, do: nil, else: @myself}
        data-pagination-cursor={if @static_preview?, do: nil, else: @next_cursor}
        data-pagination-error={if @static_preview?, do: nil, else: if(@read_error, do: "true", else: "false")}
      >
        <p class="ax-data-table-pagination-status" data-role="pagination-status" role="status" aria-live="polite" aria-atomic="true">
          <span :if={@render_pagination_summary} data-role="pagination-progress"><%= pagination_progress(length(@rows), @row_label, @total_count) %></span>
          <span :if={@render_pagination_summary && !@next_cursor} data-role="end-of-list">End of list</span>
          <span :if={@next_cursor && !@read_error && !@static_preview?} class="ax-data-table-scroll-hint">Scroll for more</span>
          <span class="ax-data-table-pagination-loading">Loading more <%= elem(@row_label, 1) %>…</span>
        </p>
        <button
          :if={@next_cursor && !@read_error && !@static_preview?}
          type="button"
          phx-click="load-more"
          phx-target={@myself}
          phx-disable-with={"Loading more #{elem(@row_label, 1)}…"}
          class="ax-button ax-button-secondary ax-data-table-manual-load"
          data-role="load-more"
          data-phase191-focus="load-more"
        >
          Load more
        </button>
        <div
          :if={@next_cursor && !@read_error && !@static_preview?}
          class="ax-data-table-scroll-boundary"
          data-role="viewport-sentinel"
          aria-hidden="true"
        />
      </footer>
    </section>
    """
  end

  attr(:mobile, :boolean, default: false)
  attr(:checked, :boolean, required: true)
  attr(:label, :string, required: true)
  attr(:target, :any, required: true)

  defp select_visible_checkbox(assigns) do
    ~H"""
    <label class={if @mobile, do: "ax-field-inline ax-data-table-card-selection", else: "ax-data-table-row-selection"}>
      <input
        type="checkbox"
        class="ax-checkbox ax-checkbox-compact"
        phx-click="toggle-all"
        phx-target={@target}
        checked={@checked}
        data-role={if @mobile, do: "toggle-all-mobile", else: "toggle-all"}
        data-phase191-focus={if @mobile, do: "toggle-all-mobile", else: "toggle-all"}
        aria-label={@label}
      />
      <span :if={@mobile}><%= if @checked, do: "Clear visible", else: "Select visible" %></span>
    </label>
    """
  end

  defp selection_checkbox(assigns) do
    ~H"""
    <label class="ax-data-table-row-selection">
      <input
        type="checkbox"
        class="ax-checkbox ax-checkbox-compact"
        phx-click="toggle-row"
        phx-value-id={@id}
        phx-target={@target}
        checked={@selected}
        data-role="toggle-row"
        data-row-id={@id}
        data-phase191-focus="toggle-row"
        aria-label={@label}
      />
    </label>
    """
  end

  attr(:label, :string, required: true)
  attr(:items, :list, required: true)
  attr(:static_preview?, :boolean, default: false)

  def view_filter(assigns) do
    ~H"""
    <div class="ax-data-table-filter">
      <span class="ax-label" aria-hidden="true">View</span>
      <.view_nav label={@label} items={@items} variant={:segmented} static_preview?={@static_preview?} />
    </div>
    """
  end

  attr(:label, :string, required: true)
  attr(:items, :list, required: true)
  attr(:variant, :atom, values: [:tabs, :segmented], default: :tabs)
  attr(:static_preview?, :boolean, default: false)

  def view_nav(assigns) do
    ~H"""
    <nav
      class={["ax-list-view-nav", @variant == :segmented && "ax-segmented ax-segmented-flat"]}
      aria-label={@label}
      data-ax-view-nav
      data-static-preview={if @static_preview?, do: "view-nav"}
      inert={@static_preview?}
    >
      <span
        :for={item <- @items}
        :if={@static_preview?}
        data-view-item
        class={view_item_class(@variant, item)}
        aria-current={if item.current, do: "page"}
      >
        <%= item.label %>
      </span>
      <.link
        :for={item <- @items}
        :if={!@static_preview?}
        patch={item.href}
        class={view_item_class(@variant, item)}
        aria-current={if item.current, do: "page"}
      >
        <%= item.label %>
      </.link>
    </nav>
    """
  end

  defp view_item_class(:segmented, item),
    do: ["ax-segmented-option", item.current && "ax-segmented-option-active"]

  defp view_item_class(:tabs, _item), do: nil

  attr(:value, :string, required: true)
  attr(:detail, :string, default: nil)

  def value_cell(assigns) do
    ~H"""
    <span class="ax-data-table-value">
      <span><%= @value %></span>
      <span :if={@detail} class="ax-data-table-value-detail"><%= @detail %></span>
    </span>
    """
  end

  attr(:id, :string, required: true)
  attr(:filter_fields, :list, default: [])
  attr(:filter_params, :map, default: %{})
  attr(:filter_event, :any, default: "data_table_filter")
  attr(:filter_submit_label, :string, default: nil)
  attr(:path, :string, required: true)
  attr(:clear_href, :string, default: nil)
  attr(:clear_filters_patch, :string, default: nil)
  attr(:clear_visible, :any, default: nil)
  attr(:show_clear?, :boolean, default: true)
  attr(:clear_label, :string, default: nil)
  attr(:preserve_params, :map, default: %{})
  attr(:secondary_label, :string, default: "More filters")
  attr(:static_preview?, :boolean, default: false)
  attr(:compact, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:filters_open, :boolean, default: nil)
  slot(:primary_controls)

  def filter_toolbar(assigns) do
    assigns =
      assigns
      |> assign(
        :filter_submit_label,
        assigns.filter_submit_label || Copy.data_table_filter_submit_label()
      )
      |> assign(:clear_href, assigns.clear_href || assigns.clear_filters_patch || assigns.path)
      |> assign(
        :clear_visible,
        case assigns.clear_visible do
          value when is_boolean(value) -> value
          _ -> any_filter_active?(assigns.filter_params)
        end
      )
      |> assign(
        :primary_filter_fields,
        Enum.reject(assigns.filter_fields, &Map.get(&1, :secondary, false))
      )
      |> assign(
        :secondary_filter_fields,
        Enum.filter(assigns.filter_fields, &Map.get(&1, :secondary, false))
      )

    ~H"""
    <form
      phx-change={unless @static_preview?, do: @filter_event}
      phx-submit={unless @static_preview?, do: @filter_event}
      data-static-preview={if @static_preview?, do: "filter-toolbar"}
      class={["ax-data-table-filters", @compact && "ax-data-table-filters-compact", @class]}
      data-role="filter-form"
      data-phase191-focus="filter-form"
    >
      <div class="ax-data-table-filter-primary" data-role="filter-primary">
        <.filter_field
          :for={field <- @primary_filter_fields}
          id={field_id(@id, field)}
          field={field}
          value={Map.get(@filter_params, field_param(field))}
          static_preview?={@static_preview?}
        />
        <%= render_slot(@primary_controls) %>
        <.link
          :if={@show_clear? && @clear_visible}
          patch={@clear_href}
          inert={@static_preview?}
          class="ax-button ax-button-ghost ax-data-table-filter-clear"
          data-ax-clear-all
          data-role="clear-filters"
          data-phase191-focus="clear-filters"
        >
          <%= @clear_label || "Reset filters" %>
        </.link>
        <span
          :if={@show_clear? && !@clear_visible}
          class="ax-button ax-button-ghost ax-data-table-filter-clear ax-data-table-filter-clear-placeholder"
          aria-hidden="true"
          role="presentation"
        >
          <%= @clear_label || "Reset filters" %>
        </span>
      </div>
      <details
        :if={@secondary_filter_fields != []}
        id={"#{@id}-filter-secondary"}
        class="ax-data-table-filter-disclosure"
        phx-hook={if @static_preview?, do: nil, else: "PreserveDisclosure"}
        open={if is_nil(@filters_open), do: @static_preview?, else: @filters_open}
        data-preserve-focus
      >
        <summary aria-controls={"#{@id}-filter-secondary-content"}>
          <%= @secondary_label %>
          <Icon.icon name={:chevron_down} size="sm" class="ax-filter-disclosure-chevron" />
        </summary>
        <div id={"#{@id}-filter-secondary-content"} class="ax-data-table-filter-secondary">
          <.filter_field
            :for={field <- @secondary_filter_fields}
            id={field_id(@id, field)}
            field={field}
            value={Map.get(@filter_params, field_param(field))}
            static_preview?={@static_preview?}
          />
        </div>
      </details>
      <div :for={{key, value} <- @filter_params} :if={!field_defined?(@filter_fields, key)}>
        <input type="hidden" name={key} value={value} />
      </div>
      <div :for={{key, value} <- @preserve_params} :if={!field_defined?(@filter_fields, key)}>
        <input type="hidden" name={key} value={value} />
      </div>
      <%!-- Instant-apply toolbar: phx-change submits on every edit (text debounced
            300ms), so the primary Apply button is hidden but kept for keyboard submit
            and the data-phase191-focus contract. --%>
      <button
        type="submit"
        disabled={@static_preview?}
        class="ax-visually-hidden"
        data-phase191-focus="filter-submit"
        tabindex="-1"
      >
        <%= @filter_submit_label %>
      </button>
    </form>
    """
  end

  attr(:id, :string, required: true)
  attr(:field, :map, required: true)
  attr(:value, :any, default: nil)
  attr(:static_preview?, :boolean, default: false)

  def filter_field(assigns) do
    default_type = if field_param(assigns.field) == "q", do: :search, else: :text
    field = Map.put_new(assigns.field, :type, default_type)
    assigns = assign(assigns, field: field, type: field.type)

    ~H"""
    <div
      class={["ax-data-table-filter", filter_field_class(@field)]}
      inert={@static_preview? && @type != :checkbox_group}
    >
      <label :if={@type not in [:checkbox_group, :segmented]} for={@id} class="ax-label"><%= field_label(@field) %></label>
      <span :if={@type == :segmented} class="ax-label" aria-hidden="true"><%= field_label(@field) %></span>
      <div class={@type in [:search, :select] && "ax-filter-field-control"}>
        <Icon.icon :if={@type == :search} name={:search} size="sm" class="ax-filter-field-search-icon" />
        <.filter_input id={@id} field={@field} value={@value} focus_key={field_param(@field)} static_preview?={@static_preview?} />
        <Icon.icon :if={@type == :select} name={:chevron_down} size="sm" class="ax-filter-field-select-icon" />
      </div>
    </div>
    """
  end

  attr(:field, :map, required: true)
  attr(:id, :string, required: true)
  attr(:value, :any, default: nil)
  attr(:focus_key, :string, required: true)
  attr(:static_preview?, :boolean, default: false)

  defp filter_input(%{field: %{type: :select} = field} = assigns) do
    assigns =
      assigns
      |> assign(:options, Map.get(field, :options, []))
      |> assign(:all_label, Map.get(field, :all_label, "All"))

    ~H"""
    <select id={@id} name={field_param(@field)} class="ax-select" data-phase191-focus={"filter-#{@focus_key}"}>
      <option value=""><%= @all_label %></option>
      <option
        :for={option <- @options}
        value={option_value(option)}
        selected={option_selected?(@value, option)}
        disabled={option_disabled?(option) and not option_selected?(@value, option)}
      >
        <%= option_label(option) %>
      </option>
    </select>
    """
  end

  defp filter_input(%{field: %{type: :datalist} = field} = assigns) do
    assigns =
      assigns
      |> assign(:options, Map.get(field, :options, []))
      |> assign(:list_id, "#{assigns.id}-datalist")

    ~H"""
    <input
      id={@id}
      type="text"
      name={field_param(@field)}
      value={@value}
      list={@list_id}
      placeholder={@field[:placeholder]}
      class="ax-input"
      autocomplete="off"
      phx-debounce="300"
      data-phase191-focus={"filter-#{@focus_key}"}
    />
    <datalist id={@list_id}>
      <option :for={option <- @options} value={option_value(option)}><%= option_label(option) %></option>
    </datalist>
    """
  end

  defp filter_input(%{field: %{type: :segmented} = field} = assigns) do
    assigns = assign(assigns, :options, Map.get(field, :options, []))

    ~H"""
    <div
      class="ax-segmented ax-segmented-flat"
      role="radiogroup"
      aria-label={field_label(@field)}
      data-phase191-focus={"filter-#{@focus_key}"}
    >
      <label :for={option <- @options} class={["ax-segmented-option", option_selected?(@value, option) && "ax-segmented-option-active"]}>
        <input
          type="radio"
          name={field_param(@field)}
          value={option_value(option)}
          checked={option_selected?(@value, option)}
          class="ax-visually-hidden"
        />
        <span><%= option_label(option) %></span>
      </label>
    </div>
    """
  end

  defp filter_input(%{field: %{type: :checkbox}} = assigns) do
    ~H"""
    <input type="hidden" name={field_param(@field)} value="" />
    <input
      id={@id}
      type="checkbox"
      name={field_param(@field)}
      value="true"
      checked={@value in [true, "true", "1", 1]}
      class="ax-checkbox"
      data-phase191-focus={"filter-#{@focus_key}"}
    />
    """
  end

  defp filter_input(%{field: %{type: :checkbox_group} = field} = assigns) do
    assigns =
      assigns
      |> assign(:options, Map.get(field, :options, []))
      |> assign(:selected_values, selected_values(assigns.value))

    assigns =
      assign(
        assigns,
        :selection_label,
        case Enum.filter(
               assigns.options,
               &(to_string(option_value(&1)) in assigns.selected_values)
             ) do
          [] -> "All statuses"
          selected when length(selected) <= 2 -> Enum.map_join(selected, ", ", &option_label/1)
          selected -> "#{length(selected)} selected"
        end
      )

    ~H"""
    <span id={@id <> "-label"} class="ax-label"><%= field_label(@field) %></span>
    <details
      id={@id <> "-picker"}
      class="ax-multi-select"
      data-disclosure-dismiss
      phx-hook={if @static_preview?, do: nil, else: "PreserveDisclosure"}
    >
      <summary aria-labelledby={@id <> "-label " <> @id <> "-selection"}>
        <span id={@id <> "-selection"}><%= @selection_label %></span>
        <Icon.icon name={:chevron_down} size="sm" />
      </summary>
      <fieldset class="ax-data-table-checkbox-group" data-filter-group={field_param(@field)} inert={@static_preview?}>
        <legend class="ax-visually-hidden"><%= field_label(@field) %></legend>
        <label :for={{option, index} <- Enum.with_index(@options)} class="ax-field-inline">
          <input
            id={"#{@id}-#{index}"}
            type="checkbox"
            name={"#{field_param(@field)}[]"}
            value={option_value(option)}
            checked={to_string(option_value(option)) in @selected_values}
            class="ax-checkbox"
            data-phase191-focus={"filter-#{@focus_key}-#{index}"}
          />
          <span><%= option_label(option) %></span>
        </label>
        <input type="hidden" name={"#{field_param(@field)}[]"} value="" />
      </fieldset>
    </details>
    """
  end

  defp filter_input(%{field: %{type: :date}} = assigns) do
    ~H"""
    <input
      id={@id}
      type="date"
      name={field_param(@field)}
      value={@value}
      class="ax-input"
      data-phase191-focus={"filter-#{@focus_key}"}
    />
    """
  end

  defp filter_input(assigns) do
    assigns =
      assign(
        assigns,
        :placeholder,
        Map.get(assigns.field, :placeholder, field_label(assigns.field))
      )

    ~H"""
    <input
      id={@id}
      type={if(Map.get(@field, :type) == :search, do: "search", else: "text")}
      name={field_param(@field)}
      value={@value}
      class="ax-input"
      placeholder={@placeholder}
      phx-debounce="300"
      data-phase191-focus={"filter-#{@focus_key}"}
    />
    """
  end

  defp reload(socket, params, opts) do
    filter = socket.assigns.query_module.decode_filter(params)
    filter_params = socket.assigns.query_module.encode_filter(filter) |> stringify_map()
    cursor = Map.get(params, "cursor") || Map.get(params, :cursor)

    query_opts =
      query_opts(
        filter,
        cursor,
        socket.assigns.limit,
        Map.get(socket.assigns, :current_owner_scope)
      )

    socket =
      socket
      |> assign(:params_signature, Keyword.fetch!(opts, :params_signature))
      |> assign(:params, params)
      |> assign(:filter, filter)
      |> assign(:filter_params, filter_params)
      |> assign(:newer_count, 0)
      |> assign(:read_error, nil)
      |> assign(:failed_cursor, nil)
      |> maybe_reset_selection(opts)

    case read_page(socket.assigns.query_module, query_opts) do
      {:ok, {rows, next_cursor}} ->
        socket
        |> assign(:rows, rows)
        |> assign(:next_cursor, next_cursor)
        |> prune_selected_ids()

      :unavailable ->
        socket
        |> assign(:rows, [])
        |> assign(:next_cursor, nil)
        |> assign(:read_error, :initial)
        |> assign(:selected_ids, MapSet.new())
    end
  end

  defp read_page(query_module, opts) do
    try do
      case query_module.list(opts) do
        {:error, %DBConnection.ConnectionError{}} -> :unavailable
        page -> {:ok, page}
      end
    rescue
      _error in DBConnection.ConnectionError -> :unavailable
    end
  end

  defp maybe_reset_selection(socket, opts) do
    if Keyword.get(opts, :reset_selection?, false) do
      assign(socket, :selected_ids, MapSet.new())
    else
      socket
    end
  end

  defp prune_selected_ids(socket) do
    assign(
      socket,
      :selected_ids,
      MapSet.intersection(socket.assigns.selected_ids, MapSet.new(visible_row_ids(socket)))
    )
  end

  defp visible_row_ids(source) do
    assigns = extract_assigns(source)
    Enum.map(assigns.rows, &row_identity(&1, assigns.row_id))
  end

  defp all_visible_selected?(source) do
    assigns = extract_assigns(source)
    ids = visible_row_ids(assigns)
    ids != [] and Enum.all?(ids, &MapSet.member?(assigns.selected_ids, &1))
  end

  defp toggle_all_label(assigns) do
    action = if all_visible_selected?(assigns), do: "Clear visible", else: "Select visible"
    "#{action} #{assigns.resource_plural}"
  end

  defp selected?(selected_ids, row_id), do: MapSet.member?(selected_ids, to_string(row_id))

  defp selection_label(selected_ids, row, row_id, card_title, columns) do
    action = if selected?(selected_ids, row_identity(row, row_id)), do: "Selected", else: "Select"
    "#{action} #{row_accessible_name(row, row_id, card_title, columns)}"
  end

  defp row_accessible_name(row, row_id, card_title, columns) do
    case card_title(card_title, row, columns) do
      value when is_binary(value) -> value
      value when is_atom(value) -> Atom.to_string(value)
      value when is_integer(value) -> Integer.to_string(value)
      value when is_float(value) -> :erlang.float_to_binary(value, [:compact])
      _value -> row_identity(row, row_id)
    end
  end

  defp toggle_id(selected_ids, row_id) do
    row_id = to_string(row_id)

    if MapSet.member?(selected_ids, row_id) do
      MapSet.delete(selected_ids, row_id)
    else
      MapSet.put(selected_ids, row_id)
    end
  end

  defp poll_newer(socket) do
    case top_cursor(socket) do
      nil ->
        socket
        |> assign(:newer_count, 0)
        |> assign(:poll_error?, false)

      cursor ->
        opts =
          query_opts(
            socket.assigns.filter,
            cursor,
            nil,
            Map.get(socket.assigns, :current_owner_scope)
          )
          |> Keyword.delete(:limit)

        try do
          case socket.assigns.query_module.count_newer_than(opts) do
            {:error, %DBConnection.ConnectionError{}} ->
              assign(socket, :poll_error?, true)

            count ->
              socket
              |> assign(:newer_count, count)
              |> assign(:poll_error?, false)
          end
        rescue
          _error in DBConnection.ConnectionError -> assign(socket, :poll_error?, true)
        end
    end
  end

  defp top_cursor(socket) do
    case socket.assigns.rows do
      [row | _rest] ->
        AccrueAdmin.Queries.Cursor.encode(
          Map.fetch!(row, socket.assigns.cursor_field),
          row_identity(row, socket.assigns.row_id)
        )

      [] ->
        nil
    end
  end

  defp maybe_schedule_poll(socket) do
    if connected?(socket) and socket.assigns.enable_polling and
         socket.assigns.poll_interval_ms > 0 do
      Phoenix.LiveView.send_update_after(
        self(),
        __MODULE__,
        [id: socket.assigns.id, action: :poll],
        socket.assigns.poll_interval_ms
      )
    end

    socket
  end

  defp loading_fixture?(assigns, previous) do
    cond do
      Map.has_key?(assigns, :loading_fixture) ->
        Map.get(assigns, :loading_fixture) == true

      Map.has_key?(assigns, :loading_state?) ->
        Map.get(assigns, :loading_state?) == true

      true ->
        previous[:loading_fixture] == true
    end
  end

  defp loading_fixture_enabled?(assigns) do
    assigns[:loading_fixture] == true and assigns[:list_state] == "loading-skeleton"
  end

  defp clear_href(assigns, previous) do
    if Enum.any?(
         [:clear_href, :clear_filters_patch, :clear_all_href, :path],
         &Map.has_key?(assigns, &1)
       ) do
      Map.get(assigns, :clear_href) ||
        Map.get(assigns, :clear_filters_patch) ||
        Map.get(assigns, :clear_all_href) ||
        Map.get(assigns, :path) ||
        previous[:clear_href]
    else
      previous[:clear_href]
    end
  end

  defp normalize_marker(nil), do: nil
  defp normalize_marker(""), do: nil
  defp normalize_marker(value) when is_atom(value), do: Atom.to_string(value)
  defp normalize_marker(value) when is_binary(value), do: value
  defp normalize_marker(value), do: to_string(value)

  defp empty_reason_marker(list_state, empty_reason)
       when list_state in ["first-run-empty", "filtered-empty"],
       do: empty_reason

  defp empty_reason_marker(_list_state, _empty_reason), do: nil

  defp skeleton_width_class(index) do
    case rem(index, 3) do
      0 -> "ax-data-table-skeleton-cell-wide"
      1 -> "ax-data-table-skeleton-cell-medium"
      _ -> "ax-data-table-skeleton-cell-narrow"
    end
  end

  defp normalize_positive(value, _fallback) when is_integer(value) and value > 0, do: value
  defp normalize_positive(_value, fallback), do: fallback

  defp pagination_progress(count, {_singular, plural}, total)
       when is_integer(total) and total >= count do
    "#{count} of #{total} #{plural} loaded"
  end

  defp pagination_progress(count, {singular, plural}, _total) do
    "#{count} #{if count == 1, do: singular, else: plural} loaded"
  end

  defp query_opts(filter, cursor, limit, nil) do
    [filter: filter, cursor: cursor, limit: limit]
  end

  defp query_opts(filter, cursor, limit, owner_scope) do
    [filter: filter, cursor: cursor, limit: limit, owner_scope: owner_scope]
  end

  defp stringify_map(map) do
    Map.new(map, fn {key, value} -> {to_string(key), stringify_value(value)} end)
  end

  defp stringify_value(value) when is_atom(value), do: Atom.to_string(value)
  defp stringify_value(value), do: value

  defp signature(params), do: params |> Enum.sort() |> :erlang.term_to_binary()

  defp cursor_present?(params),
    do: not is_nil(Map.get(params, "cursor") || Map.get(params, :cursor))

  # True when any filter param carries a value — distinguishes "filtered to zero"
  # (offer Clear filters) from a genuinely empty first-use list.
  defp any_filter_active?(filter_params) when is_map(filter_params) do
    Enum.any?(filter_params, fn {_key, value} -> value not in [nil, ""] end)
  end

  defp any_filter_active?(_filter_params), do: false

  defp field_id(table_id, field), do: "#{table_id}-filter-#{field_param(field)}"
  defp field_param(field), do: Map.get(field, :param, Map.get(field, :id) |> to_string())
  defp field_label(field), do: Map.get(field, :label) || Map.get(field, :id) |> to_string()

  # The free-text search field (param "q", or any :text/datalist field flagged grow:
  # true) grows to fill the toolbar; categorical controls stay intrinsic width.
  defp filter_field_class(field) do
    grows? = Map.get(field, :grow, field_param(field) == "q")
    if grows?, do: "ax-data-table-filter-grow", else: nil
  end

  defp field_defined?(fields, key) do
    Enum.any?(fields, fn field -> field_param(field) == to_string(key) end)
  end

  defp option_value({value, _label}), do: value
  defp option_value(option) when is_map(option), do: Map.get(option, :value)
  defp option_value(option), do: option

  defp option_label({_value, label}), do: label

  defp option_label(option) when is_map(option),
    do: Map.get(option, :label, Map.get(option, :value))

  defp option_label(option), do: option

  defp option_selected?(value, option), do: to_string(value) == to_string(option_value(option))

  defp selected_values(value) when is_list(value), do: Enum.map(value, &to_string/1)
  defp selected_values(value) when is_binary(value), do: String.split(value, ",", trim: true)
  defp selected_values(nil), do: []
  defp selected_values(value), do: [to_string(value)]

  defp option_disabled?(option) when is_map(option), do: Map.get(option, :disabled, false) == true
  defp option_disabled?(_option), do: false

  defp column_label(column), do: Map.get(column, :label) || humanize(Map.get(column, :id))

  defp cell_value(column, row) do
    cond do
      function = Map.get(column, :render) -> function.(row)
      key = Map.get(column, :key) -> Map.get(row, key)
      id = Map.get(column, :id) -> Map.get(row, id)
      true -> nil
    end
  end

  defp row_identity(row, row_id) when is_function(row_id, 1), do: row_id.(row) |> to_string()
  defp row_identity(row, row_id), do: Map.fetch!(row, row_id) |> to_string()

  defp row_dom_id(table_id, row, row_id), do: "#{table_id}-row-#{row_identity(row, row_id)}"

  defp card_fields([], [_first_column | rest], nil), do: rest
  defp card_fields([], columns, _card_title), do: columns
  defp card_fields(card_fields, _columns, _card_title), do: card_fields

  defp card_title(nil, row, [first_column | _rest]), do: cell_value(first_column, row)
  defp card_title(nil, row, _columns), do: row_identity(row, :id)
  defp card_title(card_title, row, _columns) when is_function(card_title, 1), do: card_title.(row)
  defp card_title(card_title, row, _columns), do: cell_value(card_title, row)

  defp extract_assigns(%{assigns: assigns}), do: assigns
  defp extract_assigns(assigns), do: assigns

  defp humanize(nil), do: "Column"

  defp humanize(value) when is_atom(value) do
    value
    |> Atom.to_string()
    |> humanize()
  end

  defp humanize(value) when is_binary(value) do
    value
    |> String.replace("_", " ")
    |> String.split()
    |> Enum.map_join(" ", &String.capitalize/1)
  end
end
