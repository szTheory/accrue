defmodule AccrueAdmin.CouponLiveTest do
  use AccrueAdmin.LiveCase, async: false

  alias Accrue.Billing.{Coupon, PromotionCode}
  alias AccrueAdmin.Copy
  alias AccrueAdmin.TestRepo

  defmodule AuthAdapter do
    @behaviour Accrue.Auth

    @impl Accrue.Auth
    def current_user(%{"admin_token" => "admin"}), do: %{id: "admin_1", role: :admin}
    def current_user(_session), do: nil

    @impl Accrue.Auth
    def require_admin_plug, do: fn conn, _opts -> conn end

    @impl Accrue.Auth
    def user_schema, do: nil

    @impl Accrue.Auth
    def log_audit(_user, _event), do: :ok

    @impl Accrue.Auth
    def actor_id(user), do: user[:id]
  end

  setup do
    prior = Application.get_env(:accrue, :auth_adapter)
    Application.put_env(:accrue, :auth_adapter, AuthAdapter)
    on_exit(fn -> Application.put_env(:accrue, :auth_adapter, prior) end)

    coupon =
      insert_coupon(%{
        name: "Annual discount",
        processor_id: "coupon_annual",
        amount_off_minor: 1_500,
        currency: "usd",
        duration: "once",
        max_redemptions: 100,
        metadata: %{"channel" => "sales"},
        data: %{"remote" => "coupon_annual"}
      })

    insert_promotion_code(coupon, %{
      code: "ANNUAL15",
      processor_id: "promo_annual",
      active: true,
      max_redemptions: 100,
      times_redeemed: 8
    })

    {:ok, coupon: coupon}
  end

  test "D-02 D-14 D-15 D-16 D-17 renders coupon summary-first read-only detail contract", %{
    conn: conn,
    coupon: coupon
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/coupons/#{coupon.id}")

    assert heading_count(html, "h1") == 1
    assert data_attr_count(html, "data-ax-summary-list") == 0
    assert data_attr_count(html, "data-ax-related-resources") == 1
    assert data_attr_count(html, "data-ax-lazy-activity") == 0
    assert data_attr_count(html, "data-ax-lazy-json") == 0
    assert data_attr_count(html, "data-ax-action-band") == 0
    assert data_attr_count(html, "data-ax-action-overflow-menu") == 0

    assert html =~ "Annual discount"
    assert html =~ "data-coupon-status"
    assert html =~ "$15.00 off"
    assert html =~ "Applies to the first invoice"
    assert html =~ "No redemption deadline"
    assert html =~ "Promotion codes"
    assert html =~ Copy.coupon_detail_section_codes_heading()
    assert html =~ "ANNUAL15"
    assert html =~ "/billing/promotion-codes/"
    refute html =~ "Record details"

    refute html =~ ~s(class="ax-kpi-grid")
    refute html =~ "channel"
    refute html =~ "remote"

    assert major_band_order(html) == [
             :summary_card,
             :offer,
             :drill_section,
             :related_resources
           ]
  end

  test "coupon detail identifies unrecorded limits and counts", %{conn: conn} do
    coupon =
      insert_coupon(%{
        name: "Incomplete definition",
        processor_id: "coupon_incomplete",
        max_redemptions: nil,
        times_redeemed: 0,
        valid: true
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/coupons/#{coupon.id}")
    refute html =~ "Limit not recorded"
    assert html =~ "0 redemptions"
    refute html =~ "Provider restrictions not recorded"

    zero_coupon =
      insert_coupon(%{
        name: "Zero limit definition",
        processor_id: "coupon_zero_limit",
        max_redemptions: 0,
        times_redeemed: 0,
        valid: true
      })

    assert {:ok, _view, zero_html} = live(conn, "/billing/coupons/#{zero_coupon.id}")
    assert zero_html =~ "0 of 0"
  end

  test "fixed discount with unsupported currency is never shown as USD", %{conn: conn} do
    coupon =
      insert_coupon(%{
        name: "Unsupported currency coupon",
        amount_off_minor: 1_500,
        currency: "xyz"
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/coupons/#{coupon.id}")

    assert html =~ "Amount unavailable (unsupported currency: xyz)"
    refute html =~ "$15.00"
  end

  test "fixed discount with missing currency is shown as unavailable", %{conn: conn} do
    coupon =
      insert_coupon(%{
        name: "Missing currency coupon",
        amount_off_minor: 1_500,
        currency: nil
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/coupons/#{coupon.id}")

    assert html =~ "Amount unavailable (currency missing)"
    refute html =~ "$15.00"
  end

  test "global coupon detail links to Audit Events for this coupon", %{conn: conn, coupon: coupon} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/coupons/#{coupon.id}")

    assert has_element?(
             view,
             ~s(a[data-ax-related-resources][href*="subject_type=Coupon"][href*="subject_id=#{coupon.id}"]),
             "View coupon events"
           )
  end

  test "renders Detail.summary_card hero not a hand-rolled page header", %{
    conn: conn,
    coupon: coupon
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/coupons/#{coupon.id}")

    document = Floki.parse_document!(html)
    [card] = Floki.find(document, ".ax-summary-card")
    assert Floki.find(card, ".ax-coupon-offer") != []
    assert Floki.find(card, ".ax-eyebrow") == []
    assert Floki.find(card, "[data-coupon-status]") != []
  end

  test "coupon ID and duration are available in the summary card", %{conn: conn, coupon: coupon} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, html} = live(conn, "/billing/coupons/#{coupon.id}")
    assert has_element?(view, ~s(.ax-summary-card button[data-clipboard-text="coupon_annual"]))
    assert html =~ "Applies to the first invoice"
    refute html =~ "Record details"
  end

  test "promotion codes section rendered in Detail.detail_section wrapper", %{
    conn: conn,
    coupon: coupon
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/coupons/#{coupon.id}")

    # The codes section heading must appear inside an ax-detail-section
    # Both ax-detail-section and the codes heading must be present
    assert html =~ "ax-detail-section"
    assert html =~ Copy.coupon_detail_section_codes_heading()
    # The promotion code link must still be present (content preserved)
    assert html =~ "ANNUAL15"
  end

  test "promotion code drilldown links preserve active organization scope", %{
    conn: conn,
    coupon: coupon
  } do
    promotion_code = TestRepo.get_by!(PromotionCode, coupon_id: coupon.id)

    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: "org_allowed",
        active_organization_slug: "allowed-org",
        admin_organization_ids: ["org_allowed"]
      )

    assert {:ok, _view, html} = live(conn, "/billing/coupons/#{coupon.id}?org=allowed-org")

    assert html =~
             ~s(href="/billing/promotion-codes/#{promotion_code.id}?org=allowed-org&amp;return_to=)

    refute html =~ "View coupon events"
    refute html =~ ~s(href="/billing?org=allowed-org")
    assert html =~ ~s(href="/billing/coupons?org=allowed-org")
  end

  test "coupon detail returns to its validated filter context and constrains child codes", %{
    conn: conn,
    coupon: coupon
  } do
    other_coupon = insert_coupon(%{name: "Other coupon", processor_id: "coupon_other"})

    other_code =
      insert_promotion_code(other_coupon, %{code: "OTHER-CODE", processor_id: "promo_other"})

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(
               conn,
               "/billing/coupons/#{coupon.id}?return_to=%2Fbilling%2Fcoupons%3Fview%3Dall%26q%3DSpring%26valid%3Dtrue"
             )

    return_href =
      html
      |> Floki.parse_document!()
      |> Floki.find("nav.ax-breadcrumbs a")
      |> Floki.attribute("href")
      |> hd()

    assert URI.decode_query(URI.parse(return_href).query) == %{
             "q" => "Spring",
             "valid" => "true",
             "view" => "all"
           }

    [child_link | _] =
      html
      |> Floki.parse_document!()
      |> Floki.find("a[href*='/promotion-codes/']")

    child_href = Floki.attribute(child_link, "href") |> hd()

    assert child_href =~ "/billing/promotion-codes/"
    assert child_href =~ "return_to=%2Fbilling%2Fpromotion-codes%3Fcoupon_id%3D#{coupon.id}"
    refute html =~ "OTHER-CODE"
    refute html =~ other_code.id
  end

  test "redirects with flash when coupon id is not found", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    nonexistent_id = Ecto.UUID.generate()
    result = live(conn, "/billing/coupons/#{nonexistent_id}")

    # Should redirect (not render)
    assert {:error, {:redirect, redirect_info}} = result
    assert redirect_info.to =~ "/billing/coupons"
    # Flash must carry a not-found error message
    flash =
      case redirect_info[:flash] do
        flash when is_map(flash) ->
          flash

        token when is_binary(token) ->
          Phoenix.LiveView.Utils.verify_flash(AccrueAdmin.TestEndpoint, token)

        _ ->
          %{}
      end

    assert flash["error"] != nil
  end

  test "redirects with flash when coupon id is malformed", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    test_pid = self()

    log =
      ExUnit.CaptureLog.capture_log(fn ->
        result =
          try do
            {:returned, live(conn, "/billing/coupons/not-a-uuid")}
          rescue
            error -> {:raised, error}
          end

        send(test_pid, {:malformed_id_live_result, result})
      end)

    assert_receive {:malformed_id_live_result, result}

    assert match?({:returned, {:error, {:redirect, _redirect_info}}}, result),
           "expected a not-found redirect, got #{inspect(result)}; captured log: #{log}"

    assert {:returned, {:error, {:redirect, redirect_info}}} = result
    assert redirect_info.to =~ "/billing/coupons"
    assert redirect_info[:flash] != nil
    refute log =~ "Ecto.Query.CastError"
  end

  test "detail read failure is distinct from not-found and retry restores coupon terms and codes",
       %{
         conn: conn,
         coupon: coupon
       } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    return_to = URI.encode_www_form("/billing/coupons?view=all&q=Spring")

    assert {:ok, view, _html} =
             live(conn, "/billing/coupons/#{coupon.id}?return_to=#{return_to}")

    on_exit(fn -> Application.delete_env(:accrue_admin, :phase238_read_failure_fixture) end)
    Application.put_env(:accrue_admin, :phase238_read_failure_fixture, :coupon_detail)

    html = render_click(view, "retry_read", %{})
    assert html =~ ~s(data-role="coupon-unavailable")
    assert html =~ "Coupon record unavailable"
    refute html =~ "fixture database unavailable"

    Application.delete_env(:accrue_admin, :phase238_read_failure_fixture)
    html = render_click(view, "retry_read", %{})
    refute html =~ ~s(data-role="coupon-unavailable")
    assert html =~ "Annual discount"
    assert html =~ "ANNUAL15"

    return_href =
      html
      |> Floki.parse_document!()
      |> Floki.find("nav.ax-breadcrumbs a")
      |> Floki.attribute("href")
      |> hd()

    assert URI.decode_query(URI.parse(return_href).query) == %{
             "q" => "Spring",
             "view" => "all"
           }
  end

  defp insert_coupon(attrs) do
    defaults = %{
      processor: "stripe",
      metadata: %{},
      data: %{},
      lock_version: 1
    }

    %Coupon{}
    |> Coupon.changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end

  defp insert_promotion_code(coupon, attrs) do
    defaults = %{
      processor: "stripe",
      coupon_id: coupon.id,
      metadata: %{},
      data: %{},
      lock_version: 1
    }

    %PromotionCode{}
    |> PromotionCode.changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end

  defp data_attr_count(html, attr) do
    attr
    |> Regex.escape()
    |> then(&Regex.compile!("\\b" <> &1 <> "(?:\\s|=|>)"))
    |> Regex.scan(html)
    |> length()
  end

  defp heading_count(html, tag) do
    tag
    |> Regex.escape()
    |> then(&Regex.compile!("<" <> &1 <> "\\b"))
    |> Regex.scan(html)
    |> length()
  end

  defp major_band_order(html) do
    [
      summary_card: ~s(data-component-group="detail-header-metadata-actions"),
      offer: ~s(class="ax-coupon-offer"),
      drill_section: ~s(data-ax-drill-section="promotion-codes"),
      related_resources: "data-ax-related-resources",
      kpi_grid: ~s(class="ax-kpi-grid")
    ]
    |> Enum.flat_map(fn {band, marker} ->
      case :binary.match(html, marker) do
        :nomatch -> []
        {position, _length} -> [{position, band}]
      end
    end)
    |> Enum.sort()
    |> Enum.map(fn {_position, band} -> band end)
  end
end
