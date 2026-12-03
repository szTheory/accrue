defmodule AccrueAdmin.Live.PromotionCodeLive do
  @moduledoc false

  use Phoenix.LiveView

  alias Accrue.Billing.PromotionCode
  alias Accrue.Repo

  alias AccrueAdmin.Components.{AppShell, Detail, IdBadge, StatusBadge, Timestamp}
  alias AccrueAdmin.Copy
  alias AccrueAdmin.Copy.Coupon
  alias AccrueAdmin.ScopedPath

  @impl true
  def mount(%{"id" => promotion_code_id}, session, socket) do
    admin = Map.get(session, "accrue_admin", %{})

    case read_promotion_code(promotion_code_id) do
      :unavailable ->
        {:ok,
         socket
         |> assign_shell(admin)
         |> assign(:promotion_code_id, promotion_code_id)
         |> assign(:promotion_code, nil)
         |> assign(:missing_fields, MapSet.new())
         |> assign(:read_unavailable?, true)}

      nil ->
        {:ok,
         socket
         |> put_flash(:error, Copy.promotion_code_not_found())
         |> redirect(to: admin_path(admin, "/promotion-codes"))}

      {:ok, promotion_code} ->
        {:ok,
         socket
         |> assign_shell(admin)
         |> assign(:promotion_code_id, promotion_code_id)
         |> assign(:promotion_code, promotion_code)
         |> assign(:missing_fields, MapSet.new())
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
        "/promotion-codes"
      )

    {:noreply,
     socket
     |> assign(:return_path, destination.path)
     |> assign(:return_label, destination.label)}
  end

  @impl true
  def handle_event("retry_read", _params, socket) do
    case read_promotion_code(socket.assigns.promotion_code_id) do
      {:ok, promotion_code} ->
        {:noreply,
         socket
         |> assign(:promotion_code, promotion_code)
         |> assign(:missing_fields, MapSet.new())
         |> assign(:read_unavailable?, false)}

      :unavailable ->
        {:noreply, assign(socket, :read_unavailable?, true)}

      nil ->
        {:noreply,
         socket
         |> put_flash(:error, Copy.promotion_code_not_found())
         |> redirect(
           to: admin_path(%{"mount_path" => socket.assigns.admin_mount_path}, "/promotion-codes")
         )}
    end
  end

  @impl true
  def render(assigns) do
    assigns = assign_new(assigns, :missing_fields, fn -> MapSet.new() end)
    code = assigns.promotion_code
    missing_fields = assigns.missing_fields

    assigns =
      if code do
        coupon = matching_coupon(code, missing_fields)
        expired? = expiry_passed?(code, missing_fields)

        assign(assigns,
          confirmed_coupon: coupon,
          status: code_status(code, coupon, missing_fields, expired?),
          expired?: expired?,
          identifier: code_identifier(code),
          customer_restriction: customer_restriction(code, missing_fields)
        )
      else
        assigns
      end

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
        <div :if={@read_unavailable?} class="ax-card ax-data-table-unavailable" data-role="promotion-code-unavailable" role="alert">
          <p class="ax-heading">Promotion code record unavailable</p>
          <p class="ax-body">Try again to load the code and its linked coupon.</p>
          <button type="button" phx-click="retry_read" class="ax-button ax-button-secondary" data-role="retry-promotion-code-read">Retry</button>
        </div>
        <Detail.record_navigation
          :if={@promotion_code}
          list_label={Copy.promotion_codes_breadcrumb_index()}
          list_path={ScopedPath.build(@admin_mount_path, "/promotion-codes", @current_owner_scope)}
          title={promotion_code_title(@promotion_code)}
          return_path={@return_path}
          return_label={@return_label}
        />

        <Detail.summary_card
          :if={@promotion_code}
          title={promotion_code_title(@promotion_code)}
          class="ax-commercial-summary"
        >
          <:status>
            <StatusBadge.status_badge status={elem(@status, 0)} label={elem(@status, 1)} />
          </:status>
          <:facts>
            <div class="ax-summary-fact ax-commercial-record-id">
              <span><%= @identifier.label %></span>
              <IdBadge.id_badge
                id={"promotion-code-identifier-#{@promotion_code.id}"}
                id_value={@identifier.value}
                label={@identifier.copy_label}
                variant="plain"
              />
            </div>
            <p :if={!recorded_code?(@promotion_code)} class="ax-body-sm ax-muted">Code not recorded</p>

            <div class="ax-promotion-code-terms" data-ax-drill-section="redemption-boundaries">
              <ul class="ax-coupon-offer-meta" role="list">
                <li><%= redemption_summary(@promotion_code, @missing_fields) %></li>
                <li><.code_expiry code={@promotion_code} missing_fields={@missing_fields} expired?={@expired?} /></li>
                <li :if={missing_field?(@missing_fields, :max_redemptions)}>Redemption limit not recorded</li>
              </ul>
              <p :if={@customer_restriction} class="ax-body-sm">
                Restricted to customer
                <IdBadge.id_badge
                  id={"promotion-code-restricted-customer-#{@promotion_code.id}"}
                  id_value={@customer_restriction}
                  copy_label="customer ID"
                  label="Copy restricted customer ID"
                  variant="plain"
                />
              </p>
            </div>
          </:facts>
        </Detail.summary_card>

        <section
          :if={@promotion_code}
          class="ax-promotion-code-coupon"
          data-ax-drill-section="parent-coupon"
          aria-labelledby={"promotion-code-coupon-#{@promotion_code.id}"}
        >
          <h2 id={"promotion-code-coupon-#{@promotion_code.id}"} class="ax-detail-section-title">Coupon</h2>
          <%= if @confirmed_coupon do %>
            <p class="ax-coupon-discount">
              <a
                href={ScopedPath.build(@admin_mount_path, "/coupons/#{@confirmed_coupon.id}", @current_owner_scope)}
                class="ax-link"
              >
                <%= coupon_display_label(@confirmed_coupon) %>
              </a>
              <span :if={@confirmed_coupon.valid == false} class="ax-body-sm ax-muted">Invalid coupon</span>
            </p>
            <p class="ax-coupon-discount">
              <strong><%= Coupon.discount_summary(@confirmed_coupon) %></strong>
              <span class="ax-muted"><%= Coupon.duration_summary(@confirmed_coupon) %></span>
            </p>
          <% else %>
            <p class="ax-body-sm ax-muted"><%= coupon_unavailable(@promotion_code, @missing_fields) %></p>
          <% end %>
        </section>
      </section>
    </AppShell.app_shell>
    """
  end

  defp read_promotion_code(promotion_code_id) do
    try do
      if Application.get_env(:accrue_admin, :env) == :test and
           Application.get_env(:accrue_admin, :phase238_read_failure_fixture) ==
             :promotion_code_detail do
        raise DBConnection.ConnectionError, message: "fixture database unavailable"
      end

      case Ecto.UUID.cast(promotion_code_id) do
        :error ->
          nil

        {:ok, id} ->
          case Repo.get(PromotionCode, id) |> maybe_preload_coupon() do
            nil -> nil
            promotion_code -> {:ok, promotion_code}
          end
      end
    rescue
      _error in DBConnection.ConnectionError -> :unavailable
    end
  end

  defp assign_shell(socket, admin) do
    socket
    |> assign(:page_title, Copy.promotion_code_page_title_show())
    |> assign(:brand, admin["brand"] || default_brand())
    |> assign(:theme, admin["theme"] || "system")
    |> assign(:csp_nonce, admin["csp_nonce"])
    |> assign(:brand_css_path, admin["brand_css_path"])
    |> assign(:assets_css_path, admin["assets_css_path"])
    |> assign(:assets_js_path, admin["assets_js_path"])
    |> assign(:admin_mount_path, admin["mount_path"] || "/billing")
    |> assign(:current_path, admin_path(admin, "/promotion-codes"))
  end

  defp maybe_preload_coupon(nil), do: nil
  defp maybe_preload_coupon(promotion_code), do: Repo.preload(promotion_code, :coupon)

  defp promotion_code_title(code) do
    if recorded_code?(code), do: code.code, else: "Promotion code"
  end

  defp recorded_code?(%{code: code}), do: is_binary(code) and code != ""

  defp code_identifier(%{processor_id: id}) when is_binary(id) and id != "",
    do: %{label: "ID", value: id, copy_label: "Copy promotion code ID"}

  defp code_identifier(code),
    do: %{label: "Local ID", value: code.id, copy_label: "Copy local promotion code ID"}

  defp code_status(code, coupon, missing_fields, expired?) do
    cond do
      missing_field?(missing_fields, :active) ->
        {:neutral, Copy.PromotionCode.promotion_code_status_unknown()}

      code.active == true and
          (expired? or redemption_limit_reached?(code, missing_fields) or
             match?(%{valid: false}, coupon)) ->
        {:neutral, "Recorded as active"}

      code.active == true ->
        {:active, Copy.promotion_codes_status_active()}

      code.active == false ->
        {:warning, Copy.promotion_codes_status_inactive()}

      true ->
        {:neutral, Copy.PromotionCode.promotion_code_status_unknown()}
    end
  end

  defp redemption_limit_reached?(code, missing_fields) do
    is_integer(code.max_redemptions) and is_integer(code.times_redeemed) and
      not missing_field?(missing_fields, :max_redemptions) and
      not missing_field?(missing_fields, :times_redeemed) and
      code.times_redeemed >= code.max_redemptions
  end

  defp expiry_passed?(%{expires_at: %DateTime{} = expires_at}, missing_fields) do
    not missing_field?(missing_fields, :expires_at) and
      DateTime.compare(expires_at, DateTime.utc_now()) == :lt
  end

  defp expiry_passed?(_code, _missing_fields), do: false

  defp redemption_summary(code, missing_fields) do
    cond do
      missing_field?(missing_fields, :times_redeemed) or not is_integer(code.times_redeemed) ->
        Copy.PromotionCode.promotion_code_redemptions_unknown()

      is_integer(code.max_redemptions) and not missing_field?(missing_fields, :max_redemptions) ->
        "#{code.times_redeemed} of #{code.max_redemptions} redemptions"

      code.times_redeemed == 1 ->
        "1 redemption"

      true ->
        "#{code.times_redeemed} redemptions"
    end
  end

  defp code_expiry(assigns) do
    ~H"""
    <%= cond do %>
      <% missing_field?(@missing_fields, :expires_at) -> %>
        Expiry not recorded
      <% match?(%DateTime{}, @code.expires_at) -> %>
        <%= if @expired?, do: "Expired", else: "Expires" %>
        <Timestamp.timestamp value={@code.expires_at} id={"promotion-code-expiry-#{@code.id}"} />
      <% true -> %>
        <%= Copy.promotion_code_redeem_by_no_expiry() %>
    <% end %>
    """
  end

  defp customer_restriction(code, missing_fields) do
    if is_map(code.data) and not missing_field?(missing_fields, :data) do
      Enum.find_value(["customer", :customer, "customer_id", :customer_id], fn key ->
        case Map.get(code.data, key) do
          id when is_binary(id) and id != "" -> id
          _value -> nil
        end
      end)
    end
  end

  defp coupon_unavailable(code, missing_fields) do
    cond do
      missing_field?(missing_fields, :coupon_id) ->
        "Coupon link not recorded"

      is_nil(code.coupon_id) and is_nil(code.coupon) ->
        Copy.promotion_codes_coupon_none_label()

      is_nil(code.coupon) and is_binary(code.coupon_id) ->
        Copy.PromotionCode.promotion_code_coupon_unavailable(code.coupon_id)

      true ->
        "Linked coupon could not be verified"
    end
  end

  defp coupon_display_label(%{name: name}) when is_binary(name) and name != "", do: name
  defp coupon_display_label(%{processor_id: id}) when is_binary(id) and id != "", do: id
  defp coupon_display_label(%{id: id}), do: id

  defp missing_field?(missing_fields, field), do: MapSet.member?(missing_fields, field)

  defp matching_coupon(code, missing_fields) do
    if not missing_field?(missing_fields, :coupon_id) do
      case code do
        %{coupon_id: id, coupon: %{id: id} = coupon} when is_binary(id) -> coupon
        _code -> nil
      end
    end
  end

  defp admin_path(admin, suffix), do: (admin["mount_path"] || "/billing") <> suffix

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end
end
