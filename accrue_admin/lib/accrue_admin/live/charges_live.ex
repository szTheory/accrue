defmodule AccrueAdmin.Live.ChargesLive do
  @moduledoc false

  use Phoenix.LiveView

  alias AccrueAdmin.Components.{
    AppShell,
    DataTable,
    FilterChipBar,
    FlashGroup,
    IdBadge,
    MoneyFormatter,
    PageHeader,
    Timestamp
  }

  alias AccrueAdmin.Copy
  alias AccrueAdmin.Queries.Charges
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
     |> assign(:summary, Charges.status_summary(owner_scope: socket.assigns.current_owner_scope))}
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
  def handle_params(params, _uri, socket) do
    {:noreply, assign(socket, :params, params)}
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
          static_preview?={assigns[:storybook_static_preview?] == true}
          current_owner_scope={@current_owner_scope}
          path={@table_path}
          params={@params}
          list_id="payments"
          list_state={list_state(@params)}
          empty_reason={empty_reason(@params, @summary)}
          loading_fixture={phase197_loading_fixture?(@params)}
          loading_label={list_state_copy(:loading).heading}
          render_filter_toolbar={false}
          total_count={if assigns[:storybook_static_preview?] && @filters == %{}, do: @summary.total_count}
          clear_href={@table_path}
          columns={[
            %{width: 34, label: "Customer", render: &payment_customer_cell(&1, @admin_mount_path, @current_owner_scope, @collection_return)},
            %{width: 20, label: "Payment recorded", render: &recorded_at_cell(&1, @payment_dom_suffix, :table)},
            %{width: 14, label: "Status", render: &status_summary/1},
            %{width: 14, label: "Amount", render: &payment_amount_cell(&1, @admin_mount_path, @current_owner_scope, @collection_return)},
            %{width: 18, label: "Payment ID", render: &payment_identity_cell(&1, :table, @payment_dom_suffix)}
          ]}
          card_title={&payment_customer_cell(&1, @admin_mount_path, @current_owner_scope, @collection_return)}
          card_fields={[
            %{label: "Payment recorded", render: &recorded_at_cell(&1, @payment_dom_suffix, :card)},
            %{label: "Status", render: &status_summary/1},
            %{label: "Amount", render: &payment_amount_cell(&1, @admin_mount_path, @current_owner_scope, @collection_return)},
            %{label: "Payment ID", render: &payment_identity_cell(&1, :card, @payment_dom_suffix)}
          ]}
          filter_fields={payment_filter_fields(@summary)}
          empty_action_href={@table_path}
          empty_action_label={if empty_reason(@params, @summary) == "queue", do: "View all " <> elem(Copy.payments_list_result_label_pair(), 1), else: "Reset filters"}
          empty_title={empty_title(@params, @summary)}
          empty_copy={empty_copy(@params, @summary)}
          filtered_empty_title={empty_title(@params, @summary)}
          filtered_empty_copy={empty_copy(@params, @summary)}
        >
          <:list_status :let={status}>
            <FilterChipBar.result_count
              count={status.result_count}
              labels={Copy.payments_list_result_label_pair()}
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

  defp payment_identity_cell(row, presentation, id_suffix) do
    processor_id = processor_payment_id(row)

    payment_id = processor_id || to_string(row.id)
    payment_id_label = if processor_id, do: "Processor payment ID", else: "Payment record ID"

    payment_id_copy_label =
      if processor_id, do: "Copy processor payment ID", else: "Copy payment record ID"

    assigns = %{
      payment_id_label: payment_id_label,
      payment_id_copy_label: payment_id_copy_label,
      local_id?: is_nil(processor_id),
      badge_id:
        "ax-id-badge-payment-#{row.id}#{id_suffix}#{if presentation == :card, do: "-card", else: ""}",
      payment_id: payment_id
    }

    ~H"""
    <span class="ax-record-reference">
      <span :if={@local_id?} class="ax-data-table-value-detail">Payment record ID</span>
      <IdBadge.id_badge
        id={@badge_id}
        id_value={@payment_id}
        label={@payment_id_copy_label}
        copy_label={@payment_id_label}
        variant="plain"
      />
    </span>
    """
  end

  defp processor_payment_id(row) do
    if is_binary(row.processor_id) and String.trim(row.processor_id) != "",
      do: row.processor_id
  end

  defp payment_customer_cell(row, mount_path, owner_scope, collection_return) do
    label = customer_label(row)

    assigns = %{
      label: label,
      email: if(row.customer_email != label, do: row.customer_email),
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
    </span>
    """
  end

  defp recorded_at_cell(row, id_suffix, presentation) do
    assigns = %{
      recorded_at: row.inserted_at,
      id: "payment-recorded-#{row.id}#{id_suffix}-#{presentation}"
    }

    ~H"""
    <Timestamp.timestamp id={@id} value={@recorded_at} show_zone={false} />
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

  defp payment_amount_cell(row, mount_path, owner_scope, collection_return) do
    amount = format_money(row.amount_cents, row.currency)
    payment_id = processor_payment_id(row) || row.id

    assigns = %{
      amount: amount,
      href: ScopedPath.build(mount_path, "/payments/#{row.id}", owner_scope, collection_return),
      label: "View #{amount} payment for #{customer_label(row)}, ID #{payment_id}"
    }

    ~H"""
    <.link href={@href} class="ax-link ax-billing-subject-action" data-role="payment-detail-link" aria-label={@label}>
      <%= @amount %>
    </.link>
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

  defp payment_filter_fields(summary) do
    [
      %{
        id: :q,
        label: "Search",
        placeholder: "Customer name, email, customer ID, or payment ID"
      },
      %{id: :recorded_from, type: :date, label: "Recorded from (UTC)", secondary: true},
      %{id: :recorded_through, type: :date, label: "Recorded through (UTC)", secondary: true},
      {
        :status,
        [
          label: "Status",
          type: :select,
          all_label: status_count_label("All statuses", summary.total_count),
          options:
            Enum.map(~w(succeeded failed pending refunded), fn status ->
              {status,
               status_count_label(humanize(status), Map.get(summary.status_counts, status, 0))}
            end)
        ]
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

  defp status_count_label(label, 0), do: label
  defp status_count_label(label, count), do: "#{label} (#{count})"

  defp filter_params(params) do
    params
    |> Charges.decode_filter()
    |> Charges.encode_filter()
    |> Map.new(fn {key, value} -> {to_string(key), to_string(value)} end)
  end

  defp filter_active?(params), do: filter_params(params) != %{}

  defp list_state(params) do
    if phase197_loading_fixture?(params), do: "loading-skeleton", else: nil
  end

  defp empty_reason(params, summary) do
    cond do
      phase197_loading_fixture?(params) -> nil
      first_run_empty?(params, summary) -> "first-run"
      failed_only?(params) -> "queue"
      filter_active?(params) -> "filter"
      true -> nil
    end
  end

  defp admin_path(admin, suffix), do: (admin["mount_path"] || "/billing") <> suffix

  defp failed_only?(params), do: filter_params(params) == %{"status" => "failed"}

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
      failed_only?(params) -> :queue_empty
      filter_active?(params) -> :filtered_empty
      true -> :first_run_empty
    end
  end

  defp list_state_copy(state), do: Copy.resource_state_copy(:payments, state)

  defp first_run_empty?(params, summary),
    do: summary.total_count == 0 and !filter_active?(params)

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

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end

  @doc false
  def page_header(assigns) do
    assigns = assign_new(assigns, :filters, fn -> filter_params(assigns.params) end)

    ~H"""
    <PageHeader.page_header
      title={Copy.payments_list_heading()}
    >

      <:filter_toolbar>
        <DataTable.filter_toolbar
          static_preview?={assigns[:storybook_header_preview?] == true}
          id={"payments#{@payment_dom_suffix}"}
          filter_fields={payment_filter_fields(@summary)}
          filter_params={@filters}
          path={@table_path}
          preserve_params={Map.take(@params, ["view"])}
          clear_href={@table_path}
          clear_visible={@filters != %{}}
        />
      </:filter_toolbar>
    </PageHeader.page_header>
    """
  end
end
