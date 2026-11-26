defmodule AccrueAdmin.Live.EventsLive do
  @moduledoc false

  use Phoenix.LiveView

  import Ecto.Query

  alias Accrue.Repo

  alias AccrueAdmin.Components.{
    AppShell,
    DataTable,
    EventIcon,
    FilterChipBar,
    IdBadge,
    PageHeader,
    StatStrip,
    Timestamp
  }

  alias AccrueAdmin.Copy
  alias AccrueAdmin.Queries.Events
  alias AccrueAdmin.ScopedPath

  @impl true
  def mount(_params, session, socket) do
    admin = Map.get(session, "accrue_admin", %{})

    {:ok,
     socket
     |> assign_shell(admin)
     |> assign(:params, %{})
     |> assign(
       :current_path,
       ScopedPath.build(
         admin["mount_path"] || "/billing",
         "/events",
         socket.assigns.current_owner_scope
       )
     )
     |> assign(
       :table_path,
       ScopedPath.build(
         admin["mount_path"] || "/billing",
         "/events",
         socket.assigns.current_owner_scope
       )
     )
     |> assign(:summary, event_summary(socket.assigns.current_owner_scope))}
  end

  @impl true
  def handle_event("data_table_filter", params, socket) do
    patch_options = AccrueAdmin.DataTableNav.filter_patch_options(params)

    filter_params =
      params
      |> Map.drop(["_target", "_csrf_token"])
      |> Map.reject(fn {key, _value} ->
        is_binary(key) and String.starts_with?(key, "_unused_")
      end)

    {:noreply,
     AccrueAdmin.DataTableNav.patch_with_filters(
       socket,
       socket.assigns.table_path,
       filter_params,
       patch_options
     )}
  end

  def handle_event("retry_summary", _params, socket) do
    {:noreply, assign(socket, :summary, event_summary(socket.assigns.current_owner_scope))}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    {:noreply,
     socket
     |> assign(:params, params)
     |> assign(:summary, event_summary(socket.assigns.current_owner_scope))}
  end

  @impl true
  def render(assigns) do
    assigns =
      assigns
      |> assign_new(:storybook_dom_id_suffix, fn -> "" end)
      |> assign_new(:storybook_static_preview?, fn -> false end)
      |> assign(:events_dom_id, "events" <> (assigns[:storybook_dom_id_suffix] || ""))

    ~H"""
    <AppShell.app_shell
      brand={@brand}
      current_path={@current_path}
      dom_id_suffix={@storybook_dom_id_suffix}
      global_search_id={assigns[:storybook_global_search_id] || "global-search"}
      mount_path={@admin_mount_path}
      page_title={@page_title}
      theme={@theme}
      current_owner_scope={assigns[:current_owner_scope]}
      active_organization_name={@active_organization_name}
    >
      <section class="ax-page">
        <PageHeader.page_header
          breadcrumb_group="Audit"
          breadcrumbs={[
            %{label: Copy.billing_events_breadcrumb_events()}
          ]}
          title={Copy.events_list_heading()}
        >
          <:description>
            <p class="ax-body"><%= Copy.events_list_subtitle() %></p>
          </:description>

          <:stat_strip>
            <StatStrip.stat_strip label={Copy.billing_events_kpi_section_aria_label()}>
              <:stat
                label={Copy.billing_events_kpi_label_ledger_rows()}
                value={summary_value(@summary, :total_count)}
              />
              <:stat
                label={Copy.billing_events_kpi_label_webhook_sourced()}
                value={summary_value(@summary, :webhook_linked_count)}
              />
              <:stat
                label={Copy.billing_events_kpi_label_last_24h()}
                value={summary_value(@summary, :last_day_count)}
              />
            </StatStrip.stat_strip>
          </:stat_strip>

          <:filter_toolbar>
            <DataTable.filter_toolbar
              id={@events_dom_id}
              static_preview?={@storybook_static_preview?}
              filter_fields={event_filter_fields()}
              filter_params={filter_params(@params)}
              path={@table_path}
              preserve_params={Map.take(@params, ["view"])}
              clear_href={clear_all_href(@params, @table_path)}
              clear_visible={filter_active?(@params)}
              clear_label="Reset filters"
            />
          </:filter_toolbar>
        </PageHeader.page_header>

        <div :if={@summary == :unavailable} class="ax-card ax-data-table-unavailable" data-role="event-summary-unavailable" role="alert">
          <p class="ax-heading">Event summary unavailable</p>
          <p class="ax-body">The event history summary could not be loaded. Current evidence may be incomplete.</p>
          <button type="button" phx-click="retry_summary" class="ax-button ax-button-secondary" data-role="retry-event-summary">
            Retry summary
          </button>
        </div>

        <.live_component
          module={DataTable}
          id={@events_dom_id}
          query_module={Events}
          current_owner_scope={@current_owner_scope}
          path={@table_path}
          params={@params}
          list_id={@events_dom_id}
          static_preview?={@storybook_static_preview?}
          list_state={list_state(@params)}
          empty_reason={empty_reason(@params, @summary)}
          loading_fixture={phase197_loading_fixture?(@params)}
          loading_label={list_state_copy(:loading).heading}
          render_filter_toolbar={false}
          empty_action_label="Reset filters"
          clear_href={clear_all_href(@params, @table_path)}
          unavailable_action_label="Retry read"
          row_label={Copy.events_list_result_label_pair()}
          filter_submit_label={Copy.billing_events_apply_filters()}
          unavailable_copy="Event history is unavailable, so these results are incomplete. Retry the read to refresh them."
          partial_load_copy="More event history could not be loaded. The rows shown are incomplete. Retry to continue."
          columns={[
            %{
              id: :type,
              label: Copy.billing_events_table_column_event(),
              render: fn row -> event_cell(row, @admin_mount_path, @current_owner_scope, @params, :table, @storybook_dom_id_suffix) end
            },
            %{
              label: Copy.billing_events_table_column_subject(),
              render: fn row ->
                subject_cell(row, @admin_mount_path, @current_owner_scope, @params, :table, @storybook_dom_id_suffix)
              end
            },
            %{label: Copy.billing_events_table_column_when(), render: &when_summary(&1, :table, @storybook_dom_id_suffix)},
            %{label: Copy.billing_events_table_column_actor(), render: &actor_summary/1},
            %{label: Copy.billing_events_table_column_webhook_source(), render: &webhook_source_summary(&1, @admin_mount_path, @current_owner_scope)}
          ]}
          card_title={&event_cell(&1, @admin_mount_path, @current_owner_scope, @params, :card, @storybook_dom_id_suffix)}
          card_fields={[
            %{
              label: Copy.billing_events_table_column_subject(),
              render: fn row ->
                subject_cell(row, @admin_mount_path, @current_owner_scope, @params, :card, @storybook_dom_id_suffix)
              end
            },
            %{label: Copy.billing_events_table_column_when(), render: &when_summary(&1, :card, @storybook_dom_id_suffix)},
            %{label: Copy.billing_events_table_column_actor(), render: &actor_summary/1},
            %{label: Copy.billing_events_table_column_webhook_source(), render: &webhook_source_summary(&1, @admin_mount_path, @current_owner_scope)}
          ]}
          filter_fields={event_filter_fields()}
          empty_title={empty_title(@params, @summary)}
          empty_copy={empty_copy(@params, @summary)}
          filtered_empty_title={empty_title(@params, @summary)}
          filtered_empty_copy={empty_copy(@params, @summary)}
        >
          <:list_status :let={status}>
            <FilterChipBar.filter_chip_bar
              items={event_lens_chips(@params, @table_path)}
              label="Event view"
              compact={true}
              result_count={status.result_count}
              result_label={Copy.events_list_result_label_pair()}
              clear_all_label={Copy.data_table_clear_filters_label()}
            />
          </:list_status>
        </.live_component>
      </section>
    </AppShell.app_shell>
    """
  end

  defp assign_shell(socket, admin) do
    socket
    |> assign(:page_title, Copy.billing_events_page_title())
    |> assign(:brand, admin["brand"] || default_brand())
    |> assign(:theme, admin["theme"] || "system")
    |> assign(:csp_nonce, admin["csp_nonce"])
    |> assign(:brand_css_path, admin["brand_css_path"])
    |> assign(:assets_css_path, admin["assets_css_path"])
    |> assign(:assets_js_path, admin["assets_js_path"])
    |> assign(:admin_mount_path, admin["mount_path"] || "/billing")
    |> assign(:current_path, admin_path(admin, "/events"))
  end

  defp event_summary(owner_scope) do
    try do
      raise_fixture_read_failure!(:events_summary)
      day_ago = DateTime.add(DateTime.utc_now(), -86_400, :second)
      base_query = Events.scoped_base_query(owner_scope)

      %{
        total_count: Repo.aggregate(base_query, :count, :id),
        webhook_linked_count:
          base_query
          |> where(
            [event],
            not is_nil(event.caused_by_webhook_event_id) or event.subject_type == "WebhookEvent"
          )
          |> Repo.aggregate(:count, :id),
        admin_count:
          base_query
          |> where([event], event.actor_type == "admin")
          |> Repo.aggregate(:count, :id),
        last_day_count:
          base_query
          |> where([event], event.inserted_at >= ^day_ago)
          |> Repo.aggregate(:count, :id),
        unique_subject_types:
          base_query
          |> select([event], count(fragment("distinct ?", event.subject_type)))
          |> Repo.one()
      }
    rescue
      _error in DBConnection.ConnectionError -> :unavailable
    end
  end

  defp summary_value(:unavailable, _key), do: "Unavailable"
  defp summary_value(summary, key), do: summary |> Map.fetch!(key) |> Integer.to_string()

  defp raise_fixture_read_failure!(source) do
    if Application.get_env(:accrue_admin, :env) == :test and
         Application.get_env(:accrue_admin, :phase238_read_failure_fixture) == source do
      raise DBConnection.ConnectionError, message: "fixture database unavailable"
    end
  end

  defp event_filter_fields do
    [
      %{
        id: :q,
        label: "Search events",
        placeholder: "Event type, record ID, or person ID"
      },
      %{id: :type, label: Copy.billing_events_filter_label_event_type(), secondary: true},
      %{
        id: :actor_type,
        label: Copy.billing_events_filter_label_actor_type(),
        type: :select,
        all_label: "Anyone",
        options: [
          {"system", "App"},
          {"oban", "Background job"},
          {"admin", "Admin"},
          {"webhook", "Webhook"},
          {"user", "User"}
        ],
        secondary: true
      },
      %{
        id: :subject_type,
        label: Copy.billing_events_filter_label_subject_type(),
        type: :datalist,
        options: ["Customer", "Subscription", "Invoice", "Charge", "WebhookEvent"],
        secondary: true
      },
      %{
        id: :source_webhook_event_id,
        label: "Linked webhook ID",
        secondary: true
      }
    ]
  end

  defp filter_params(params) do
    params
    |> Events.decode_filter()
    |> Events.encode_filter()
    |> Map.new(fn {key, value} -> {to_string(key), to_string(value)} end)
  end

  defp event_lens_chips(params, table_path) do
    admin_active? = Map.get(params, "actor_type") == "admin"
    clear_href = clear_all_href(params, table_path)

    filter_chips =
      params
      |> filter_params()
      |> Enum.reject(fn {key, value} -> key == "actor_type" and value == "admin" end)
      |> Enum.map(fn {key, value} ->
        %{
          id: String.to_atom(key),
          label: filter_chip_label(key),
          value: filter_chip_value(key, value),
          tone: :slate,
          active: true,
          remove_href:
            AccrueAdmin.DataTableNav.merge_query(table_path, %{
              key => nil,
              "cursor" => nil,
              "phase197_state" => nil
            })
        }
      end)

    [
      %{
        id: :all_ledger,
        label: Copy.events_list_all_lens_label(),
        tone: if(filter_active?(params), do: :slate, else: :cobalt),
        active: true,
        href: if(filter_active?(params), do: clear_href)
      },
      %{
        id: :admin_changes,
        label: Copy.events_list_admin_changes_label(),
        tone: if(admin_active?, do: :cobalt, else: :slate),
        active: true,
        href:
          if admin_active? do
            nil
          else
            AccrueAdmin.DataTableNav.merge_query(table_path, %{
              "actor_type" => "admin",
              "cursor" => nil,
              "phase197_state" => nil
            })
          end,
        remove_href:
          if admin_active? do
            AccrueAdmin.DataTableNav.merge_query(table_path, %{
              "actor_type" => nil,
              "cursor" => nil,
              "phase197_state" => nil
            })
          end
      }
    ] ++ filter_chips
  end

  defp filter_chip_label("q"), do: "Search"
  defp filter_chip_label("type"), do: Copy.billing_events_filter_label_event_type()
  defp filter_chip_label("actor_type"), do: Copy.billing_events_filter_label_actor_type()
  defp filter_chip_label("subject_type"), do: Copy.billing_events_filter_label_subject_type()

  defp filter_chip_label("source_webhook_event_id"),
    do: Copy.billing_events_filter_label_source_webhook_id()

  defp filter_chip_label(key), do: humanize(key)

  defp filter_chip_value(_key, value), do: value

  defp clear_all_href(_params, table_path) do
    AccrueAdmin.DataTableNav.merge_query(table_path, %{
      "view" => "all",
      "q" => nil,
      "type" => nil,
      "actor_type" => nil,
      "subject_type" => nil,
      "source_webhook_event_id" => nil,
      "cursor" => nil,
      "phase197_state" => nil
    })
  end

  defp filter_active?(params), do: filter_params(params) != %{}

  defp list_state(params) do
    if phase197_loading_fixture?(params), do: "loading-skeleton", else: nil
  end

  defp empty_reason(params, summary) do
    cond do
      phase197_loading_fixture?(params) -> nil
      first_run_empty?(params, summary) -> "first-run"
      filter_active?(params) -> "filter"
      true -> nil
    end
  end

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
    if first_run_empty?(params, summary), do: :first_run_empty, else: :filtered_empty
  end

  defp list_state_copy(:filtered_empty) do
    Copy.resource_state_copy(:events, :filtered_empty)
    |> Map.put(:heading, Copy.events_list_filtered_empty_title())
    |> Map.put(:body, Copy.events_list_filtered_empty_body())
  end

  defp list_state_copy(state), do: Copy.resource_state_copy(:events, state)

  defp first_run_empty?(params, :unavailable), do: !filter_active?(params)

  defp first_run_empty?(params, summary),
    do: is_map(summary) and summary.total_count == 0 and !filter_active?(params)

  defp phase197_loading_fixture?(params) do
    Application.get_env(:accrue_admin, :env) == :test and
      Map.get(params, "phase197_state") == "loading-skeleton"
  end

  defp subject_cell(row, mount_path, owner_scope, params, surface, id_suffix) do
    record_label =
      case row.subject_type do
        "Charge" -> "Payment"
        "WebhookEvent" -> "Webhook"
        other -> other || "Record"
      end

    action_label =
      case row.subject_type do
        "Invoice" -> "View invoice"
        "Charge" -> "View payment"
        _ -> record_label
      end

    href = subject_href(row, mount_path, owner_scope, params)
    primary_action? = href && row.subject_type in ["Invoice", "Charge"]

    copy_label = String.downcase(record_label)

    assigns = %{
      label: if(href, do: action_label, else: record_label),
      value: row.subject_id,
      copy_label: copy_label,
      href: href,
      primary_action?: primary_action?,
      id: "event-record-#{surface}-#{row.id}#{id_suffix}"
    }

    ~H"""
    <DataTable.identity_cell layout="inline">
      <:primary>
        <a :if={@href} href={@href} class={if(@primary_action?, do: "ax-link ax-billing-subject-action", else: "ax-link")}><%= @label %></a>
        <span :if={!@href}><%= @label %></span>
      </:primary>
      <:secondary :if={@value}>
        <IdBadge.id_badge id={@id} id_value={@value} label={"Copy #{@copy_label} ID"} copy_label={@copy_label <> " ID"} variant="plain" />
      </:secondary>
    </DataTable.identity_cell>
    """
  end

  defp event_cell(row, mount_path, owner_scope, params, presentation, id_suffix) do
    label = Copy.billing_event_label(row.type)
    key = row.type
    list_return = scoped_events_return(mount_path, owner_scope, params)

    href =
      ScopedPath.build(mount_path, "/events/#{row.id}", owner_scope, %{"return" => list_return})

    assigns = %{
      href: href,
      label: label,
      badge_id:
        "ax-id-badge-event-type-#{row.id}#{if presentation == :card, do: "-card", else: ""}#{id_suffix}",
      event_key: key
    }

    ~H"""
    <DataTable.identity_cell label={@label}>
      <:primary>
        <.link href={@href} class="ax-link ax-event-link">
          <EventIcon.event_icon type={@event_key} />
          <span><%= @label %></span>
        </.link>
      </:primary>
      <:secondary :if={@label in ["Billing event", "Event details unavailable"] and is_binary(@event_key) and @event_key != ""}>
        <IdBadge.id_badge id={@badge_id} id_value={@event_key} label="Copy event type" copy_label="event type" variant="plain" />
      </:secondary>
    </DataTable.identity_cell>
    """
  end

  defp scoped_events_return(mount_path, owner_scope, params) do
    filter = Events.decode_filter(params) |> Events.encode_filter()
    raw = ScopedPath.build(mount_path, "/events", owner_scope, filter)
    ScopedPath.return_destination(mount_path, raw, owner_scope, nil, "/events").path
  end

  defp subject_href(%{subject_type: "Customer", subject_id: id}, mount_path, scope, _params),
    do: ScopedPath.build(mount_path, "/customers/#{id}", scope)

  defp subject_href(%{subject_type: "Subscription", subject_id: id}, mount_path, scope, _params),
    do: ScopedPath.build(mount_path, "/subscriptions/#{id}", scope)

  defp subject_href(
         %{subject_type: "Invoice", subject_id: id} = row,
         mount_path,
         scope,
         params
       )
       when is_binary(id) do
    if Map.get(row, :billing_subject_available?) do
      return_to = scoped_events_return(mount_path, scope, params)
      ScopedPath.build(mount_path, "/invoices/#{id}", scope, %{"return_to" => return_to})
    end
  end

  defp subject_href(
         %{subject_type: "Charge", subject_id: id} = row,
         mount_path,
         scope,
         params
       )
       when is_binary(id) do
    if Map.get(row, :billing_subject_available?) do
      return_to = scoped_events_return(mount_path, scope, params)
      ScopedPath.build(mount_path, "/payments/#{id}", scope, %{"return_to" => return_to})
    end
  end

  defp subject_href(%{subject_type: "WebhookEvent", subject_id: id}, mount_path, scope, _params),
    do: ScopedPath.build(mount_path, "/webhooks/#{id}", scope)

  defp subject_href(_row, _mount_path, _scope, _params), do: nil

  defp actor_summary(row) do
    assigns = %{
      label: Copy.billing_event_actor_label(row.actor_type),
      value: row.actor_id
    }

    ~H"""
    <span title={@value}><%= @label %></span>
    """
  end

  defp webhook_source_summary(
         %{subject_type: "WebhookEvent", subject_id: id, caused_by_webhook_event_id: nil},
         mount_path,
         scope
       ) do
    webhook_source_summary(%{caused_by_webhook_event_id: id}, mount_path, scope)
  end

  defp webhook_source_summary(%{caused_by_webhook_event_id: nil}, _mount_path, _scope) do
    assigns = %{}

    ~H"""
    <span title="No linked webhook" aria-label="No linked webhook">—</span>
    """
  end

  defp webhook_source_summary(%{caused_by_webhook_event_id: webhook_id}, mount_path, scope) do
    assigns = %{
      href: ScopedPath.build(mount_path, "/webhooks/#{webhook_id}", scope),
      value: webhook_id
    }

    ~H"""
    <a href={@href} title={@value} class="ax-link">View webhook</a>
    """
  end

  defp when_summary(%{inserted_at: %DateTime{} = value} = row, surface, id_suffix) do
    assigns = %{value: value, id: "event-row-timestamp-#{surface}-#{row.id}#{id_suffix}"}

    ~H"""
    <Timestamp.timestamp value={@value} id={@id} />
    """
  end

  defp when_summary(_row, _surface, _id_suffix), do: Copy.billing_events_when_unknown()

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
