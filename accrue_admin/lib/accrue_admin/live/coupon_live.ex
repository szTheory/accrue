defmodule AccrueAdmin.Live.CouponLive do
  @moduledoc false

  use Phoenix.LiveView

  import Ecto.Query

  alias Accrue.Billing.{Coupon, PromotionCode}
  alias Accrue.Repo

  alias AccrueAdmin.Components.{
    AppShell,
    Detail,
    IdBadge,
    StatusBadge
  }

  alias AccrueAdmin.Components.Timestamp

  alias AccrueAdmin.ScopedPath

  @impl true
  def mount(%{"id" => coupon_id}, session, socket) do
    admin = Map.get(session, "accrue_admin", %{})

    case read_coupon(coupon_id) do
      :unavailable ->
        {:ok,
         socket
         |> assign_shell(admin)
         |> assign(:coupon_id, coupon_id)
         |> assign(:coupon_missing_fields, MapSet.new())
         |> assign(:coupon, nil)
         |> assign(:promotion_codes, [])
         |> assign(:read_unavailable?, true)}

      nil ->
        {:ok,
         socket
         |> put_flash(:error, AccrueAdmin.Copy.coupon_not_found())
         |> redirect(to: admin_path(admin, "/coupons"))}

      {:ok, coupon, codes} ->
        {:ok,
         socket
         |> assign_shell(admin)
         |> assign(:coupon_id, coupon_id)
         |> assign(:coupon_missing_fields, MapSet.new())
         |> assign(:coupon, coupon)
         |> assign(:promotion_codes, codes)
         |> assign(:read_unavailable?, false)}
    end
  end

  @impl true
  def handle_params(params, _uri, socket) do
    destination =
      ScopedPath.return_destination(
        socket.assigns.admin_mount_path,
        Map.get(params, "return_to"),
        socket.assigns.current_owner_scope,
        nil,
        "/coupons"
      )

    {:noreply,
     socket
     |> assign(:return_path, destination.path)
     |> assign(:return_label, destination.label)}
  end

  @impl true
  def handle_event("retry_read", _params, socket) do
    case read_coupon(socket.assigns.coupon_id) do
      {:ok, coupon, codes} ->
        {:noreply,
         socket
         |> assign(:coupon, coupon)
         |> assign(:promotion_codes, codes)
         |> assign(:read_unavailable?, false)}

      :unavailable ->
        {:noreply, assign(socket, :read_unavailable?, true)}

      nil ->
        {:noreply,
         socket
         |> put_flash(:error, AccrueAdmin.Copy.coupon_not_found())
         |> redirect(
           to: admin_path(%{"mount_path" => socket.assigns.admin_mount_path}, "/coupons")
         )}
    end
  end

  @impl true
  def render(assigns) do
    assigns =
      assigns
      |> Map.put_new(:storybook_static_sample?, false)
      |> assign(
        :coupon_identifier,
        coupon_identifier(assigns.coupon, assigns.coupon_missing_fields)
      )
      |> assign(:coupon_status, coupon_status(assigns.coupon, assigns.coupon_missing_fields))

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
      <section class="ax-page ax-commercial-detail-page">
        <div :if={@read_unavailable?} class="ax-card ax-data-table-unavailable" data-role="coupon-unavailable" role="alert">
          <p class="ax-heading">Coupon record unavailable</p>
          <p class="ax-body">This coupon and its related codes could not be loaded. Their details are unknown until the read succeeds.</p>
          <button :if={!@storybook_static_sample?} type="button" phx-click="retry_read" class="ax-button ax-button-secondary" data-role="retry-coupon-read">Retry</button>
        </div>
        <Detail.record_navigation
          :if={@coupon}
          list_label={AccrueAdmin.Copy.coupon_breadcrumb_coupons()}
          list_path={ScopedPath.build(@admin_mount_path, "/coupons", @current_owner_scope)}
          title={coupon_label(@coupon, @coupon_missing_fields)}
          return_path={@return_path}
          return_label={@return_label}
        />

        <Detail.summary_card
          :if={@coupon}
          title={coupon_label(@coupon, @coupon_missing_fields)}
          class="ax-commercial-summary"
        >
          <:status>
            <span data-coupon-status>
              <span class="ax-visually-hidden">Status </span>
              <StatusBadge.status_badge :if={@coupon_status == :invalid} status={:warning} label={AccrueAdmin.Copy.coupon_status_invalid()} />
              <span :if={@coupon_status != :invalid} class="ax-body-sm ax-muted"><%= coupon_status_label(@coupon_status) %></span>
            </span>
          </:status>
          <:facts>
            <div class="ax-summary-fact ax-commercial-record-id">
              <span><%= @coupon_identifier.label %></span>
              <IdBadge.id_badge
                id={"coupon-identifier-#{@coupon.id}"}
                id_value={@coupon_identifier.value}
                label={@coupon_identifier.copy_label}
                variant="plain"
              />
            </div>
            <div class="ax-coupon-offer">
              <p class="ax-coupon-discount">
                <strong class="ax-coupon-amount"><%= AccrueAdmin.Copy.Coupon.discount_summary(@coupon, @coupon_missing_fields) %></strong>
                <span><%= AccrueAdmin.Copy.Coupon.duration_summary(@coupon) %></span>
              </p>
              <ul class="ax-coupon-offer-meta" role="list">
                <li><%= redeem_by_summary(@coupon, @coupon_missing_fields) %></li>
                <li><%= redemptions_summary(@coupon, @coupon_missing_fields) %></li>
              </ul>
            </div>
          </:facts>
        </Detail.summary_card>

        <section
          :if={@coupon}
          class="ax-detail-section ax-coupon-codes"
          data-ax-drill-section="promotion-codes"
          aria-labelledby={"coupon-promotion-codes-#{@coupon.id}"}
        >
          <header class="ax-coupon-codes-heading">
            <h2 id={"coupon-promotion-codes-#{@coupon.id}"} class="ax-detail-section-title"><%= AccrueAdmin.Copy.coupon_detail_section_codes_heading() %></h2>
            <p :if={@promotion_codes != []} class="ax-body-sm ax-muted">
              <%= AccrueAdmin.Copy.coupon_detail_promotion_codes_description() %>
            </p>
          </header>

          <ul :if={@promotion_codes != []} class="ax-coupon-code-list" role="list">
            <li :for={promotion_code <- @promotion_codes} class="ax-list-row ax-coupon-code-row">
              <div>
                <a
                  href={
                    ScopedPath.build(
                      @admin_mount_path,
                      "/promotion-codes/#{promotion_code.id}",
                      @current_owner_scope,
                      %{"return_to" => ScopedPath.build(@admin_mount_path, "/promotion-codes", @current_owner_scope, %{"coupon_id" => @coupon.id})}
                    )
                  }
                  class={["ax-link", present_text?(promotion_code.code) && "ax-coupon-code-link"]}
                >
                  <%= promotion_code_label(promotion_code) %>
                </a>
                <span :if={promotion_code_identifier(promotion_code)} class="ax-list-row-identifier">
                  <%= promotion_code_identifier(promotion_code) %>
                </span>
              </div>
              <div class="ax-coupon-code-meta ax-body-sm ax-muted">
                <span><%= promotion_code_status(promotion_code, @coupon_status) %></span>
                <span><%= redemption_count_label(promotion_code.times_redeemed) %></span>
              </div>
            </li>
          </ul>

          <p :if={@promotion_codes == []} class="ax-body-sm ax-muted">
            <%= AccrueAdmin.Copy.coupon_detail_promotion_codes_empty() %>
          </p>
        </section>

        <p :if={@coupon && coupon_events_available?(@current_owner_scope)} class="ax-body-sm">
          <a class="ax-link" data-ax-related-resources href={coupon_events_path(@coupon, @admin_mount_path, @current_owner_scope)}>View coupon events</a>
        </p>
      </section>
    </AppShell.app_shell>
    """
  end

  defp read_coupon(coupon_id) do
    try do
      if Application.get_env(:accrue_admin, :env) == :test and
           Application.get_env(:accrue_admin, :phase238_read_failure_fixture) == :coupon_detail do
        raise DBConnection.ConnectionError, message: "fixture database unavailable"
      end

      case Ecto.UUID.cast(coupon_id) do
        :error ->
          nil

        {:ok, id} ->
          case Repo.get(Coupon, id) do
            nil -> nil
            coupon -> {:ok, coupon, promotion_codes(coupon.id)}
          end
      end
    rescue
      _error in DBConnection.ConnectionError -> :unavailable
    end
  end

  defp assign_shell(socket, admin) do
    socket
    |> assign(:page_title, AccrueAdmin.Copy.coupon_page_title_show())
    |> assign(:brand, admin["brand"] || default_brand())
    |> assign(:theme, admin["theme"] || "system")
    |> assign(:csp_nonce, admin["csp_nonce"])
    |> assign(:brand_css_path, admin["brand_css_path"])
    |> assign(:assets_css_path, admin["assets_css_path"])
    |> assign(:assets_js_path, admin["assets_js_path"])
    |> assign(:admin_mount_path, admin["mount_path"] || "/billing")
    |> assign(:current_path, admin_path(admin, "/coupons"))
  end

  defp promotion_codes(coupon_id) do
    PromotionCode
    |> where([promotion_code], promotion_code.coupon_id == ^coupon_id)
    |> order_by([promotion_code], desc: promotion_code.inserted_at, desc: promotion_code.id)
    |> Repo.all()
  end

  defp coupon_label(coupon, missing_fields) do
    if missing_field?(missing_fields, :name) or not present_text?(coupon.name) do
      AccrueAdmin.Copy.coupon_page_title_show()
    else
      coupon.name
    end
  end

  defp coupon_identifier(nil, _missing_fields), do: nil

  defp coupon_identifier(coupon, missing_fields) do
    if not missing_field?(missing_fields, :processor_id) and present_text?(coupon.processor_id) do
      %{label: "ID", value: coupon.processor_id, copy_label: "Copy coupon ID"}
    else
      %{
        label: AccrueAdmin.Copy.Coupon.coupon_local_id_label(),
        value: coupon.id,
        copy_label: "Copy local coupon ID"
      }
    end
  end

  defp coupon_status(nil, _missing_fields), do: :unknown

  defp coupon_status(coupon, missing_fields) do
    cond do
      missing_field?(missing_fields, :valid) -> :unknown
      coupon.valid == true -> :valid
      coupon.valid == false -> :invalid
      true -> :unknown
    end
  end

  defp coupon_status_label(:valid), do: AccrueAdmin.Copy.coupon_status_valid()
  defp coupon_status_label(:unknown), do: AccrueAdmin.Copy.Coupon.coupon_unknown_value()

  defp redeem_by_summary(coupon, missing_fields) do
    cond do
      missing_field?(missing_fields, :redeem_by) ->
        "Redemption deadline not recorded"

      match?(%DateTime{}, coupon.redeem_by) ->
        assigns = %{value: coupon.redeem_by, id: "coupon-redeem-by-#{coupon.id}"}

        ~H"""
        Redeem by <Timestamp.timestamp value={@value} id={@id} />
        """

      true ->
        "No redemption deadline"
    end
  end

  defp redemptions_summary(coupon, missing_fields) do
    count = coupon.times_redeemed

    cond do
      missing_field?(missing_fields, :times_redeemed) ->
        redemption_count_label(nil)

      is_integer(count) and is_integer(coupon.max_redemptions) and
          not missing_field?(missing_fields, :max_redemptions) ->
        "#{count} of #{coupon.max_redemptions} redemptions"

      true ->
        redemption_count_label(count)
    end
  end

  defp promotion_code_label(%{code: code}) when is_binary(code) do
    if present_text?(code),
      do: code,
      else: AccrueAdmin.Copy.PromotionCode.promotion_code_unknown_value()
  end

  defp promotion_code_label(_promotion_code),
    do: AccrueAdmin.Copy.PromotionCode.promotion_code_unknown_value()

  defp promotion_code_identifier(%{code: code} = promotion_code) when is_binary(code) do
    if present_text?(code), do: nil, else: promotion_code_fallback_identifier(promotion_code)
  end

  defp promotion_code_identifier(promotion_code),
    do: promotion_code_fallback_identifier(promotion_code)

  defp promotion_code_fallback_identifier(%{processor_id: processor_id})
       when is_binary(processor_id) and processor_id != "" do
    "#{AccrueAdmin.Copy.Coupon.coupon_processor_id_label()}: #{processor_id}"
  end

  defp promotion_code_fallback_identifier(promotion_code) do
    case Map.get(promotion_code, :id) do
      id when is_binary(id) and id != "" ->
        "#{AccrueAdmin.Copy.Coupon.coupon_promotion_code_local_id_label()}: #{id}"

      _ ->
        nil
    end
  end

  defp missing_field?(missing_fields, field) when is_struct(missing_fields, MapSet),
    do: MapSet.member?(missing_fields, field)

  defp missing_field?(missing_fields, field) when is_list(missing_fields),
    do: field in missing_fields

  defp missing_field?(_missing_fields, _field), do: false

  defp present_text?(value) when is_binary(value), do: String.trim(value) != ""
  defp present_text?(_value), do: false

  defp promotion_code_status(%{active: true}, :invalid),
    do: "Recorded as active"

  defp promotion_code_status(
         %{active: true, expires_at: %DateTime{} = expires_at} = code,
         _coupon_status
       ) do
    assigns = %{
      value: expires_at,
      id: "coupon-promotion-code-expires-#{code.id}",
      prefix: AccrueAdmin.Copy.coupon_promotion_code_status_active_until_prefix()
    }

    ~H"""
    <span><%= @prefix %> <Timestamp.timestamp value={@value} id={@id} /></span>
    """
  end

  defp promotion_code_status(%{active: true}, _coupon_status),
    do: AccrueAdmin.Copy.coupon_promotion_code_status_active()

  defp promotion_code_status(%{active: false}, _coupon_status),
    do: AccrueAdmin.Copy.coupon_promotion_code_status_inactive()

  defp promotion_code_status(_promotion_code, _coupon_status),
    do: AccrueAdmin.Copy.Coupon.coupon_unknown_value()

  defp redemption_count_label(1), do: "1 redemption"

  defp redemption_count_label(used) when is_integer(used),
    do: "#{used} redemptions"

  defp redemption_count_label(_count),
    do: AccrueAdmin.Copy.Coupon.coupon_redemptions_unknown()

  defp coupon_events_available?(%AccrueAdmin.OwnerScope{mode: :organization}), do: false
  defp coupon_events_available?(_scope), do: true

  defp coupon_events_path(coupon, mount_path, scope) do
    ScopedPath.build(mount_path, "/events", scope, %{
      "subject_type" => "Coupon",
      "subject_id" => coupon.id
    })
  end

  defp admin_path(admin, suffix), do: (admin["mount_path"] || "/billing") <> suffix

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end
end
