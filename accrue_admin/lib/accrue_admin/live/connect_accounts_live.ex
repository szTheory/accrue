defmodule AccrueAdmin.Live.ConnectAccountsLive do
  @moduledoc false

  use Phoenix.LiveView

  import Ecto.Query

  alias Accrue.Connect.Account
  alias Accrue.Repo

  alias AccrueAdmin.Components.{
    AppShell,
    DataTable,
    FilterChipBar,
    IdBadge,
    PageHeader,
    StatStrip
  }

  alias AccrueAdmin.Copy
  alias AccrueAdmin.Copy.Connect, as: ConnectCopy
  alias AccrueAdmin.OwnerScope
  alias AccrueAdmin.Queries.ConnectAccounts
  alias AccrueAdmin.ScopedPath

  @default_attention "true"

  @impl true
  def mount(_params, session, socket) do
    admin = Map.get(session, "accrue_admin", %{})

    socket =
      socket
      |> assign_shell(admin)
      |> assign(:params, %{})
      |> assign(
        :current_path,
        ScopedPath.build(
          admin["mount_path"] || "/billing",
          "/connect",
          socket.assigns.current_owner_scope
        )
      )
      |> assign(
        :table_path,
        ScopedPath.build(
          admin["mount_path"] || "/billing",
          "/connect",
          socket.assigns.current_owner_scope
        )
      )

    case load_connect_summary(socket.assigns.current_owner_scope) do
      {:ok, summary} ->
        {:ok, socket |> assign(:summary, summary) |> assign(:summary_error?, false)}

      :unavailable ->
        {:ok,
         socket
         |> assign(:summary, empty_connect_summary())
         |> assign(:summary_error?, true)}
    end
  end

  @impl true
  def handle_event("retry-connect-summary", _params, socket) do
    case load_connect_summary(socket.assigns.current_owner_scope) do
      {:ok, summary} ->
        {:noreply, socket |> assign(:summary, summary) |> assign(:summary_error?, false)}

      :unavailable ->
        {:noreply, socket}
    end
  end

  @impl true
  def handle_event("data_table_filter", params, socket) do
    patch_options = AccrueAdmin.DataTableNav.filter_patch_options(params)

    filters =
      params
      |> Map.drop(["_target", "_csrf_token"])
      |> Map.reject(fn {key, _value} -> String.starts_with?(key, "_unused_") end)

    {:noreply,
     AccrueAdmin.DataTableNav.patch_with_filters(
       socket,
       socket.assigns.table_path,
       filters,
       patch_options
     )}
  end

  @impl true
  def handle_params(%{"view" => "all"} = params, _uri, socket) do
    {:noreply, assign(socket, :params, params)}
  end

  def handle_params(params, _uri, socket) do
    if map_size(params) == 0 or map_only_scope?(params) do
      default = build_default_params(socket.assigns[:current_owner_scope], @default_attention)
      to = AccrueAdmin.DataTableNav.merge_query(socket.assigns.table_path, default)

      if connected?(socket) do
        {:noreply, push_patch(socket, to: to, replace: true)}
      else
        {:noreply, assign(socket, :params, default)}
      end
    else
      {:noreply, assign(socket, :params, params)}
    end
  end

  @impl true
  def render(assigns) do
    assigns = Map.put_new(assigns, :summary_error?, false)
    assigns = assign_new(assigns, :csp_nonce, fn -> nil end)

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
      <style :if={@csp_nonce} nonce={@csp_nonce} id="ax-connect-account-link-styles">
        html.accrue-admin[data-admin-profile="accrue"] .ax-data-table-grid .ax-connect-account-link,
        html.accrue-admin[data-admin-profile="accrue"] .ax-data-table-grid .ax-connect-account-link:hover,
        html.accrue-admin[data-admin-profile="accrue"] .ax-data-table-grid .ax-connect-account-link:focus-visible,
        html.accrue-admin[data-admin-profile="accrue"] .ax-data-table-card .ax-connect-account-link,
        html.accrue-admin[data-admin-profile="accrue"] .ax-data-table-card .ax-connect-account-link:hover,
        html.accrue-admin[data-admin-profile="accrue"] .ax-data-table-card .ax-connect-account-link:focus-visible {
          text-decoration-line: underline;
          text-decoration-color: currentColor;
          text-underline-offset: 0.15em;
        }
      </style>
      <section class="ax-page">
        <PageHeader.page_header
          breadcrumb_group="Connect"
          breadcrumbs={[
            %{label: Copy.connect_accounts_breadcrumb_connect()}
          ]}
          title={Copy.connect_accounts_list_heading()}
        >
          <:description>
            <p class="ax-body"><%= ConnectCopy.connect_accounts_list_subtitle(@params) %></p>
          </:description>

          <:stat_strip :if={not @summary_error? and @summary.total_count > 0}>
            <div class="ax-stack-xs">
              <StatStrip.stat_strip label={Copy.connect_accounts_kpi_section_aria_label()}>
                <:stat
                  label={Copy.connect_accounts_kpi_label_accounts()}
                  value={Integer.to_string(@summary.total_count)}
                />
                <:stat
                  label={Copy.connect_accounts_kpi_label_charges_enabled()}
                  value={Integer.to_string(@summary.charges_enabled_count)}
                />
                <:stat
                  label={Copy.connect_accounts_kpi_label_overrides()}
                  value={Integer.to_string(@summary.override_count)}
                />
              </StatStrip.stat_strip>
              <p class="ax-body">
                <%= Copy.connect_accounts_kpi_meta_all_accounts() %>;
                <%= Copy.connect_accounts_kpi_meta_capability_onboarding() %>;
                <%= Copy.connect_accounts_kpi_meta_platform_fee_override() %>.
                Current filters apply to the result list below.
              </p>
            </div>
          </:stat_strip>

          <:filter_toolbar>
            <DataTable.filter_toolbar
              id="connect-accounts"
              filter_fields={connect_filter_fields(@params)}
              filter_params={filter_params(@params)}
              path={@table_path}
              preserve_params={Map.take(@params, ["view"])}
              clear_href={attention_href(@table_path)}
              clear_visible={filter_active?(@params)}
            />
          </:filter_toolbar>
        </PageHeader.page_header>

        <div
          :if={@summary_error?}
          class="ax-card ax-data-table-unavailable"
          data-role="unavailable-state"
          role="alert"
        >
          <p class="ax-empty-title"><%= ConnectCopy.connect_accounts_error_heading() %></p>
          <p class="ax-body"><%= ConnectCopy.connect_accounts_error_view_failed() %></p>
          <button
            type="button"
            phx-click="retry-connect-summary"
            class="ax-button ax-button-secondary"
            data-role="retry-summary-read"
          >
            Retry
          </button>
        </div>

        <.live_component
          :if={!@summary_error?}
          module={DataTable}
          id="connect-accounts"
          query_module={ConnectAccounts}
          current_owner_scope={@current_owner_scope}
          path={@table_path}
          params={@params}
          list_id="connect-accounts"
          list_state={list_state(@params)}
          empty_reason={empty_reason(@params, @summary)}
          loading_fixture={phase197_loading_fixture?(@params)}
          loading_label={list_state_copy(:loading).heading}
          unavailable_title={ConnectCopy.connect_accounts_error_heading()}
          unavailable_copy={ConnectCopy.connect_accounts_error_view_failed()}
          render_filter_toolbar={false}
          clear_href={attention_href(@table_path)}
          row_label={Copy.connect_accounts_list_result_label_pair()}
          filter_submit_label={Copy.connect_accounts_apply_filters()}
          columns={[
            %{
              label: Copy.connect_accounts_table_column_account(),
              width: 18,
              render: &account_link(&1, @admin_mount_path, @current_owner_scope, @params, :table)
            },
            %{label: Copy.connect_accounts_table_column_owner(), width: 18, render: &owner_summary(&1, @current_owner_scope)},
            %{label: ConnectCopy.connect_accounts_table_column_contact(), width: 16, render: &contact_summary/1},
            %{label: Copy.connect_accounts_table_column_readiness(), width: 24, render: &readiness_summary(&1, @current_owner_scope)},
            %{label: Copy.connect_accounts_table_column_override(), width: 12, render: &override_summary(&1, @current_owner_scope)},
            %{label: Copy.connect_accounts_table_column_status(), width: 12, render: &status_summary/1}
          ]}
          card_title={&account_link(&1, @admin_mount_path, @current_owner_scope, @params, :card)}
          card_fields={[
            %{label: Copy.connect_accounts_table_column_owner(), render: &owner_summary(&1, @current_owner_scope)},
            %{label: ConnectCopy.connect_accounts_table_column_contact(), render: &contact_summary/1},
            %{label: Copy.connect_accounts_table_column_readiness(), render: &readiness_summary(&1, @current_owner_scope)},
            %{label: Copy.connect_accounts_table_column_override(), render: &override_summary(&1, @current_owner_scope)},
            %{label: Copy.connect_accounts_table_column_status(), render: &status_summary/1}
          ]}
          filter_fields={connect_filter_fields(@params)}
          empty_action_href={
            if empty_reason(@params, @summary) == "queue",
              do: clear_all_href(@params, @table_path)
          }
          empty_action_label={
            if empty_reason(@params, @summary) == "queue",
              do: "View all " <> elem(Copy.connect_accounts_list_result_label_pair(), 1)
          }
          empty_title={empty_title(@params, @summary)}
          empty_copy={empty_copy(@params, @summary)}
          filtered_empty_title={empty_title(@params, @summary)}
          filtered_empty_copy={empty_copy(@params, @summary)}
        >
          <:list_status :let={status}>
            <div class="ax-stack-sm">
              <span class="ax-label">Connect presets</span>
              <DataTable.view_nav
                label="Connect presets"
                items={[
                  %{
                    label: "Needs attention",
                    current: queue_active?(@params),
                    href: attention_href(@table_path)
                  },
                  %{
                    label: "All accounts",
                    current: Map.get(@params, "view") == "all",
                    href: clear_all_href(@params, @table_path)
                  }
                ]}
              />
            </div>
            <FilterChipBar.filter_chip_bar
              compact={true}
              items={connect_filter_chips(@params, @table_path)}
              label="Connect account filters"
              result_count={status.result_count}
              result_label={Copy.connect_accounts_list_result_label_pair()}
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
    |> assign(:page_title, Copy.connect_accounts_page_title())
    |> assign(:brand, admin["brand"] || default_brand())
    |> assign(:theme, admin["theme"] || "system")
    |> assign(:csp_nonce, admin["csp_nonce"])
    |> assign(:brand_css_path, admin["brand_css_path"])
    |> assign(:assets_css_path, admin["assets_css_path"])
    |> assign(:assets_js_path, admin["assets_js_path"])
    |> assign(:admin_mount_path, admin["mount_path"] || "/billing")
    |> assign(:current_path, admin_path(admin, "/connect"))
  end

  defp connect_filter_fields(params) do
    [
      %{
        id: :q,
        label: "Search connected accounts",
        placeholder: "Stripe account ID, email, or owner ID"
      },
      %{
        id: :type,
        label: "Account type",
        type: :datalist,
        options: [
          {"standard", Copy.connect_accounts_filter_option_type_standard()},
          {"express", Copy.connect_accounts_filter_option_type_express()},
          {"custom", Copy.connect_accounts_filter_option_type_custom()}
        ]
      },
      %{
        id: :charges_enabled,
        label: "Charges enabled",
        secondary: true,
        type: :select,
        all_label: "All charge settings",
        options: [
          {"true", Copy.connect_accounts_filter_option_charges_enabled()},
          {"false", Copy.connect_accounts_filter_option_charges_disabled()}
        ]
      },
      %{
        id: :payouts_enabled,
        label: "Payouts enabled",
        secondary: true,
        type: :select,
        all_label: "All payout settings",
        options: [
          {"true", Copy.connect_accounts_filter_option_payouts_enabled()},
          {"false", Copy.connect_accounts_filter_option_payouts_disabled()}
        ]
      },
      %{
        id: :details_submitted,
        label: "Details submitted",
        secondary: true,
        type: :select,
        all_label: "All verification states",
        options: [
          {"true", Copy.connect_accounts_filter_option_onboarding_submitted()},
          {"false", Copy.connect_accounts_filter_option_onboarding_pending()}
        ]
      },
      %{
        id: :deauthorized,
        label: "Authorization",
        secondary: true,
        type: :select,
        all_label: "All authorization states",
        options: [
          {"true", Copy.connect_accounts_filter_option_authorization_deauthorized()},
          {"false", Copy.connect_accounts_filter_option_authorization_active()}
        ]
      }
    ]
    |> Enum.map(fn
      %{id: :type, options: options} = field ->
        current_type = Map.get(params, "type")
        known_values = Enum.map(options, fn {value, _label} -> value end)

        if is_binary(current_type) and current_type != "" and current_type not in known_values do
          %{field | options: options ++ [{current_type, "Current type: #{current_type}"}]}
        else
          field
        end

      field ->
        field
    end)
  end

  defp filter_params(params) do
    params
    |> ConnectAccounts.decode_filter()
    |> ConnectAccounts.encode_filter()
    |> Map.new(fn {key, value} -> {to_string(key), to_string(value)} end)
  end

  defp connect_filter_chips(params, table_path) do
    params
    |> filter_params()
    |> Enum.reject(fn {key, value} -> key == "needs_attention" and value == "true" end)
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
  end

  defp filter_chip_label("q"), do: Copy.connect_accounts_filter_label_search()
  defp filter_chip_label("type"), do: Copy.connect_accounts_filter_label_type()
  defp filter_chip_label("charges_enabled"), do: Copy.connect_accounts_filter_label_charges()
  defp filter_chip_label("payouts_enabled"), do: Copy.connect_accounts_filter_label_payouts()
  defp filter_chip_label("details_submitted"), do: Copy.connect_accounts_filter_label_onboarding()
  defp filter_chip_label("deauthorized"), do: Copy.connect_accounts_filter_label_authorization()
  defp filter_chip_label("needs_attention"), do: Copy.connect_accounts_list_default_lens_label()
  defp filter_chip_label(key), do: humanize(key)

  defp filter_chip_value("charges_enabled", "true"),
    do: Copy.connect_accounts_filter_option_charges_enabled()

  defp filter_chip_value("charges_enabled", "false"),
    do: Copy.connect_accounts_filter_option_charges_disabled()

  defp filter_chip_value("payouts_enabled", "true"),
    do: Copy.connect_accounts_filter_option_payouts_enabled()

  defp filter_chip_value("payouts_enabled", "false"),
    do: Copy.connect_accounts_filter_option_payouts_disabled()

  defp filter_chip_value("details_submitted", "true"),
    do: Copy.connect_accounts_filter_option_onboarding_submitted()

  defp filter_chip_value("details_submitted", "false"),
    do: Copy.connect_accounts_filter_option_onboarding_pending()

  defp filter_chip_value("deauthorized", "true"),
    do: Copy.connect_accounts_filter_option_authorization_deauthorized()

  defp filter_chip_value("deauthorized", "false"),
    do: Copy.connect_accounts_filter_option_authorization_active()

  defp filter_chip_value(_key, value), do: value

  defp clear_all_href(_params, table_path) do
    AccrueAdmin.DataTableNav.merge_query(table_path, %{
      "view" => "all",
      "q" => nil,
      "type" => nil,
      "charges_enabled" => nil,
      "payouts_enabled" => nil,
      "details_submitted" => nil,
      "deauthorized" => nil,
      "needs_attention" => nil,
      "cursor" => nil,
      "phase197_state" => nil
    })
  end

  defp attention_href(table_path) do
    AccrueAdmin.DataTableNav.merge_query(table_path, %{
      "view" => nil,
      "needs_attention" => @default_attention,
      "q" => nil,
      "type" => nil,
      "charges_enabled" => nil,
      "payouts_enabled" => nil,
      "details_submitted" => nil,
      "deauthorized" => nil,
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
      queue_active?(params) and not non_lens_filter_active?(params) -> "queue"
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
    cond do
      first_run_empty?(params, summary) -> :first_run_empty
      queue_active?(params) and not non_lens_filter_active?(params) -> :queue_empty
      filter_active?(params) -> :filtered_empty
      true -> :first_run_empty
    end
  end

  defp list_state_copy(state), do: Copy.resource_state_copy(:connect_accounts, state)

  defp first_run_empty?(params, summary),
    do:
      Map.get(params, "view") == "all" and summary.total_count == 0 and
        !non_lens_filter_active?(params)

  defp non_lens_filter_active?(params) do
    params
    |> filter_params()
    |> Map.drop(["needs_attention"])
    |> Kernel.!=(%{})
  end

  defp queue_active?(params),
    do:
      Map.get(params, "needs_attention") == @default_attention and
        Map.get(params, "view") != "all"

  defp build_default_params(%{mode: :organization, organization_slug: slug}, needs_attention)
       when is_binary(slug) do
    %{"needs_attention" => needs_attention, "org" => slug}
  end

  defp build_default_params(_scope, needs_attention), do: %{"needs_attention" => needs_attention}

  defp phase197_loading_fixture?(params) do
    Application.get_env(:accrue_admin, :env) == :test and
      Map.get(params, "phase197_state") == "loading-skeleton"
  end

  defp connect_summary(owner_scope) do
    accounts = scoped_accounts(owner_scope)

    %{
      total_count: Repo.aggregate(accounts, :count, :id),
      charges_enabled_count:
        accounts
        |> where([account], fragment("?->>'charges_enabled' = 'true'", account.data))
        |> Repo.aggregate(:count, :id),
      details_submitted_count:
        accounts
        |> where([account], fragment("?->>'details_submitted' = 'true'", account.data))
        |> Repo.aggregate(:count, :id),
      deauthorized_count:
        accounts
        |> where([account], not is_nil(account.deauthorized_at))
        |> Repo.aggregate(:count, :id),
      override_count:
        accounts
        |> where(
          [account],
          fragment("?->'platform_fee_override' IS NOT NULL", account.data)
        )
        |> Repo.aggregate(:count, :id)
    }
  end

  defp load_connect_summary(owner_scope) do
    {:ok, connect_summary(owner_scope)}
  rescue
    _error in DBConnection.ConnectionError -> :unavailable
  end

  defp empty_connect_summary do
    %{
      total_count: 0,
      charges_enabled_count: 0,
      details_submitted_count: 0,
      deauthorized_count: 0,
      override_count: 0
    }
  end

  defp scoped_accounts(%{mode: :organization, organization_id: organization_id}) do
    Account
    |> where(
      [account],
      account.owner_type == "Organization" and account.owner_id == ^organization_id
    )
  end

  defp scoped_accounts(_owner_scope), do: Account

  defp account_link(row, mount_path, owner_scope, params, presentation) do
    filters = filter_params(params)
    return_params = Map.take(params, ["view"]) |> Map.merge(stringify_keys(filters))
    return_to = ScopedPath.build(mount_path, "/connect", owner_scope, return_params)

    href =
      ScopedPath.build(mount_path, "/connect/#{row.id}", owner_scope, %{
        "return_to" => return_to
      })

    assigns = %{
      href: href,
      label: row.email || row.stripe_account_id || to_string(row.id),
      badge_id:
        "ax-id-badge-connected-account-#{row.id}#{if presentation == :card, do: "-card", else: ""}",
      id_value: row.stripe_account_id || to_string(row.id)
    }

    ~H"""
    <DataTable.identity_cell label={@label}>
      <:primary><.link href={@href} class="ax-link ax-connect-account-link"><%= @label %></.link></:primary>
      <:secondary><IdBadge.id_badge id={@badge_id} id_value={@id_value} label="Copy connected account ID" copy_label="connected account ID" variant="plain" /></:secondary>
    </DataTable.identity_cell>
    """
  end

  defp stringify_keys(map),
    do: Map.new(map, fn {key, value} -> {to_string(key), to_string(value)} end)

  defp owner_summary(row, owner_scope) do
    case OwnerScope.billed_organization_name(row, owner_scope) do
      nil ->
        "#{row.owner_type || Copy.connect_accounts_row_owner_fallback()} #{row.owner_id || "--"}"

      organization_name ->
        organization_name
    end
  end

  defp contact_summary(row) do
    [
      if(is_binary(row.country) and row.country != "", do: String.upcase(row.country)),
      if(is_binary(row.email) and row.email != "", do: row.email)
    ]
    |> Enum.reject(&is_nil/1)
    |> case do
      [] -> ConnectCopy.connect_accounts_contact_unavailable()
      values -> Enum.join(values, " · ")
    end
  end

  defp readiness_summary(row, owner_scope) do
    case load_scoped_account(row.id, owner_scope) do
      nil ->
        ConnectCopy.connect_accounts_snapshot_unknown()

      account ->
        facts = [
          provider_fact(account, "charges_enabled", "charges enabled", "charges disabled"),
          provider_fact(account, "payouts_enabled", "payouts enabled", "payouts disabled"),
          provider_fact(
            account,
            "details_submitted",
            "details submitted",
            "onboarding incomplete"
          )
        ]

        if Enum.all?(facts, &(&1 == "Unknown")) do
          ConnectCopy.connect_accounts_snapshot_unknown()
        else
          "Last stored Stripe snapshot: " <>
            Enum.join(facts, Copy.connect_accounts_readiness_joiner())
        end
    end
  end

  defp provider_fact(account, key, true_label, false_label) do
    case Map.fetch(account.data || %{}, key) do
      {:ok, true} -> true_label
      {:ok, false} -> false_label
      _ -> Copy.connect_account_enabled_label_unknown()
    end
  end

  defp override_summary(row, owner_scope) do
    case load_scoped_account(row.id, owner_scope) do
      nil ->
        Copy.connect_accounts_override_default_only()

      account ->
        if has_override?(account),
          do: Copy.connect_accounts_override_saved(),
          else: Copy.connect_accounts_override_default_only()
    end
  end

  defp load_scoped_account(id, %{mode: :organization, organization_id: organization_id}) do
    Repo.one(
      from(account in Account,
        where:
          account.id == ^id and account.owner_type == "Organization" and
            account.owner_id == ^organization_id
      )
    )
  end

  defp load_scoped_account(id, _owner_scope), do: Repo.get(Account, id)

  defp status_summary(%{deauthorized_at: %DateTime{}}),
    do: ConnectCopy.connect_accounts_status_local_deauthorization()

  defp status_summary(_row), do: ConnectCopy.connect_accounts_status_no_deauthorization()

  defp has_override?(account) do
    account
    |> platform_fee_override()
    |> map_size()
    |> Kernel.>(0)
  end

  defp platform_fee_override(account) do
    account.data
    |> Kernel.||(%{})
    |> Map.get("platform_fee_override", %{})
    |> case do
      value when is_map(value) -> value
      _ -> %{}
    end
  end

  defp admin_path(admin, suffix), do: (admin["mount_path"] || "/billing") <> suffix

  defp map_only_scope?(params) do
    params != %{} and Map.keys(params) -- ["org"] == []
  end

  defp humanize(value) when is_binary(value) do
    value
    |> String.replace("_", " ")
    |> String.split()
    |> Enum.map_join(" ", &String.capitalize/1)
  end

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end
end
