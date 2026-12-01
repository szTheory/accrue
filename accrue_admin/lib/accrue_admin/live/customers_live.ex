defmodule AccrueAdmin.Live.CustomersLive do
  @moduledoc false

  use Phoenix.LiveView

  import Ecto.Query

  alias Accrue.Billing.Customer
  alias Accrue.Repo

  alias AccrueAdmin.Components.{
    AppShell,
    DataTable,
    FlashGroup,
    IdBadge,
    PageHeader,
    StatusBadge
  }

  alias AccrueAdmin.Copy
  alias AccrueAdmin.Queries.Customers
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
         "/customers",
         socket.assigns.current_owner_scope
       )
     )
     |> assign(
       :table_path,
       scoped_path(
         admin["mount_path"] || "/billing",
         "/customers",
         socket.assigns.current_owner_scope
       )
     )
     |> assign(:summary, customer_summary(socket.assigns.current_owner_scope))
     |> assign(:filter_counts, %{on_file: 0, missing: 0})
     |> assign(
       :available_providers,
       Customers.distinct_providers(socket.assigns.current_owner_scope)
     )
     |> assign_owner_type_filter(
       Customers.distinct_owner_types(socket.assigns.current_owner_scope)
     )}
  end

  # owner_type cardinality is data-driven: with <= 3 distinct owner types a segmented
  # toggle reads best (prepend an "All" segment); beyond that fall back to a select.
  defp assign_owner_type_filter(socket, owner_type_options) do
    owner_type_type = if length(owner_type_options) <= 3, do: :segmented, else: :select

    owner_type_options =
      if owner_type_type == :segmented do
        [{"", "All"} | owner_type_options]
      else
        owner_type_options
      end

    socket
    |> assign(:owner_type_options, owner_type_options)
    |> assign(:owner_type_type, owner_type_type)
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
    filter_counts =
      Customers.payment_method_filter_counts(
        socket.assigns.current_owner_scope,
        Customers.decode_filter(params)
      )

    {:noreply,
     socket
     |> assign(:params, params)
     |> assign(:filter_counts, filter_counts)}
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
      <section class="ax-page ax-customer-page">
        <.page_header {assigns} />

        <FlashGroup.flash_group flashes={flash_messages(@flash)} />

        <.live_component
          module={DataTable}
          row_label={Copy.customers_list_result_label_pair()}
          total_count={if !filter_active?(@params) && !@params["cursor"], do: @summary.customer_count}
          id="customers"
          query_module={assigns[:storybook_query_module] || Customers}
          static_preview?={assigns[:storybook_query_module] != nil}
          enable_polling={assigns[:storybook_query_module] == nil}
          current_owner_scope={@current_owner_scope}
          path={@table_path}
          params={@params}
          list_id="customers"
          list_state={list_state(@params)}
          empty_reason={empty_reason(@params, @summary)}
          loading_fixture={phase197_loading_fixture?(@params)}
          loading_label={list_state_copy(:loading).heading}
          unavailable_title="Couldn’t load customers"
          unavailable_copy="The billing database didn’t respond. Try again in a moment."
          render_filter_toolbar={false}
          show_pagination_summary={false}
          show_empty_clear={false}
          clear_href={@table_path}
          columns={[
            %{label: "Customer", render: &customer_link(&1, @admin_mount_path, @current_owner_scope, customer_return_path(@admin_mount_path, @current_owner_scope, @params), :table)},
            %{width: 27, label: "Default payment method", render: &default_payment_method_label/1}
          ]}
          card_title={&customer_link(&1, @admin_mount_path, @current_owner_scope, customer_return_path(@admin_mount_path, @current_owner_scope, @params), :card)}
          card_fields={[
            %{label: "Default payment method", render: &default_payment_method_label/1},
          ]}
          filter_fields={customer_filter_fields(assigns)}
          empty_title={empty_title(@params, @summary)}
          empty_copy={empty_copy(@params, @summary)}
          filtered_empty_title={empty_title(@params, @summary)}
          filtered_empty_copy={empty_copy(@params, @summary)}
          table_caption={Copy.customers_index_table_caption()}
        >
          <:loading_identity>
            <div class="ax-customer-loading-identity">
              <span class="ax-skeleton ax-customer-loading-name"></span>
              <span class="ax-skeleton ax-customer-loading-email"></span>
              <span class="ax-skeleton ax-customer-loading-id"></span>
            </div>
          </:loading_identity>
          <:list_status :let={status}>
            <p :if={!is_nil(status.result_count)} class="ax-body-sm ax-customer-result-count" data-ax-result-count role="status" aria-live="polite" aria-atomic="true">
              {customer_result_label(status.result_count)}
            </p>
          </:list_status>
        </.live_component>
      </section>
    </AppShell.app_shell>
    """
  end

  defp assign_shell(socket, admin) do
    socket
    |> assign(:page_title, "Customers")
    |> assign(:brand, admin["brand"] || default_brand())
    |> assign(:theme, admin["theme"] || "system")
    |> assign(:csp_nonce, admin["csp_nonce"])
    |> assign(:brand_css_path, admin["brand_css_path"])
    |> assign(:assets_css_path, admin["assets_css_path"])
    |> assign(:assets_js_path, admin["assets_js_path"])
    |> assign(:admin_mount_path, admin["mount_path"] || "/billing")
    |> assign(:current_path, admin_path(admin, "/customers"))
  end

  defp customer_summary(owner_scope) do
    customers = scoped_customers(owner_scope)

    %{
      customer_count: Repo.aggregate(customers, :count, :id)
    }
  end

  defp scoped_customers(%{mode: :organization, organization_id: organization_id}) do
    Customer
    |> where(
      [customer],
      customer.owner_type == "Organization" and customer.owner_id == ^organization_id
    )
  end

  defp scoped_customers(_owner_scope), do: Customer

  # Customer cell: primary name/identifier as a link, with email stacked beneath it
  # so the column reads as a find-and-open target (name + contact at a glance).
  defp customer_link(row, mount_path, owner_scope, return_path, surface) do
    label = row.name || row.email || "Customer record"
    id_label = customer_id_label(row)

    href =
      ScopedPath.build(mount_path, "/customers/#{row.id}", owner_scope, %{
        "return_to" => return_path
      })

    assigns = %{
      label: label,
      href: href,
      email: if(row.email && row.email != label, do: row.email),
      badge_id: "ax-id-badge-customer-#{surface}-#{row.id}",
      id_value: row.processor_id || to_string(row.id),
      id_label: id_label
    }

    ~H"""
    <DataTable.identity_cell label={@label}>
      <:primary><.link href={@href} class="ax-link"><%= @label %></.link></:primary>
      <:secondary>
        <span :if={@email} class="ax-data-table-identity-email" title={@email}><%= @email %></span>
        <span class="ax-customer-id">
          <span class="ax-label" title={@id_label}>ID</span>
          <IdBadge.id_badge id={@badge_id} id_value={@id_value} label={"Copy " <> @id_label} copy_label={@id_label} variant="plain" />
        </span>
      </:secondary>
    </DataTable.identity_cell>
    """
  end

  defp customer_id_label(%{processor_id: nil}), do: "Customer record ID"

  defp customer_id_label(%{processor: processor}) do
    case processor |> to_string() |> String.downcase() do
      "stripe" -> "Stripe customer ID"
      "braintree" -> "Braintree customer ID"
      _ -> "Processor customer ID"
    end
  end

  defp customer_return_path(mount_path, owner_scope, params) do
    return_params =
      Map.take(
        params,
        ~w(q owner_type has_default_payment_method provider sort direction cursor tab)
      )

    ScopedPath.build(mount_path, "/customers", owner_scope, return_params)
  end

  defp default_payment_method_label(%{default_payment_method_id: nil}) do
    assigns = %{}

    ~H"""
    <span title="No default payment method is set. Other saved methods may still be available.">
      <StatusBadge.status_badge status={:warning} label="Missing" />
    </span>
    """
  end

  defp default_payment_method_label(%{default_payment_method_id: _id}), do: "On file"

  defp customer_filter_fields(assigns) do
    %{
      owner_type_type: owner_type_type,
      owner_type_options: owner_type_options,
      filter_counts: payment_method_counts,
      params: params
    } = assigns

    [
      %{
        id: :q,
        label: "Search",
        placeholder: "Customer name, email, or ID"
      }
    ] ++
      owner_type_filter_fields(owner_type_type, owner_type_options, params) ++
      [
        %{
          id: :has_default_payment_method,
          label: "Default payment method",
          type: :segmented,
          variant: :flat,
          options: [
            {"", "All"},
            {"true", "On file (#{payment_method_counts.on_file})"},
            {"false", "Missing (#{payment_method_counts.missing})"}
          ]
        }
      ] ++ provider_filter_fields(assigns[:available_providers] || [], params)
  end

  defp provider_filter_fields(providers, params) do
    active = Customers.decode_filter(params)[:provider]

    if length(providers) > 1 or not is_nil(active) do
      options =
        Enum.filter(
          [{"stripe", "Stripe"}, {"braintree", "Braintree"}, {"other", "Other"}],
          fn {provider, _label} -> provider in providers or provider == active end
        )

      [
        %{
          id: :provider,
          label: "Payment provider",
          type: :select,
          secondary: true,
          all_label: "All providers",
          options: options
        }
      ]
    else
      []
    end
  end

  defp owner_type_filter_fields(type, options, params) do
    values =
      Enum.map(options, fn
        {value, _label} -> value
        value -> value
      end)

    active_type = Customers.decode_filter(params) |> Map.get(:owner_type)

    if Enum.count(values, &(&1 != "")) > 1 or not is_nil(active_type) do
      options =
        if active_type && active_type not in values,
          do: options ++ [{active_type, active_type}],
          else: options

      [
        %{
          id: :owner_type,
          label: "Owner type",
          type: type,
          all_label: "All owner types",
          options: options
        }
      ]
    else
      []
    end
  end

  defp customer_result_label(1), do: "Showing 1 customer"
  defp customer_result_label(count), do: "Showing #{count} customers"

  defp filter_params(params) do
    params
    |> Customers.decode_filter()
    |> Customers.encode_filter()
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

  defp list_state_copy(state), do: Copy.resource_state_copy(:customers, state)

  defp first_run_empty?(params, summary),
    do: summary.customer_count == 0 and !filter_active?(params)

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

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end

  @doc false
  def page_header(assigns) do
    ~H"""
    <PageHeader.page_header
      title={Copy.customers_list_heading()}
    >

      <:filter_toolbar>
        <DataTable.filter_toolbar
          static_preview?={assigns[:storybook_header_preview?] == true}
          id="customers"
          class="ax-customer-filters"
          filter_fields={customer_filter_fields(assigns)}
          filter_params={filter_params(@params)}
          secondary_label="More filters"
          filters_open={Map.has_key?(filter_params(@params), "provider")}
          path={@table_path}
          show_clear?={false}
        />
      </:filter_toolbar>
    </PageHeader.page_header>
    """
  end
end
