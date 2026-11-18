defmodule AccrueAdmin.Live.PromotionCodeLive do
  @moduledoc false

  use Phoenix.LiveView

  alias Accrue.Billing.PromotionCode
  alias Accrue.Repo

  alias AccrueAdmin.Components.{
    AppShell,
    Breadcrumbs,
    Detail,
    JsonViewer,
    RelatedResources,
    Timeline,
    Timestamp
  }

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
         |> assign(:related_items, [])
         |> assign(:activity_loaded?, false)
         |> assign(:raw_json_loaded?, false)
         |> assign(:read_unavailable?, true)}

      nil ->
        {:ok,
         socket
         |> put_flash(:error, AccrueAdmin.Copy.promotion_code_not_found())
         |> redirect(to: admin_path(admin, "/promotion-codes"))}

      {:ok, promotion_code} ->
        mount_path = admin["mount_path"] || "/billing"
        scope = socket.assigns.current_owner_scope

        {:ok,
         socket
         |> assign_shell(admin)
         |> assign(:promotion_code_id, promotion_code_id)
         |> assign(:promotion_code, promotion_code)
         |> assign(:missing_fields, MapSet.new())
         |> assign(:related_items, related_items(promotion_code, mount_path, scope, MapSet.new()))
         |> assign(:activity_loaded?, false)
         |> assign(:raw_json_loaded?, false)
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

  def handle_event("retry_read", _params, socket) do
    case read_promotion_code(socket.assigns.promotion_code_id) do
      {:ok, promotion_code} ->
        {:noreply,
         socket
         |> assign(:promotion_code, promotion_code)
         |> assign(:missing_fields, MapSet.new())
         |> assign(
           :related_items,
           related_items(
             promotion_code,
             socket.assigns.admin_mount_path,
             socket.assigns.current_owner_scope,
             MapSet.new()
           )
         )
         |> assign(:read_unavailable?, false)}

      :unavailable ->
        {:noreply, assign(socket, :read_unavailable?, true)}

      nil ->
        {:noreply,
         socket
         |> put_flash(:error, AccrueAdmin.Copy.promotion_code_not_found())
         |> redirect(
           to: admin_path(%{"mount_path" => socket.assigns.admin_mount_path}, "/promotion-codes")
         )}
    end
  end

  @impl true
  def handle_event("load_activity", _params, socket) do
    {:noreply, assign(socket, :activity_loaded?, true)}
  end

  def handle_event("load_raw_json", _params, socket) do
    {:noreply, assign(socket, :raw_json_loaded?, true)}
  end

  @impl true
  def render(assigns) do
    assigns = assign_new(assigns, :missing_fields, fn -> MapSet.new() end)

    assigns =
      assign(
        assigns,
        :confirmed_coupon,
        matching_coupon(assigns[:promotion_code], assigns[:missing_fields])
      )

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
        <div :if={@read_unavailable?} class="ax-card ax-data-table-unavailable" data-role="promotion-code-unavailable" role="alert">
          <p class="ax-heading">Promotion code record unavailable</p>
          <p class="ax-body">This promotion code and its parent coupon could not be loaded. Their details are unknown until the read succeeds.</p>
          <button type="button" phx-click="retry_read" class="ax-button ax-button-secondary" data-role="retry-promotion-code-read">Retry</button>
        </div>
        <Breadcrumbs.breadcrumbs
          group="Catalog"
          :if={@promotion_code}
          items={[
            %{
              label: AccrueAdmin.Copy.promotion_codes_breadcrumb_index(),
              href:
                ScopedPath.build(
                  @admin_mount_path,
                  "/promotion-codes",
                  @current_owner_scope
                )
            },
            %{label: promotion_code_title(@promotion_code)}
          ]}
        />
        <p :if={@promotion_code} class="ax-body"><a class="ax-link" href={@return_path}><%= @return_label %></a></p>

        <Detail.summary_card
          :if={@promotion_code}
          eyebrow={AccrueAdmin.Copy.promotion_code_detail_eyebrow()}
          title={promotion_code_title(@promotion_code)}
        >
          <:facts>
            <span><%= status_summary(@promotion_code, :header, @missing_fields) %></span>
            <span><%= AccrueAdmin.Copy.promotion_code_kpi_label_redemptions() %>: <%= redemption_summary(@promotion_code, @missing_fields) %></span>
          </:facts>
        </Detail.summary_card>

        <Detail.summary_list :if={@promotion_code} rows={summary_rows(@promotion_code, @missing_fields)} />

        <section :if={@promotion_code} class="ax-stack-xl" aria-label="Promotion code details">
          <details class="ax-detail-section" data-ax-drill-section="parent-coupon" open>
            <summary class="ax-detail-section-head">
              <span class="ax-detail-section-title"><%= AccrueAdmin.Copy.promotion_code_section_navigate_heading() %></span>
            </summary>

            <Detail.detail_field_list fields={parent_coupon_fields(@promotion_code, @missing_fields)} />

            <p :if={@confirmed_coupon} class="ax-body">
              <a
                href={ScopedPath.build(@admin_mount_path, "/coupons/#{@confirmed_coupon.id}", @current_owner_scope)}
                class="ax-link"
              >
                <%= @confirmed_coupon.name || @confirmed_coupon.processor_id || @confirmed_coupon.id %>
              </a>
            </p>

            <p :if={!@confirmed_coupon} class="ax-body">
              <%= parent_coupon_body(@promotion_code, @missing_fields) %>
            </p>
          </details>

          <details class="ax-detail-section" data-ax-drill-section="redemption-boundaries">
            <summary class="ax-detail-section-head">
              <span class="ax-detail-section-title"><%= AccrueAdmin.Copy.promotion_code_redemption_boundaries_heading() %></span>
            </summary>
            <Detail.detail_field_list fields={redemption_boundary_fields(@promotion_code, @missing_fields)} />
          </details>
        </section>

        <div :if={@promotion_code} data-ax-related-resources>
          <RelatedResources.related_resources items={@related_items} />
        </div>

        <details :if={@promotion_code} class="ax-detail-section" data-ax-lazy-activity phx-click="load_activity">
          <summary class="ax-detail-section-head">
            <span class="ax-detail-section-title"><%= AccrueAdmin.Copy.promotion_code_lazy_activity_heading() %></span>
          </summary>
          <%= if @activity_loaded? do %>
            <Timeline.timeline
              label={AccrueAdmin.Copy.promotion_code_lazy_activity_label()}
              empty_label={AccrueAdmin.Copy.promotion_code_lazy_activity_empty_label()}
              items={activity_items(@promotion_code)}
            />
            <p :if={activity_items(@promotion_code) == []} class="ax-body">
              <%= promotion_code_activity_empty_body() %>
            </p>
          <% else %>
            <p class="ax-body"><%= AccrueAdmin.Copy.promotion_code_lazy_activity_prompt() %></p>
          <% end %>
        </details>

        <details :if={@promotion_code} class="ax-detail-section" data-ax-lazy-json phx-click="load_raw_json">
          <summary class="ax-detail-section-head">
            <span class="ax-detail-section-title"><%= AccrueAdmin.Copy.promotion_code_lazy_raw_data_heading() %></span>
          </summary>
          <%= if @raw_json_loaded? do %>
            <JsonViewer.json_viewer
              id="promotion-code-payload"
              label={AccrueAdmin.Copy.promotion_code_json_payload_label()}
              payload={raw_payload(@promotion_code)}
            />
          <% else %>
            <p class="ax-body"><%= AccrueAdmin.Copy.promotion_code_lazy_raw_data_prompt() %></p>
          <% end %>
        </details>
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
    |> assign(:page_title, AccrueAdmin.Copy.promotion_code_page_title_show())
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

  defp summary_rows(promotion_code, missing_fields) do
    code_fields =
      if recorded_code?(promotion_code) do
        []
      else
        [promotion_code_identifier_field(promotion_code)]
      end

    [
      %{label: "Active state", value: status_summary(promotion_code, :summary, missing_fields)},
      %{label: "Code", value: promotion_code_code_value(promotion_code)}
    ] ++
      code_fields ++
      [
        %{label: "Parent coupon", value: coupon_label(promotion_code, missing_fields)},
        %{label: "Expiry", value: expires_summary(promotion_code, :summary, missing_fields)},
        %{
          label: "Redemption count",
          value: redemption_count_summary(promotion_code, missing_fields)
        },
        %{
          label: "Redemption limit",
          value: max_redemptions_summary(promotion_code, missing_fields)
        },
        %{
          label: "Customer restriction",
          value: customer_restriction_summary(promotion_code, missing_fields)
        }
      ]
  end

  defp parent_coupon_fields(promotion_code, missing_fields) do
    [
      %{label: "Coupon", value: coupon_label(promotion_code, missing_fields)},
      %{
        label: "Coupon ID",
        value: coupon_identity_summary(promotion_code, missing_fields)
      }
    ]
  end

  defp promotion_code_coupon_empty_body do
    [
      AccrueAdmin.Copy.resource_state_copy(:coupons, :first_run_empty).body,
      AccrueAdmin.Copy.promotion_code_detail_no_coupon_projection()
    ]
    |> Enum.join(" ")
  end

  defp parent_coupon_body(promotion_code, missing_fields) do
    cond do
      missing_field?(missing_fields, :coupon_id) ->
        "Parent coupon not recorded. Its identity and details remain unknown until the relationship is recorded."

      is_nil(promotion_code.coupon_id) and is_nil(promotion_code.coupon) ->
        promotion_code_coupon_empty_body()

      not is_nil(promotion_code.coupon) ->
        "Parent coupon could not be verified because the loaded record does not match this relationship."

      is_binary(promotion_code.coupon_id) ->
        "#{AccrueAdmin.Copy.PromotionCode.promotion_code_coupon_unavailable(promotion_code.coupon_id)}. Parent details remain unknown until the matching coupon is available."

      true ->
        "Parent coupon could not be verified. Its identity and details remain unknown."
    end
  end

  defp promotion_code_activity_empty_body do
    [
      AccrueAdmin.Copy.resource_state_copy(:promotion_codes, :queue_empty).body,
      AccrueAdmin.Copy.promotion_code_lazy_activity_empty_body()
    ]
    |> Enum.join(" ")
  end

  defp redemption_boundary_fields(promotion_code, missing_fields) do
    [
      %{label: "Active state", value: status_summary(promotion_code, :boundary, missing_fields)},
      %{label: "Expiry", value: expires_summary(promotion_code, :boundary, missing_fields)},
      %{
        label: "Redemption count",
        value: redemption_count_summary(promotion_code, missing_fields)
      },
      %{label: "Redemption limit", value: max_redemptions_summary(promotion_code, missing_fields)}
    ]
  end

  defp activity_items(_promotion_code), do: []

  defp raw_payload(promotion_code) do
    %{
      "metadata" => promotion_code.metadata || %{},
      "data" => promotion_code.data || %{},
      "processor_id" => promotion_code.processor_id,
      "coupon_id" => promotion_code.coupon_id,
      "last_stripe_event_id" => promotion_code.last_stripe_event_id
    }
  end

  defp promotion_code_title(promotion_code) do
    if recorded_code?(promotion_code), do: promotion_code.code, else: "Promotion code"
  end

  defp recorded_code?(%{code: code}), do: is_binary(code) and code != ""

  defp promotion_code_code_value(promotion_code) do
    if recorded_code?(promotion_code),
      do: promotion_code.code,
      else: AccrueAdmin.Copy.PromotionCode.promotion_code_unknown_value()
  end

  defp promotion_code_identifier_field(%{processor_id: processor_id})
       when is_binary(processor_id) and processor_id != "" do
    %{label: "Processor code ID", value: processor_id}
  end

  defp promotion_code_identifier_field(promotion_code),
    do: %{label: "Local promotion code ID", value: promotion_code.id}

  defp coupon_label(promotion_code, missing_fields) do
    cond do
      missing_field?(missing_fields, :coupon_id) ->
        "Parent coupon not recorded"

      is_nil(promotion_code.coupon_id) and is_nil(promotion_code.coupon) ->
        AccrueAdmin.Copy.promotion_codes_coupon_none_label()

      coupon = matching_coupon(promotion_code, missing_fields) ->
        coupon_display_label(coupon)

      not is_nil(promotion_code.coupon) ->
        "Parent coupon could not be verified"

      is_binary(promotion_code.coupon_id) ->
        AccrueAdmin.Copy.PromotionCode.promotion_code_coupon_unavailable(promotion_code.coupon_id)

      true ->
        "Parent coupon could not be verified"
    end
  end

  defp coupon_identity_summary(promotion_code, missing_fields) do
    cond do
      missing_field?(missing_fields, :coupon_id) ->
        AccrueAdmin.Copy.PromotionCode.promotion_code_unknown_value()

      is_nil(promotion_code.coupon_id) and is_nil(promotion_code.coupon) ->
        AccrueAdmin.Copy.promotion_codes_coupon_none_label()

      coupon = matching_coupon(promotion_code, missing_fields) ->
        coupon.id

      not is_nil(promotion_code.coupon) ->
        "Parent coupon could not be verified"

      is_binary(promotion_code.coupon_id) ->
        AccrueAdmin.Copy.PromotionCode.promotion_code_coupon_unavailable(promotion_code.coupon_id)

      true ->
        "Parent coupon could not be verified"
    end
  end

  defp coupon_display_label(%{name: name}) when is_binary(name) and name != "", do: name
  defp coupon_display_label(%{processor_id: id}) when is_binary(id) and id != "", do: id
  defp coupon_display_label(%{id: id}), do: id

  defp status_summary(promotion_code, surface, missing_fields) do
    cond do
      missing_field?(missing_fields, :active) ->
        AccrueAdmin.Copy.PromotionCode.promotion_code_status_unknown()

      promotion_code.active == true and match?(%DateTime{}, promotion_code.expires_at) and
          not missing_field?(missing_fields, :expires_at) ->
        assigns = %{
          value: promotion_code.expires_at,
          id: "promotion-code-status-expires-#{surface}-#{promotion_code.id}",
          prefix: AccrueAdmin.Copy.promotion_codes_status_active_expires_separator()
        }

        ~H"""
        <span><%= @prefix %> <Timestamp.timestamp value={@value} id={@id} /></span>
        """

      promotion_code.active == true ->
        AccrueAdmin.Copy.promotion_codes_status_active()

      promotion_code.active == false ->
        AccrueAdmin.Copy.promotion_codes_status_inactive()

      true ->
        AccrueAdmin.Copy.PromotionCode.promotion_code_status_unknown()
    end
  end

  defp redemption_summary(promotion_code, missing_fields) do
    cond do
      missing_field?(missing_fields, :times_redeemed) or
          not is_integer(promotion_code.times_redeemed) ->
        AccrueAdmin.Copy.PromotionCode.promotion_code_redemptions_unknown()

      is_integer(promotion_code.max_redemptions) and
          not missing_field?(missing_fields, :max_redemptions) ->
        "#{promotion_code.times_redeemed} of #{promotion_code.max_redemptions}"

      true ->
        Integer.to_string(promotion_code.times_redeemed)
    end
  end

  defp max_redemptions_summary(promotion_code, missing_fields) do
    cond do
      missing_field?(missing_fields, :max_redemptions) ->
        AccrueAdmin.Copy.PromotionCode.promotion_code_unknown_value()

      is_nil(promotion_code.max_redemptions) ->
        AccrueAdmin.Copy.promotion_code_kpi_meta_unlimited_cap()

      true ->
        "#{promotion_code.max_redemptions} max"
    end
  end

  defp redemption_count_summary(promotion_code, missing_fields) do
    if missing_field?(missing_fields, :times_redeemed) or
         not is_integer(promotion_code.times_redeemed),
       do: AccrueAdmin.Copy.PromotionCode.promotion_code_redemptions_unknown(),
       else: Integer.to_string(promotion_code.times_redeemed)
  end

  defp expires_summary(promotion_code, surface, missing_fields) do
    cond do
      missing_field?(missing_fields, :expires_at) ->
        AccrueAdmin.Copy.PromotionCode.promotion_code_unknown_value()

      match?(%DateTime{}, promotion_code.expires_at) ->
        timestamp_value(
          promotion_code.expires_at,
          "promotion-code-expiry-#{surface}-#{promotion_code.id}"
        )

      true ->
        AccrueAdmin.Copy.promotion_code_redeem_by_no_expiry()
    end
  end

  defp customer_restriction_summary(promotion_code, missing_fields) do
    if missing_field?(missing_fields, :data) do
      AccrueAdmin.Copy.PromotionCode.promotion_code_customer_restriction_unknown()
    else
      customer_restriction_from_data(promotion_code.data)
    end
  end

  defp customer_restriction_from_data(data) when is_map(data) do
    case Map.get(data, "customer") || Map.get(data, :customer) || Map.get(data, "customer_id") ||
           Map.get(data, :customer_id) do
      customer when is_binary(customer) and customer != "" -> customer
      _customer -> AccrueAdmin.Copy.PromotionCode.promotion_code_customer_restriction_unknown()
    end
  end

  defp customer_restriction_from_data(_data),
    do: AccrueAdmin.Copy.PromotionCode.promotion_code_customer_restriction_unknown()

  defp missing_field?(missing_fields, field), do: MapSet.member?(missing_fields, field)

  defp matching_coupon(promotion_code, missing_fields) do
    if missing_field?(missing_fields, :coupon_id),
      do: nil,
      else: matching_coupon_record(promotion_code)
  end

  defp matching_coupon_record(%{coupon_id: coupon_id, coupon: %{id: coupon_id} = coupon})
       when is_binary(coupon_id),
       do: coupon

  defp matching_coupon_record(_promotion_code), do: nil

  defp timestamp_value(value, id) do
    assigns = %{value: value, id: id}

    ~H"""
    <Timestamp.timestamp value={@value} id={@id} />
    """
  end

  defp related_items(promotion_code, mount_path, scope, missing_fields) do
    coupon_items =
      case matching_coupon(promotion_code, missing_fields) do
        nil ->
          []

        coupon ->
          [
            %{
              icon: :coupons,
              label: "Coupon",
              value: coupon_display_label(coupon),
              href: ScopedPath.build(mount_path, "/coupons/#{coupon.id}", scope)
            }
          ]
      end

    coupon_items ++
      [
        %{
          icon: :events,
          label: "Events",
          href:
            ScopedPath.build(mount_path, "/events", scope, %{
              "subject_type" => "PromotionCode",
              "subject_id" => promotion_code.id
            })
        }
      ]
  end

  defp admin_path(admin, suffix), do: (admin["mount_path"] || "/billing") <> suffix

  defp default_brand do
    %{app_name: "Billing", logo_url: nil, accent_hex: "#5D79F6", accent_contrast_hex: "#FAFBFC"}
  end
end
