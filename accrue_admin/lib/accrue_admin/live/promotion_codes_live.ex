defmodule AccrueAdmin.Live.PromotionCodesLive do
  @moduledoc false

  use Phoenix.LiveView

  import Ecto.Query

  alias Accrue.Billing.PromotionCode
  alias Accrue.Repo

  alias AccrueAdmin.Components.{
    AppShell,
    DataTable,
    FilterChipBar,
    FlashGroup,
    IdBadge,
    PageHeader,
    StatStrip,
    Timestamp
  }

  alias AccrueAdmin.Copy
  alias AccrueAdmin.Queries.PromotionCodes

  @default_active "true"

  @impl true
  def mount(_params, session, socket) do
    admin = Map.get(session, "accrue_admin", %{})

    socket =
      socket
      |> assign_shell(admin)
      |> assign(:params, %{})
      |> assign(
        :current_path,
        scoped_path(
          admin["mount_path"] || "/billing",
          "/promotion-codes",
          socket.assigns.current_owner_scope
        )
      )
      |> assign(
        :table_path,
        scoped_path(
          admin["mount_path"] || "/billing",
          "/promotion-codes",
          socket.assigns.current_owner_scope
        )
      )

    case load_promotion_code_summary() do
      {:ok, summary} ->
        {:ok, socket |> assign(:summary, summary) |> assign(:summary_error?, false)}

      :unavailable ->
        {:ok,
         socket
         |> assign(:summary, empty_promotion_code_summary())
         |> assign(:summary_error?, true)}
    end
  end

  @impl true
  def handle_event("retry-promotion-code-summary", _params, socket) do
    case load_promotion_code_summary() do
      {:ok, summary} ->
        {:noreply, socket |> assign(:summary, summary) |> assign(:summary_error?, false)}

      :unavailable ->
        {:noreply, socket}
    end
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
      default = build_default_params(socket.assigns[:current_owner_scope], @default_active)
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
    assigns = Map.put_new(assigns, :summary_error?, false)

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

        <FlashGroup.flash_group flashes={flash_messages(@flash)} />

        <div
          :if={@summary_error?}
          class="ax-card ax-data-table-unavailable"
          data-role="unavailable-state"
          role="alert"
        >
          <p class="ax-empty-title">Promotion codes unavailable</p>
          <p class="ax-body">Promotion-code catalog totals could not be loaded. Retry to continue.</p>
          <button
            type="button"
            phx-click="retry-promotion-code-summary"
            class="ax-button ax-button-secondary"
            data-role="retry-summary-read"
          >
            Retry
          </button>
        </div>

        <.live_component
          :if={!@summary_error?}
          module={DataTable}
          row_label={Copy.promotion_codes_list_result_label_pair()}
          unavailable_title="Promotion codes unavailable"
          unavailable_copy="Promotion-code records could not be loaded. Try again."
          id="promotion-codes"
          query_module={PromotionCodes}
          current_owner_scope={@current_owner_scope}
          path={@table_path}
          params={@params}
          list_id="promotion-codes"
          list_state={list_state(@params)}
          empty_reason={empty_reason(@params, @summary)}
          loading_fixture={phase197_loading_fixture?(@params)}
          loading_label={list_state_copy(:loading).heading}
          render_filter_toolbar={false}
          clear_href={@table_path}
          columns={[
            %{label: Copy.promotion_codes_table_column_code(), render: &promotion_code_link(&1, @admin_mount_path, @current_owner_scope, @params, :table)},
            %{label: Copy.promotion_codes_table_column_status(), render: &status_summary(&1, :table)},
            %{label: Copy.promotion_codes_table_column_coupon(), render: &coupon_link(&1, @admin_mount_path, @current_owner_scope)},
            %{label: Copy.promotion_codes_table_column_expires(), render: &expires_summary(&1, :table)},
            %{label: Copy.promotion_codes_table_column_redemptions(), render: &redemption_summary/1}
          ]}
          card_title={&promotion_code_link(&1, @admin_mount_path, @current_owner_scope, @params, :card)}
          card_fields={[
            %{label: Copy.promotion_codes_table_column_status(), render: &status_summary(&1, :card)},
            %{label: Copy.promotion_codes_table_column_coupon(), render: &coupon_label/1},
            %{label: Copy.promotion_codes_table_column_expires(), render: &expires_summary(&1, :card)},
            %{label: "Redemption count", render: &redemption_count_summary/1},
            %{label: "Redemption limit", render: &max_redemptions_summary/1}
          ]}
          filter_fields={promotion_code_filter_fields()}
          empty_action_href={if empty_reason(@params, @summary) == "queue", do: clear_all_href(@params, @table_path), else: @table_path}
          empty_action_label={if empty_reason(@params, @summary) == "queue", do: "View all " <> elem(Copy.promotion_codes_list_result_label_pair(), 1), else: "Reset filters"}
          empty_title={empty_title(@params, @summary)}
          empty_copy={empty_copy(@params, @summary)}
          filtered_empty_title={empty_title(@params, @summary)}
          filtered_empty_copy={empty_copy(@params, @summary)}
        >
          <:list_status :let={status}>
            <FilterChipBar.filter_chip_bar
              compact={true}
              items={promotion_code_lens_chips(@params, @table_path)}
              label="Promotion code view"
              result_count={status.result_count}
              result_label={Copy.promotion_codes_list_result_label_pair()}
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
    |> assign(:page_title, Copy.promotion_codes_page_title_index())
    |> assign(:brand, admin["brand"] || default_brand())
    |> assign(:theme, admin["theme"] || "system")
    |> assign(:csp_nonce, admin["csp_nonce"])
    |> assign(:brand_css_path, admin["brand_css_path"])
    |> assign(:assets_css_path, admin["assets_css_path"])
    |> assign(:assets_js_path, admin["assets_js_path"])
    |> assign(:admin_mount_path, admin["mount_path"] || "/billing")
    |> assign(:current_path, admin_path(admin, "/promotion-codes"))
  end

  defp promotion_code_summary do
    now = DateTime.utc_now()

    %{
      total_count: Repo.aggregate(PromotionCode, :count, :id),
      active_count:
        PromotionCode
        |> where([promotion_code], promotion_code.active == true)
        |> Repo.aggregate(:count, :id),
      inactive_count:
        PromotionCode
        |> where([promotion_code], promotion_code.active == false)
        |> Repo.aggregate(:count, :id),
      expiring_count:
        PromotionCode
        |> where(
          [promotion_code],
          not is_nil(promotion_code.expires_at) and promotion_code.expires_at >= ^now
        )
        |> Repo.aggregate(:count, :id),
      redeemed_count:
        PromotionCode
        |> select([promotion_code], coalesce(sum(promotion_code.times_redeemed), 0))
        |> Repo.one()
        |> Kernel.||(0)
    }
  end

  defp load_promotion_code_summary do
    {:ok, promotion_code_summary()}
  rescue
    _error in DBConnection.ConnectionError -> :unavailable
  end

  defp empty_promotion_code_summary do
    %{
      total_count: 0,
      active_count: 0,
      inactive_count: 0,
      expiring_count: 0,
      redeemed_count: 0
    }
  end

  defp catalog_totals_present?(summary) do
    summary.total_count > 0 or summary.active_count > 0 or summary.expiring_count > 0
  end

  defp promotion_code_link(row, mount_path, owner_scope, params, surface) do
    label = promotion_code_code_label(row)
    return_to = promotion_code_return_path(mount_path, owner_scope, params)

    href =
      AccrueAdmin.ScopedPath.build(mount_path, "/promotion-codes/#{row.id}", owner_scope, %{
        "return_to" => return_to
      })

    processor_id? = is_binary(row.processor_id) and row.processor_id != ""

    assigns = %{
      href: href,
      label: label,
      badge_id: "ax-id-badge-promotion-code-#{surface}-#{row.id}",
      id_value: if(processor_id?, do: row.processor_id, else: to_string(row.id)),
      id_label:
        if(processor_id?, do: "Copy processor code ID", else: "Copy local promotion code ID"),
      copy_label: if(processor_id?, do: "processor code ID", else: "local promotion code ID")
    }

    ~H"""
    <DataTable.identity_cell label={@label}>
      <:primary><.link href={@href} class="ax-link"><%= @label %></.link></:primary>
      <:secondary><IdBadge.id_badge id={@badge_id} id_value={@id_value} label={@id_label} copy_label={@copy_label} variant="plain" /></:secondary>
    </DataTable.identity_cell>
    """
  end

  defp promotion_code_code_label(%{code: code}) when is_binary(code) and code != "", do: code
  defp promotion_code_code_label(_row), do: Copy.PromotionCode.promotion_code_unknown_value()

  defp promotion_code_return_path(mount_path, owner_scope, params) do
    filters = filter_params(params)
    view = Map.take(params, ["view"])

    AccrueAdmin.ScopedPath.build(
      mount_path,
      "/promotion-codes",
      owner_scope,
      Map.merge(filters, view)
    )
  end

  defp coupon_link(%{coupon_id: nil}, _mount_path, _owner_scope),
    do: Copy.promotion_codes_coupon_none_label()

  defp coupon_link(
         %{coupon_id: coupon_id, joined_coupon_id: coupon_id} = row,
         mount_path,
         owner_scope
       )
       when is_binary(coupon_id),
       do:
         safe_link(
           scoped_path(mount_path, "/coupons/#{coupon_id}", owner_scope),
           coupon_label(row)
         )

  defp coupon_link(%{coupon_id: coupon_id}, _mount_path, _owner_scope)
       when is_binary(coupon_id),
       do: Copy.PromotionCode.promotion_code_coupon_unavailable(coupon_id)

  defp coupon_link(_row, _mount_path, _owner_scope),
    do: "Parent coupon could not be verified"

  defp coupon_label(%{coupon_name: nil, coupon_id: nil}),
    do: Copy.promotion_codes_coupon_none_label()

  defp coupon_label(%{
         coupon_id: coupon_id,
         joined_coupon_id: coupon_id,
         coupon_name: coupon_name
       })
       when is_binary(coupon_id) and is_binary(coupon_name) and coupon_name != "",
       do: coupon_name

  defp coupon_label(%{coupon_id: coupon_id, joined_coupon_id: coupon_id})
       when is_binary(coupon_id),
       do: coupon_id

  defp coupon_label(%{coupon_id: coupon_id}) when is_binary(coupon_id),
    do: Copy.PromotionCode.promotion_code_coupon_unavailable(coupon_id)

  defp coupon_label(_row), do: "Parent coupon could not be verified"

  defp status_summary(%{active: true}, _surface), do: Copy.promotion_codes_status_active()
  defp status_summary(%{active: false}, _surface), do: Copy.promotion_codes_status_inactive()
  defp status_summary(_row, _surface), do: Copy.PromotionCode.promotion_code_status_unknown()

  defp redemption_summary(row) do
    case {row.times_redeemed, row.max_redemptions} do
      {used, max} when is_integer(used) and is_integer(max) -> "#{used} of #{max}"
      {used, _max} when is_integer(used) -> Integer.to_string(used)
      _ -> Copy.PromotionCode.promotion_code_redemptions_unknown()
    end
  end

  defp redemption_count_summary(%{times_redeemed: count}) when is_integer(count),
    do: Integer.to_string(count)

  defp redemption_count_summary(_row),
    do: Copy.PromotionCode.promotion_code_redemptions_unknown()

  defp max_redemptions_summary(%{max_redemptions: limit}) when is_integer(limit),
    do: "#{limit} max"

  defp max_redemptions_summary(%{max_redemptions: nil}),
    do: Copy.promotion_code_kpi_meta_unlimited_cap()

  defp max_redemptions_summary(_row),
    do: Copy.PromotionCode.promotion_code_unknown_value()

  defp expires_summary(%{expires_at: %DateTime{} = value} = row, surface) do
    assigns = %{value: value, id: "promotion-code-row-expires-#{surface}-#{row.id}"}

    ~H"""
    <Timestamp.timestamp value={@value} id={@id} />
    """
  end

  defp expires_summary(_row, _surface), do: Copy.promotion_codes_expires_summary_no_expiry()

  defp promotion_code_filter_fields do
    [
      %{
        id: :q,
        label: "Search promotion codes",
        placeholder: "Code, processor ID, or coupon name"
      },
      %{
        id: :active,
        label: Copy.promotion_codes_filter_label_status(),
        type: :segmented,
        options: [
          {"", "All"},
          {"true", Copy.promotion_codes_filter_option_active()},
          {"false", Copy.promotion_codes_filter_option_inactive()}
        ]
      },
      %{
        id: :coupon_id,
        label: "Exact associated Coupon ID",
        placeholder: "Exact associated Coupon ID",
        secondary: true
      }
    ]
  end

  defp filter_params(params) do
    params
    |> PromotionCodes.decode_filter()
    |> PromotionCodes.encode_filter()
    |> Map.new(fn {key, value} -> {to_string(key), to_string(value)} end)
  end

  defp promotion_code_lens_chips(params, table_path) do
    active_default? = default_active?(params)
    all_active? = Map.get(params, "view") == "all"
    clear_href = clear_all_href(params, table_path)

    filter_chips =
      params
      |> filter_params()
      |> Enum.reject(fn {key, value} -> key == "active" and value == @default_active end)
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

    [
      %{
        id: :active_codes,
        label: Copy.promotion_codes_list_default_lens_label(),
        tone: :cobalt,
        active: active_default?,
        remove_href: if(active_default?, do: clear_href)
      },
      %{
        id: :view_all,
        label: Copy.promotion_codes_list_all_lens_label(),
        tone: :slate,
        active: active_default? or all_active?,
        href: if(active_default?, do: clear_href)
      }
    ] ++ filter_chips
  end

  defp filter_chip_label("q"), do: Copy.promotion_codes_filter_label_search()
  defp filter_chip_label("active"), do: Copy.promotion_codes_filter_label_status()
  defp filter_chip_label("coupon_id"), do: Copy.promotion_codes_filter_label_coupon_id()
  defp filter_chip_label(key), do: humanize(key)

  defp filter_chip_value("active", "true"), do: Copy.promotion_codes_filter_option_active()
  defp filter_chip_value("active", "false"), do: Copy.promotion_codes_filter_option_inactive()
  defp filter_chip_value(_key, value), do: value

  defp clear_all_href(_params, table_path) do
    AccrueAdmin.DataTableNav.merge_query(table_path, %{
      "view" => "all",
      "q" => nil,
      "active" => nil,
      "coupon_id" => nil,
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
      default_active?(params) -> "queue"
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
      default_active?(params) -> :queue_empty
      filter_active?(params) -> :filtered_empty
      true -> :first_run_empty
    end
  end

  defp list_state_copy(state), do: Copy.resource_state_copy(:promotion_codes, state)

  defp first_run_empty?(params, summary),
    do: Map.get(params, "view") == "all" and summary.total_count == 0 and !filter_active?(params)

  defp default_active?(params),
    do: Map.get(params, "active") == @default_active and Map.get(params, "view") != "all"

  defp build_default_params(%{mode: :organization, organization_slug: slug}, active)
       when is_binary(slug) do
    %{"active" => active, "org" => slug}
  end

  defp build_default_params(_scope, active), do: %{"active" => active}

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

  defp safe_link(href, label) do
    Phoenix.HTML.raw(
      ~s(<a href="#{href}" class="ax-link ax-record-label" title="#{escape(label)}">#{escape(label)}</a>)
    )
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

  defp escape(value), do: value |> Phoenix.HTML.html_escape() |> Phoenix.HTML.safe_to_string()

  defp humanize(value) when is_binary(value) do
    value
    |> String.replace("_", " ")
    |> String.split()
    |> Enum.map_join(" ", &String.capitalize/1)
  end

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end

  @doc false
  def page_header(assigns) do
    ~H"""
    <PageHeader.page_header
      breadcrumb_group="Catalog"
      breadcrumbs={[
        %{label: Copy.promotion_codes_breadcrumb_index()}
      ]}
      title={Copy.promotion_codes_list_heading()}
    >
      <:description>
        <p class="ax-body"><%= Copy.promotion_codes_list_subtitle() %></p>
      </:description>

      <:stat_strip>
        <StatStrip.stat_strip
          :if={!@summary_error? and catalog_totals_present?(@summary)}
          label={Copy.promotion_codes_index_kpi_section_aria_label()}
        >
          <:stat
            label={Copy.promotion_codes_kpi_label_codes()}
            value={Integer.to_string(@summary.total_count)}
          />
          <:stat
            label={Copy.promotion_codes_kpi_label_active()}
            value={Integer.to_string(@summary.active_count)}
          />
          <:stat
            label={Copy.promotion_codes_kpi_label_expiring()}
            value={Integer.to_string(@summary.expiring_count)}
          />
        </StatStrip.stat_strip>
      </:stat_strip>

      <:filter_toolbar>
        <DataTable.filter_toolbar
          static_preview?={assigns[:storybook_header_preview?] == true}
          id="promotion-codes"
          filter_fields={promotion_code_filter_fields()}
          filter_params={filter_params(@params)}
          path={@table_path}
          preserve_params={Map.take(@params, ["view"])}
          clear_href={@table_path}
          clear_visible={filter_active?(@params)}
        />
      </:filter_toolbar>
    </PageHeader.page_header>
    """
  end
end
