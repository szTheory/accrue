defmodule AccrueAdmin.Live.ChargesLive do
  @moduledoc false

  import Ecto.Query

  use Phoenix.LiveView

  alias Accrue.Billing.{Charge, Customer, Refund}
  alias Accrue.Repo

  alias AccrueAdmin.Components.{
    AppShell,
    DataTable,
    FilterChipBar,
    FlashGroup,
    IdBadge,
    MoneyFormatter,
    PageHeader,
    StatStrip
  }

  alias AccrueAdmin.Copy
  alias AccrueAdmin.Queries.Charges
  alias AccrueAdmin.ScopedPath

  @default_queue_status "failed"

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
         "/payments",
         socket.assigns.current_owner_scope
       )
     )
     |> assign(
       :table_path,
       scoped_path(
         admin["mount_path"] || "/billing",
         "/payments",
         socket.assigns.current_owner_scope
       )
     )
     |> assign(:summary, charge_summary(socket.assigns.current_owner_scope))}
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

  @impl true
  def handle_params(%{"view" => "all"} = params, _uri, socket) do
    {:noreply, assign(socket, :params, params)}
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
      {:noreply, assign(socket, :params, params)}
    end
  end

  @impl true
  def render(assigns) do
    filters = filter_params(assigns.params)
    payment_dom_suffix = assigns[:payment_dom_suffix] || ""

    assigns =
      assign(assigns,
        payment_dom_suffix: payment_dom_suffix,
        filters: filters,
        collection_return:
          ScopedPath.collection_return_params(
            assigns.admin_mount_path,
            "/payments",
            assigns.current_owner_scope,
            filters,
            assigns.params["view"]
          )
      )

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
      <section class="ax-page">
        <.page_header {assigns} />

        <FlashGroup.flash_group flashes={flash_messages(@flash)} />

        <.live_component
          module={DataTable}
          row_label={Copy.payments_list_result_label_pair()}
          id={"payments#{@payment_dom_suffix}"}
          query_module={assigns[:storybook_query_module] || Charges}
          current_owner_scope={@current_owner_scope}
          path={@table_path}
          params={@params}
          list_id="payments"
          list_state={list_state(@params)}
          empty_reason={empty_reason(@params, @summary)}
          loading_fixture={phase197_loading_fixture?(@params)}
          loading_label={list_state_copy(:loading).heading}
          render_filter_toolbar={false}
          clear_href={@table_path}
          columns={[
            %{width: 13, label: "Recorded (UTC)", render: &recorded_date_cell/1},
            %{width: 24, label: "Customer", render: &payment_customer_cell(&1, @admin_mount_path, @current_owner_scope, @collection_return)},
            %{width: 27, label: "Payment ID", render: &payment_identity_cell(&1, @admin_mount_path, @current_owner_scope, @collection_return, :table, @payment_dom_suffix)},
            %{width: 12, label: "Status", render: &status_summary/1},
            %{width: 12, label: "Amount", render: &amount_summary/1},
            %{width: 12, label: "Stripe fee", render: &fee_summary/1}
          ]}
          card_title={&payment_customer_cell(&1, @admin_mount_path, @current_owner_scope, @collection_return)}
          card_fields={[
            %{label: "Recorded (UTC)", render: &recorded_date_cell/1},
            %{label: "Amount", render: &amount_summary/1},
            %{label: "Status", render: &status_summary/1},
            %{label: "Stripe fee", render: &fee_summary/1},
            %{label: "Payment ID", render: &payment_identity_cell(&1, @admin_mount_path, @current_owner_scope, @collection_return, :card, @payment_dom_suffix)}
          ]}
          filter_fields={payment_filter_fields()}
          empty_action_href={if empty_reason(@params, @summary) == "queue", do: clear_all_href(@params, @table_path), else: @table_path}
          empty_action_label={if empty_reason(@params, @summary) == "queue", do: "View all " <> elem(Copy.payments_list_result_label_pair(), 1), else: "Reset filters"}
          empty_title={empty_title(@params, @summary)}
          empty_copy={empty_copy(@params, @summary)}
          filtered_empty_title={empty_title(@params, @summary)}
          filtered_empty_copy={empty_copy(@params, @summary)}
        >
          <:list_status :let={status}>
            <.payment_views params={@params} table_path={@table_path} />
            <FilterChipBar.filter_chip_bar
              compact={true}
              items={work_queue_chips(@params, @table_path)}
              label="Payment view"
              result_count={status.result_count}
              result_label={Copy.payments_list_result_label_pair()}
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
    |> assign(:page_title, Copy.charges_index_heading())
    |> assign(:brand, admin["brand"] || default_brand())
    |> assign(:theme, admin["theme"] || "system")
    |> assign(:csp_nonce, admin["csp_nonce"])
    |> assign(:brand_css_path, admin["brand_css_path"])
    |> assign(:assets_css_path, admin["assets_css_path"])
    |> assign(:assets_js_path, admin["assets_js_path"])
    |> assign(:admin_mount_path, admin["mount_path"] || "/billing")
    |> assign(:current_path, admin_path(admin, "/payments"))
  end

  defp charge_summary(owner_scope) do
    charges = scoped_charges(owner_scope)

    %{
      total_count: Repo.aggregate(charges, :count, :id),
      succeeded_count: count_charges(charges, "succeeded"),
      fees_settled_count: count_fees_settled(charges),
      refunded_count: refunded_charge_count(owner_scope)
    }
  end

  defp scoped_charges(%{mode: :organization, organization_id: organization_id}) do
    Charge
    |> join(:inner, [charge], customer in Customer, on: customer.id == charge.customer_id)
    |> where(
      [_charge, customer],
      customer.owner_type == "Organization" and customer.owner_id == ^organization_id
    )
  end

  defp scoped_charges(_owner_scope), do: Charge

  defp count_charges(query, status),
    do: query |> where([charge, ...], charge.status == ^status) |> Repo.aggregate(:count, :id)

  defp count_fees_settled(query),
    do:
      query
      |> where([charge, ...], not is_nil(charge.fees_settled_at))
      |> Repo.aggregate(:count, :id)

  defp refunded_charge_count(owner_scope) do
    Refund
    |> join(:inner, [refund], charge in Charge, on: charge.id == refund.charge_id)
    |> join(:inner, [_refund, charge], customer in Customer,
      on: customer.id == charge.customer_id
    )
    |> scope_refunds(owner_scope)
    |> select([_refund, charge, _customer], charge.id)
    |> distinct(true)
    |> Repo.all()
    |> length()
  end

  defp scope_refunds(query, %{mode: :organization, organization_id: organization_id}) do
    where(
      query,
      [_refund, _charge, customer],
      customer.owner_type == "Organization" and customer.owner_id == ^organization_id
    )
  end

  defp scope_refunds(query, _owner_scope), do: query

  defp payment_identity_cell(
         row,
         mount_path,
         owner_scope,
         collection_return,
         presentation,
         id_suffix
       ) do
    payment_href =
      ScopedPath.build(mount_path, "/payments/#{row.id}", owner_scope, collection_return)

    processor_id =
      if is_binary(row.processor_id) and String.trim(row.processor_id) != "",
        do: row.processor_id

    payment_id = processor_id || to_string(row.id)
    payment_id_label = if processor_id, do: "Processor payment ID", else: "Payment record ID"

    payment_id_copy_label =
      if processor_id, do: "Copy processor payment ID", else: "Copy payment record ID"

    assigns = %{
      payment_href: payment_href,
      payment_details_label: "Payment details for #{customer_label(row)}, payment #{payment_id}",
      payment_id_label: payment_id_label,
      payment_id_copy_label: payment_id_copy_label,
      local_id?: is_nil(processor_id),
      badge_id:
        "ax-id-badge-payment-#{row.id}#{id_suffix}#{if presentation == :card, do: "-card", else: ""}",
      payment_id: payment_id
    }

    ~H"""
    <span class="ax-payment-reference">
      <span class="ax-payment-reference-value">
        <span :if={@local_id?} class="ax-data-table-value-detail">Payment record ID</span>
        <.link href={@payment_href} class="ax-link ax-type-code-xs" data-role="payment-detail-link" aria-label={@payment_details_label} title={@payment_id}>
          <%= @payment_id %>
        </.link>
      </span>
      <IdBadge.id_badge
        id={@badge_id}
        id_value={@payment_id}
        label={@payment_id_copy_label}
        copy_label={@payment_id_label}
        variant="icon"
      />
    </span>
    """
  end

  defp payment_customer_cell(row, mount_path, owner_scope, collection_return) do
    label = customer_label(row)

    assigns = %{
      label: label,
      email: if(row.customer_email != label, do: row.customer_email),
      owner_type: row.owner_type,
      href:
        ScopedPath.build(
          mount_path,
          "/customers/#{row.customer_id}",
          owner_scope,
          collection_return
        )
    }

    ~H"""
    <span class="ax-payment-customer">
      <.link href={@href} class="ax-link" data-role="payment-customer-link" aria-label={"Customer details for #{@label}"}>
        <%= @label %>
      </.link>
      <span :if={@email} class="ax-data-table-value-detail"><%= @email %></span>
      <span :if={@owner_type} class="ax-data-table-value-detail"><%= @owner_type %></span>
    </span>
    """
  end

  defp recorded_date_cell(row) do
    assigns = %{recorded_at: row.inserted_at}

    ~H"""
    <time :if={@recorded_at} class="ax-payment-recorded" datetime={DateTime.to_iso8601(@recorded_at)}>
      <%= Calendar.strftime(@recorded_at, "%b %d, %Y") %>
    </time>
    """
  end

  defp customer_label(row) do
    cond do
      is_binary(row.customer_name) and String.trim(row.customer_name) != "" ->
        row.customer_name

      is_binary(row.customer_email) and String.trim(row.customer_email) != "" ->
        row.customer_email

      true ->
        "Customer record"
    end
  end

  defp status_summary(%{status: "failed"}) do
    assigns = %{}

    ~H"""
    <AccrueAdmin.Components.StatusBadge.status_badge status={:warning} label="Failed" tone="amber" />
    """
  end

  defp status_summary(row), do: humanize(row.status)

  defp amount_summary(row) do
    format_money(row.amount_cents, row.currency)
  end

  defp fee_summary(row) do
    amount =
      case row.stripe_fee_amount_minor do
        amount when is_integer(amount) ->
          format_money(amount, row.stripe_fee_currency || row.currency)

        _ ->
          "Not recorded"
      end

    detail =
      cond do
        row.fees_settled_at -> "Fees settled"
        is_integer(row.stripe_fee_amount_minor) -> "Settlement not recorded"
        true -> nil
      end

    assigns = %{value: amount, detail: detail}

    ~H"""
    <DataTable.value_cell value={@value} detail={@detail} />
    """
  end

  defp format_money(amount_minor, currency) when is_integer(amount_minor) do
    MoneyFormatter.format_money(amount_minor, currency)
  end

  defp format_money(_amount_minor, _currency), do: "--"

  defp humanize(value) when is_atom(value), do: value |> Atom.to_string() |> humanize()

  defp humanize(value) when is_binary(value) do
    value
    |> String.replace("_", " ")
    |> String.split()
    |> Enum.map_join(" ", &String.capitalize/1)
  end

  defp payment_filter_fields do
    [
      %{
        id: :q,
        label: "Search payments",
        placeholder: "Customer name, email, or payment ID"
      },
      %{id: :recorded_from, type: :date, label: "Recorded from (UTC)", secondary: true},
      %{id: :recorded_through, type: :date, label: "Recorded through (UTC)", secondary: true},
      {
        :status,
        [
          label: "Status",
          type: :select,
          all_label: "All statuses",
          options: [
            {"succeeded", "Succeeded"},
            {"failed", "Failed"},
            {"pending", "Pending"},
            {"refunded", "Refunded"}
          ]
        ]
      },
      %{
        id: :customer_id,
        label: "Customer ID",
        placeholder: "Customer ID",
        secondary: true
      },
      %{
        id: :fees_settled,
        label: "Fee settlement",
        type: :select,
        all_label: "All fee states",
        options: [{"true", "Recorded"}, {"false", "Not recorded"}],
        secondary: true
      }
    ]
    |> Enum.map(fn
      {id, opts} -> Map.new(opts) |> Map.put(:id, id)
      field -> field
    end)
  end

  defp filter_params(params) do
    params
    |> Charges.decode_filter()
    |> Charges.encode_filter()
    |> Map.new(fn {key, value} -> {to_string(key), to_string(value)} end)
  end

  defp work_queue_chips(params, table_path) do
    params
    |> filter_params()
    |> Enum.reject(fn {key, value} -> key == "status" and value == @default_queue_status end)
    |> Enum.map(fn {key, value} ->
      %{
        id: String.to_atom(key),
        label: filter_chip_label(key),
        value: filter_chip_value(key, value),
        tone: :slate,
        active: true,
        remove_href: AccrueAdmin.DataTableNav.merge_query(table_path, %{key => nil})
      }
    end)
  end

  attr(:params, :map, required: true)
  attr(:table_path, :string, required: true)

  def payment_views(assigns) do
    ~H"""
    <DataTable.view_nav label="Payment view" items={[
      %{label: "All payments", current: is_nil(@params["status"]), href: payment_view_href(@params, @table_path, nil)},
      %{label: "Failed payments", current: @params["status"] == "failed", href: payment_view_href(@params, @table_path, "failed")}
    ]} />
    """
  end

  defp payment_view_href(params, path, status) do
    params =
      params
      |> Map.drop(["cursor", "phase197_state"])
      |> Map.put("status", status)
      |> Map.put("view", if(is_nil(status), do: "all"))

    AccrueAdmin.DataTableNav.merge_query(path, params)
  end

  defp filter_chip_label("q"), do: "Search"
  defp filter_chip_label("status"), do: "Status"
  defp filter_chip_label("customer_id"), do: "Customer ID"
  defp filter_chip_label("recorded_from"), do: "Recorded from (UTC)"
  defp filter_chip_label("recorded_through"), do: "Recorded through (UTC)"
  defp filter_chip_label("fees_settled"), do: "Fees settled"
  defp filter_chip_label(key), do: humanize(key)

  defp filter_chip_value("status", value), do: humanize(value)
  defp filter_chip_value("fees_settled", "true"), do: "Settled"
  defp filter_chip_value("fees_settled", "false"), do: "Pending"
  defp filter_chip_value(_key, value), do: value

  defp clear_all_href(_params, table_path) do
    AccrueAdmin.DataTableNav.merge_query(table_path, %{
      "view" => "all",
      "q" => nil,
      "status" => nil,
      "customer_id" => nil,
      "recorded_from" => nil,
      "recorded_through" => nil,
      "fees_settled" => nil,
      "cursor" => nil,
      "phase197_state" => nil
    })
  end

  defp reset_visible?(params, summary) do
    filter_params(params) != %{"status" => @default_queue_status} and
      (filter_active?(params) or (params["view"] == "all" and summary.total_count > 0))
  end

  defp filter_active?(params), do: filter_params(params) != %{}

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

  defp admin_path(admin, suffix), do: (admin["mount_path"] || "/billing") <> suffix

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

  defp list_state_copy(state), do: Copy.resource_state_copy(:payments, state)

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

  @doc false
  def page_header(assigns) do
    assigns = assign_new(assigns, :filters, fn -> filter_params(assigns.params) end)

    ~H"""
    <PageHeader.page_header
      breadcrumb_group="Billing"
      breadcrumbs={[
        %{label: Copy.charges_index_heading()}
      ]}
      title={Copy.payments_list_heading()}
    >
      <:description>
        <p class="ax-body"><%= Copy.payments_list_subtitle() %></p>
      </:description>

      <:stat_strip>
        <StatStrip.stat_strip label="Payment summary">
          <:stat label="Succeeded" value={Integer.to_string(@summary.succeeded_count)} />
          <:stat
            label="Fees settled"
            value={Integer.to_string(@summary.fees_settled_count)}
          />
          <:stat label="Refunded" value={Integer.to_string(@summary.refunded_count)} />
        </StatStrip.stat_strip>
      </:stat_strip>

      <:filter_toolbar>
        <DataTable.filter_toolbar
          static_preview?={assigns[:storybook_header_preview?] == true}
          id={"payments#{@payment_dom_suffix}"}
          filter_fields={payment_filter_fields()}
          filter_params={@filters}
          path={@table_path}
          preserve_params={Map.take(@params, ["view"])}
          clear_href={@table_path}
          clear_visible={reset_visible?(@params, @summary)}
          secondary_label="More filters"
        />
      </:filter_toolbar>
    </PageHeader.page_header>
    """
  end
end
