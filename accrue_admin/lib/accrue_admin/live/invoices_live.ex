defmodule AccrueAdmin.Live.InvoicesLive do
  @moduledoc false

  import Ecto.Query

  use Phoenix.LiveView

  alias Accrue.Billing.{Customer, Invoice}
  alias Accrue.Repo

  alias AccrueAdmin.Components.{
    AppShell,
    DataTable,
    FilterChipBar,
    FlashGroup,
    MoneyFormatter,
    PageHeader,
    StatStrip,
    Timestamp
  }

  alias AccrueAdmin.Copy
  alias AccrueAdmin.Queries.Invoices
  alias AccrueAdmin.ScopedPath

  @default_queue_status "open,uncollectible"

  @impl true
  def mount(_params, session, socket) do
    admin = Map.get(session, "accrue_admin", %{})

    {:ok,
     socket
     |> assign_shell(admin)
     |> assign(:params, %{})
     |> assign(
       :current_path,
       scoped_path(
         admin["mount_path"] || "/billing",
         "/invoices",
         socket.assigns.current_owner_scope
       )
     )
     |> assign(
       :table_path,
       scoped_path(
         admin["mount_path"] || "/billing",
         "/invoices",
         socket.assigns.current_owner_scope
       )
     )
     |> assign(:summary, invoice_summary(socket.assigns.current_owner_scope))}
  end

  @impl true
  def handle_event("data_table_filter", params, socket) do
    patch_options = AccrueAdmin.DataTableNav.filter_patch_options(params)

    params =
      params
      |> Map.drop(["_target", "_csrf_token"])
      |> Map.reject(fn {key, _value} ->
        is_binary(key) and String.starts_with?(key, "_unused_")
      end)
      |> Map.update("status", "", fn value -> Invoices.normalize_status_selection(value) || "" end)

    params = if params["status"] == "", do: Map.put(params, "view", "all"), else: params

    {:noreply,
     AccrueAdmin.DataTableNav.patch_with_filters(
       socket,
       socket.assigns.table_path,
       params,
       patch_options
     )}
  end

  @impl true
  def handle_info(:invoice_rows_reloaded, socket) do
    {:noreply, assign(socket, :summary, invoice_summary(socket.assigns.current_owner_scope))}
  end

  @impl true
  def handle_params(%{"view" => "all"} = params, _uri, socket) do
    assign_canonical_params(socket, params)
  end

  def handle_params(params, _uri, socket) do
    if map_size(params) == 0 or map_only_scope?(params) do
      default = build_default_params(socket.assigns[:current_owner_scope], @default_queue_status)
      to = AccrueAdmin.DataTableNav.merge_query(socket.assigns.table_path, default)

      if connected?(socket) do
        {:noreply, push_patch(socket, to: to)}
      else
        {:noreply, assign(socket, :params, default)}
      end
    else
      assign_canonical_params(socket, params)
    end
  end

  @impl true
  def render(assigns) do
    filters = filter_params(assigns.params)
    storybook_static_preview? = Map.get(assigns, :storybook_static_preview?, false)

    assigns =
      assign(assigns,
        filters: filters,
        storybook_static_preview?: storybook_static_preview?,
        collection_return:
          ScopedPath.collection_return_params(
            assigns.admin_mount_path,
            "/invoices",
            assigns.current_owner_scope,
            filters,
            assigns.params["view"]
          )
      )

    ~H"""
    <AppShell.app_shell
      brand={@brand}
      current_path={@current_path}
      dom_id_suffix={assigns[:storybook_dom_id_suffix] || ""}
      global_search_id={assigns[:storybook_global_search_id] || "global-search"}
      mount_path={@admin_mount_path}
      page_title={@page_title}
      theme={@theme}
      current_owner_scope={assigns[:current_owner_scope]}
      active_organization_name={@active_organization_name}
    >
      <section class="ax-page">
        <PageHeader.page_header
          breadcrumb_group="Billing"
          breadcrumbs={[
            %{label: Copy.invoices_index_breadcrumb_invoices()}
          ]}
          title={Copy.invoices_list_heading()}
        >
          <:description>
            <p class="ax-body"><%= Copy.invoices_list_subtitle() %></p>
          </:description>

          <:stat_strip>
            <div class="ax-stack-xs">
              <p class="ax-label">All invoices in this account</p>
              <StatStrip.stat_strip label={Copy.invoices_kpi_section_aria_label()}>
                <:stat label={Copy.invoices_kpi_open_label()} value={Integer.to_string(@summary.open_count)} />
                <:stat label={Copy.invoices_kpi_paid_label()} value={Integer.to_string(@summary.paid_count)} />
                <:stat
                  label={Copy.invoices_kpi_uncollectible_label()}
                  value={Integer.to_string(@summary.uncollectible_count)}
                  tone={if @summary.uncollectible_count > 0, do: "amber"}
                />
              </StatStrip.stat_strip>
            </div>
          </:stat_strip>

        </PageHeader.page_header>

        <FlashGroup.flash_group flashes={flash_messages(@flash)} />

        <.live_component
          module={DataTable}
          row_label={Copy.invoices_list_result_label_pair()}
          id="invoices"
          query_module={Invoices}
          current_owner_scope={@current_owner_scope}
          static_preview?={@storybook_static_preview?}
          rows_reloaded_message={:invoice_rows_reloaded}
          path={@table_path}
          params={@params}
          list_id="invoices"
          list_state={list_state(@params)}
          empty_reason={empty_reason(@params, @summary)}
          loading_fixture={phase197_loading_fixture?(@params)}
          loading_label={list_state_copy(:loading).heading}
          render_filter_toolbar={false}
          show_empty_clear={false}
          clear_href={@table_path}
          columns={[
            %{width: 30, label: Copy.invoices_column_invoice(), render: &invoice_identity_cell(&1, @admin_mount_path, @current_owner_scope, @collection_return, @storybook_static_preview?)},
            %{width: 13, label: Copy.invoices_column_status(), render: &status_summary/1},
            %{width: 22, label: Copy.invoices_column_balance(), render: &balance_summary/1},
            %{width: 18, label: Copy.invoices_column_due_date(), render: &due_date_summary(&1, :table)},
            %{width: 17,
              id: :collection_method,
              label: Copy.invoices_column_collection(),
              render: &collection_method_summary/1
            }
          ]}
          card_title={&invoice_identity_cell(&1, @admin_mount_path, @current_owner_scope, @collection_return, @storybook_static_preview?)}
          card_fields={[
            %{label: Copy.invoices_column_status(), render: &status_summary/1},
            %{label: Copy.invoices_column_balance(), render: &balance_summary/1},
            %{
              id: :collection_method,
              label: Copy.invoices_column_collection(),
              render: &collection_method_summary/1
            },
            %{label: Copy.invoices_column_due_date(), render: &due_date_summary(&1, :card)}
          ]}
          filter_fields={invoice_filter_fields()}
          empty_action_href={if empty_reason(@params, @summary) == "queue", do: clear_all_href(@params, @table_path), else: @table_path}
          empty_action_label={if empty_reason(@params, @summary) == "queue", do: "View all " <> elem(Copy.invoices_list_result_label_pair(), 1), else: "Reset filters"}
          empty_title={empty_title(@params, @summary)}
          empty_copy={empty_copy(@params, @summary)}
          filtered_empty_title={empty_title(@params, @summary)}
          filtered_empty_copy={empty_copy(@params, @summary)}
        >
          <:list_status :let={status}>
            <div :if={@storybook_static_preview?} class="ax-stack-sm">
              <span
                class="ax-badge"
                aria-label="Preview only. Search and filters do not change these results."
                title="Search and filters are shown for review; they do not change these results."
                data-role="invoice-filter-preview-label"
              >Preview only</span>
              <DataTable.view_nav
                label="Invoice view"
                items={invoice_view_items(@params, @table_path)}
                static_preview?={true}
              />
              <DataTable.filter_toolbar
                id="invoices-preview"
                filter_fields={invoice_filter_fields()}
                filter_params={@filters}
                path={@table_path}
                clear_href={@table_path}
                clear_visible={false}
                preserve_params={preserved_params(@params)}
                static_preview?={true}
              />
              <FilterChipBar.filter_chip_bar
                compact={true}
                items={preview_filter_chips(@params, @table_path)}
                label="Matching invoices"
                result_count={status.result_count}
                result_label={Copy.invoices_list_matching_result_label_pair()}
              />
            </div>
            <div
              :if={!@storybook_static_preview?}
              class="ax-stack-sm"
              role="group"
              aria-label="Invoice filters, view, and results"
              data-ax-page-filter-toolbar
            >
              <DataTable.view_nav
                label="Invoice view"
                items={invoice_view_items(@params, @table_path)}
              />
              <DataTable.filter_toolbar
                id="invoices"
                filter_fields={invoice_filter_fields()}
                filter_params={@filters}
                path={@table_path}
                preserve_params={preserved_params(@params)}
                clear_href={@table_path}
                clear_visible={filter_active?(@params)}
              />
            <FilterChipBar.filter_chip_bar
              compact={true}
              items={work_queue_chips(@params, @table_path)}
              label="Invoice view"
              result_count={status.result_count}
              result_label={Copy.invoices_list_matching_result_label_pair()}
              clear_all_label={Copy.data_table_clear_filters_label()}
            />
            </div>
          </:list_status>
        </.live_component>
      </section>
    </AppShell.app_shell>
    """
  end

  defp assign_shell(socket, admin) do
    socket
    |> assign(:page_title, Copy.invoices_page_title_index())
    |> assign(:brand, admin["brand"] || default_brand())
    |> assign(:theme, admin["theme"] || "system")
    |> assign(:csp_nonce, admin["csp_nonce"])
    |> assign(:brand_css_path, admin["brand_css_path"])
    |> assign(:assets_css_path, admin["assets_css_path"])
    |> assign(:assets_js_path, admin["assets_js_path"])
    |> assign(:admin_mount_path, admin["mount_path"] || "/billing")
    |> assign(:current_path, admin_path(admin, "/invoices"))
  end

  defp invoice_summary(owner_scope) do
    invoices = scoped_invoices(owner_scope)

    %{
      total_count: Repo.aggregate(invoices, :count, :id),
      open_count: count_invoices(invoices, :open),
      paid_count: count_invoices(invoices, :paid),
      uncollectible_count: count_invoices(invoices, :uncollectible),
      void_count: count_invoices(invoices, :void)
    }
  end

  defp scoped_invoices(%{mode: :organization, organization_id: organization_id}) do
    Invoice
    |> join(:inner, [invoice], customer in Customer, on: customer.id == invoice.customer_id)
    |> where(
      [_invoice, customer],
      customer.owner_type == "Organization" and customer.owner_id == ^organization_id
    )
  end

  defp scoped_invoices(_owner_scope), do: Invoice

  defp count_invoices(query, status),
    do: query |> where([invoice], invoice.status == ^status) |> Repo.aggregate(:count, :id)

  defp invoice_identity_cell(
         row,
         mount_path,
         owner_scope,
         collection_return,
         static_preview?
       ) do
    invoice_href =
      ScopedPath.build(mount_path, "/invoices/#{row.id}", owner_scope, collection_return)

    customer_href =
      ScopedPath.build(
        mount_path,
        "/customers/#{row.customer_id}",
        owner_scope,
        collection_return
      )

    invoice_label = row.number || row.processor_id || row.id

    assigns = %{
      invoice_href: invoice_href,
      invoice_label: invoice_label,
      customer_href: customer_href,
      customer_label: customer_label(row),
      static_preview?: static_preview?
    }

    ~H"""
    <DataTable.identity_cell label={@invoice_label}>
      <:primary>
        <.link href={@invoice_href} class="ax-link" aria-label={"View invoice #{@invoice_label}"}>
          <%= @invoice_label %>
        </.link>
      </:primary>
      <:secondary>
        <span :if={@static_preview?} class="ax-record-label ax-muted" title={@customer_label}><%= @customer_label %></span>
        <.link :if={!@static_preview?} href={@customer_href} class="ax-record-label ax-muted" title={@customer_label}><%= @customer_label %></.link>
      </:secondary>
    </DataTable.identity_cell>
    """
  end

  defp customer_label(row), do: row.customer_name || row.customer_email || row.customer_id

  defp status_summary(row) do
    assigns = %{
      label: humanize(row.status),
      overdue: overdue?(row),
      uncollectible: row.status == :uncollectible
    }

    ~H"""
    <span class="ax-data-table-value">
      <span :if={!@uncollectible}><%= @label %></span>
      <AccrueAdmin.Components.StatusBadge.status_badge :if={@uncollectible} status={:warning} label={@label} tone="amber" />
      <AccrueAdmin.Components.StatusBadge.status_badge :if={@overdue} status={:warning} label="Overdue" tone="amber" />
    </span>
    """
  end

  defp due_date_summary(%{due_date: %DateTime{} = due_date} = row, presentation) do
    assigns = %{value: due_date, id: "invoice-row-due-date-#{presentation}-#{row.id}"}

    ~H"""
    <Timestamp.timestamp value={@value} id={@id} format={:date} />
    """
  end

  defp due_date_summary(%{due_date: %Date{} = due_date}, _presentation),
    do: Date.to_iso8601(due_date)

  defp due_date_summary(
         %{due_date: nil, collection_method: method},
         _presentation
       )
       when method in [:charge_automatically, "charge_automatically", "automatic"],
       do: Copy.invoices_due_date_no_due()

  defp due_date_summary(_row, _presentation), do: Copy.invoices_due_date_unavailable()

  defp overdue?(%{status: :open, due_date: %DateTime{} = due_date}) do
    DateTime.compare(due_date, Accrue.Clock.utc_now()) == :lt
  end

  defp overdue?(_row), do: false

  defp balance_summary(row) do
    assigns = %{
      value: format_money(row.amount_remaining_minor, row.currency),
      detail: balance_detail(row)
    }

    ~H"""
    <DataTable.value_cell value={@value} detail={@detail} />
    """
  end

  defp balance_detail(%{
         amount_paid_minor: amount_paid_minor,
         amount_due_minor: amount_due_minor,
         currency: currency
       })
       when is_integer(amount_paid_minor) and amount_paid_minor > 0 and
              is_integer(amount_due_minor) do
    "Paid #{format_money(amount_paid_minor, currency)} of #{format_money(amount_due_minor, currency)} total"
  end

  defp balance_detail(_row), do: nil

  defp collection_method_summary(row),
    do: Copy.invoices_collection_method_label(row.collection_method)

  defp format_money(amount_minor, currency) when is_integer(amount_minor) do
    MoneyFormatter.format_money(amount_minor, currency, Accrue.Config.default_locale())
  end

  defp format_money(_amount_minor, _currency), do: "--"

  defp humanize(value) when is_atom(value), do: value |> Atom.to_string() |> humanize()

  defp humanize(value) when is_binary(value) do
    value
    |> String.replace("_", " ")
    |> String.split()
    |> Enum.map_join(" ", &String.capitalize/1)
  end

  defp invoice_filter_fields do
    [
      %{
        id: :q,
        label: "Search invoices",
        placeholder: "Invoice number, customer name, email, or ID"
      },
      {
        :status,
        [
          label: Copy.invoices_filter_status(),
          type: :checkbox_group,
          options: [
            {"draft", Copy.invoices_filter_status_draft()},
            {"open", Copy.invoices_filter_status_open()},
            {"paid", Copy.invoices_filter_status_paid()},
            {"uncollectible", Copy.invoices_filter_status_uncollectible()},
            {"void", Copy.invoices_filter_status_void()}
          ]
        ]
      },
      %{
        id: :collection_method,
        label: Copy.invoices_filter_collection(),
        type: :select,
        secondary: true,
        all_label: "All collection methods",
        options: [
          {"charge_automatically", Copy.invoices_filter_collection_automatic()},
          {"send_invoice", Copy.invoices_filter_collection_send_invoice()}
        ]
      }
    ]
    |> Enum.map(fn
      {id, opts} -> Map.new(opts) |> Map.put(:id, id)
      field -> field
    end)
  end

  defp filter_params(params) do
    params
    |> Invoices.decode_filter()
    |> Invoices.encode_filter()
    |> Map.new(fn {key, value} -> {to_string(key), to_string(value)} end)
  end

  defp preserved_params(params), do: Map.take(params, ["view"])

  defp assign_canonical_params(socket, params) do
    canonical =
      case Map.get(params, "status") do
        nil ->
          params

        status ->
          case Invoices.normalize_status_selection(status) do
            nil -> Map.delete(params, "status")
            normalized -> Map.put(params, "status", normalized)
          end
      end

    if connected?(socket) and canonical != params do
      {:noreply,
       Phoenix.LiveView.push_patch(socket,
         to: AccrueAdmin.DataTableNav.merge_query(socket.assigns.table_path, canonical)
       )}
    else
      {:noreply, assign(socket, :params, canonical)}
    end
  end

  defp work_queue_chips(params, table_path) do
    queue_active = Map.get(params, "status") == @default_queue_status

    filter_chips =
      params
      |> filter_params()
      |> Enum.reject(fn {key, _value} -> key == "status" and queue_active end)
      |> Enum.map(fn {key, value} ->
        %{
          id: String.to_atom(key),
          label: filter_chip_label(key),
          value: filter_chip_value(key, value),
          tone: :slate,
          active: true,
          remove_href: remove_filter_href(params, table_path, key)
        }
      end)

    filter_chips
  end

  defp preview_filter_chips(params, table_path) do
    params
    |> work_queue_chips(table_path)
    |> Enum.map(&Map.delete(&1, :remove_href))
  end

  defp invoice_view(params), do: if(Map.get(params, "view") == "all", do: :all, else: :queue)

  defp invoice_view_items(params, table_path) do
    [
      %{
        label: Copy.invoices_list_default_lens_label(),
        current: invoice_view(params) == :queue,
        href: invoice_view_href(params, table_path, :queue)
      },
      %{
        label: Copy.invoices_list_all_lens_label(),
        current: invoice_view(params) == :all,
        href: invoice_view_href(params, table_path, :all)
      }
    ]
  end

  defp invoice_view_href(params, table_path, :queue) do
    params
    |> Map.put("status", @default_queue_status)
    |> Map.delete("view")
    |> then(&AccrueAdmin.DataTableNav.merge_query(table_path, &1))
  end

  defp invoice_view_href(params, table_path, :all) do
    params
    |> Map.put("view", "all")
    |> Map.delete("status")
    |> then(&AccrueAdmin.DataTableNav.merge_query(table_path, &1))
  end

  defp remove_filter_href(params, table_path, key) do
    params
    |> Map.put(key, nil)
    |> then(&AccrueAdmin.DataTableNav.merge_query(table_path, &1))
  end

  defp filter_chip_label("q"), do: Copy.invoices_filter_search()
  defp filter_chip_label("status"), do: Copy.invoices_filter_status()
  defp filter_chip_label("customer_id"), do: Copy.invoices_filter_customer_id()
  defp filter_chip_label("collection_method"), do: Copy.invoices_filter_collection()
  defp filter_chip_label(key), do: humanize(key)

  defp filter_chip_value("status", value), do: humanize(value)

  defp filter_chip_value("collection_method", "charge_automatically"),
    do: Copy.invoices_filter_collection_automatic()

  defp filter_chip_value("collection_method", "send_invoice"),
    do: Copy.invoices_filter_collection_send_invoice()

  defp filter_chip_value(_key, value), do: value

  defp clear_all_href(params, table_path) do
    base =
      params
      |> Map.take(["view"])
      |> then(fn
        %{"view" => "all"} = view -> view
        _ -> %{"status" => @default_queue_status}
      end)

    AccrueAdmin.DataTableNav.merge_query(
      table_path,
      Map.merge(base, %{
        "q" => nil,
        "status" => nil,
        "customer_id" => nil,
        "collection_method" => nil,
        "cursor" => nil,
        "phase197_state" => nil
      })
      |> then(fn clean -> Map.merge(clean, base) end)
    )
  end

  defp filter_active?(params) do
    params
    |> filter_params()
    |> Map.delete("view")
    |> then(fn filters ->
      if Map.get(filters, "status") == @default_queue_status do
        Map.delete(filters, "status")
      else
        filters
      end
    end)
    |> Kernel.!=(%{})
  end

  defp list_state(params) do
    if phase197_loading_fixture?(params), do: "loading-skeleton", else: nil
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

  defp build_default_params(%{mode: :organization, organization_slug: slug}, status)
       when is_binary(slug) do
    %{"status" => status, "org" => slug}
  end

  defp build_default_params(_scope, status), do: %{"status" => status}

  defp queue_active?(params),
    do: Map.get(params, "status") == @default_queue_status and Map.get(params, "view") != "all"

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

  defp list_state_copy(state), do: Copy.resource_state_copy(:invoices, state)

  defp first_run_empty?(params, summary),
    do: Map.get(params, "view") == "all" and summary.total_count == 0 and !filter_active?(params)

  defp phase197_loading_fixture?(params) do
    Application.get_env(:accrue_admin, :env) == :test and
      Map.get(params, "phase197_state") == "loading-skeleton"
  end

  defp flash_messages(flash) do
    Enum.flat_map([:error, :info], fn kind ->
      case Phoenix.Flash.get(flash, kind) do
        nil -> []
        message -> [%{kind: kind, message: message}]
      end
    end)
  end

  defp admin_path(admin, suffix), do: (admin["mount_path"] || "/billing") <> suffix

  defp scoped_path(mount_path, suffix, %{mode: :organization, organization_slug: slug})
       when is_binary(slug) do
    mount_path <> suffix <> "?org=" <> URI.encode_www_form(slug)
  end

  defp scoped_path(mount_path, suffix, _owner_scope), do: mount_path <> suffix

  defp map_only_scope?(params) do
    params != %{} and Map.keys(params) -- ["org"] == []
  end

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end
end
