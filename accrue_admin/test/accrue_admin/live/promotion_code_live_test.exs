defmodule AccrueAdmin.PromotionCodeLiveTest do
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
        name: "Referral coupon",
        processor_id: "coupon_referral"
      })

    promotion_code =
      insert_promotion_code(coupon, %{
        code: "REFER15",
        processor_id: "promo_referral",
        active: true,
        metadata: %{"campaign" => "referrals"},
        data: %{"processor" => "stripe"}
      })

    {:ok, promotion_code: promotion_code}
  end

  test "shows code identity, status and terms ahead of a single linked coupon", %{
    conn: conn,
    promotion_code: promotion_code
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, html} = live(conn, "/billing/promotion-codes/#{promotion_code.id}")

    assert has_element?(view, ".ax-summary-card h1", "REFER15")
    assert has_element?(view, ".ax-summary-card .ax-status-badge", "Active")

    assert has_element?(
             view,
             ".ax-summary-card [aria-label='Copy promotion code ID']",
             "promo_referral"
           )

    assert has_element?(view, ".ax-summary-card li", "0 redemptions")
    assert has_element?(view, ".ax-summary-card li", "No expiry")
    assert parent_coupon_heading(html) == "Coupon"

    document = Floki.parse_document!(html)
    assert [link] = Floki.find(document, "a[href='/billing/coupons/#{promotion_code.coupon_id}']")
    assert String.trim(Floki.text(link)) == "Referral coupon"

    assert Floki.find(
             document,
             "[data-ax-summary-list], [data-ax-related-resources], [data-ax-lazy-activity], [data-ax-lazy-json]"
           ) == []

    refute html =~ "campaign"
    refute html =~ "Customer restriction not recorded"
  end

  test "shows a recorded redemption cap, including zero", %{conn: conn} do
    code =
      insert_promotion_code(nil, %{
        code: "INCOMPLETE",
        processor_id: "promo_incomplete",
        active: true,
        max_redemptions: nil,
        times_redeemed: 0
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, _view, html} = live(conn, "/billing/promotion-codes/#{code.id}")
    refute html =~ "Redemption limit not recorded"
    assert html =~ "0 redemptions"

    zero_code =
      insert_promotion_code(nil, %{
        code: "ZERO-LIMIT",
        processor_id: "promo_zero_limit",
        active: true,
        max_redemptions: 0,
        times_redeemed: 0
      })

    assert {:ok, _view, zero_html} = live(conn, "/billing/promotion-codes/#{zero_code.id}")
    assert zero_html =~ "Recorded as active"
    assert zero_html =~ "0 of 0 redemptions"
  end

  test "shows a recorded customer restriction without exposing raw provider data", %{conn: conn} do
    code =
      insert_promotion_code(nil, %{
        code: "CLINIC25",
        processor_id: "promo_clinic",
        data: %{"customer" => "cus_clinic", "other" => "internal-value"}
      })

    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, html} = live(conn, "/billing/promotion-codes/#{code.id}")

    assert has_element?(view, ".ax-summary-card p", "Restricted to customer")

    assert has_element?(
             view,
             ".ax-summary-card .ax-id-badge-plain[data-clipboard-text='cus_clinic']",
             "cus_clinic"
           )

    refute html =~ "internal-value"
  end

  test "promotion code detail returns to its validated context and never substitutes another parent",
       %{
         conn: conn,
         promotion_code: promotion_code
       } do
    other_coupon = insert_coupon(%{name: "Unrelated coupon", processor_id: "coupon_unrelated"})
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} =
             live(
               conn,
               "/billing/promotion-codes/#{promotion_code.id}?return_to=%2Fbilling%2Fpromotion-codes%3Fview%3Dall%26q%3DREFER%26active%3Dtrue%26coupon_id%3D#{promotion_code.coupon_id}"
             )

    return_href =
      html
      |> Floki.parse_document!()
      |> Floki.find("nav.ax-breadcrumbs a")
      |> Floki.attribute("href")
      |> hd()

    assert URI.decode_query(URI.parse(return_href).query) == %{
             "view" => "all",
             "q" => "REFER",
             "active" => "true",
             "coupon_id" => promotion_code.coupon_id
           }

    assert html =~ "/billing/coupons/#{promotion_code.coupon_id}"
    refute html =~ "/billing/coupons/#{other_coupon.id}"
  end

  test "an unlinked promotion code has no parent coupon link", %{conn: conn} do
    code = insert_promotion_code(nil, %{code: "ORPHAN", processor_id: "promo_orphan"})
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing/promotion-codes/#{code.id}")
    assert parent_coupon_heading(html) == "Coupon"
    assert html =~ Copy.promotion_codes_coupon_none_label()
    refute html =~ ~s(href="/billing/coupons/)
    refute html =~ "Navigate back to the discount definition"
  end

  test "breadcrumbs preserve active organization scope", %{
    conn: conn,
    promotion_code: promotion_code
  } do
    conn =
      Phoenix.ConnTest.init_test_session(conn,
        admin_token: "admin",
        active_organization_id: "org_allowed",
        active_organization_slug: "allowed-org",
        admin_organization_ids: ["org_allowed"]
      )

    assert {:ok, _view, html} =
             live(conn, "/billing/promotion-codes/#{promotion_code.id}?org=allowed-org")

    refute html =~ ~s(href="/billing?org=allowed-org")
    assert html =~ ~s(href="/billing/promotion-codes?org=allowed-org")
  end

  test "redirects with flash when promotion_code id is not found", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    nonexistent_id = Ecto.UUID.generate()
    result = live(conn, "/billing/promotion-codes/#{nonexistent_id}")

    # Should redirect (not render)
    assert {:error, {:redirect, redirect_info}} = result
    assert redirect_info.to =~ "/billing/promotion-codes"
    # Flash must carry a not-found error message — may be a decoded map or a signed token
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

  test "redirects with flash when promotion_code id is malformed", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    test_pid = self()

    log =
      ExUnit.CaptureLog.capture_log(fn ->
        result =
          try do
            {:returned, live(conn, "/billing/promotion-codes/not-a-uuid")}
          rescue
            error -> {:raised, error}
          end

        send(test_pid, {:malformed_id_live_result, result})
      end)

    assert_receive {:malformed_id_live_result, result}

    assert match?({:returned, {:error, {:redirect, _redirect_info}}}, result),
           "expected a not-found redirect, got #{inspect(result)}; captured log: #{log}"

    assert {:returned, {:error, {:redirect, redirect_info}}} = result
    assert redirect_info.to =~ "/billing/promotion-codes"
    assert redirect_info[:flash] != nil
    refute log =~ "Ecto.Query.CastError"
  end

  test "detail read failure is distinct from not-found and retry restores code restrictions", %{
    conn: conn,
    promotion_code: promotion_code
  } do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    assert {:ok, view, _html} = live(conn, "/billing/promotion-codes/#{promotion_code.id}")
    on_exit(fn -> Application.delete_env(:accrue_admin, :phase238_read_failure_fixture) end)
    Application.put_env(:accrue_admin, :phase238_read_failure_fixture, :promotion_code_detail)

    html = render_click(view, "retry_read", %{})
    assert html =~ ~s(data-role="promotion-code-unavailable")
    assert html =~ "Promotion code record unavailable"
    refute html =~ "fixture database unavailable"

    Application.delete_env(:accrue_admin, :phase238_read_failure_fixture)
    html = render_click(view, "retry_read", %{})
    refute html =~ ~s(data-role="promotion-code-unavailable")
    assert html =~ "REFER15"
    assert html =~ "Referral coupon"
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
      coupon_id: coupon && coupon.id,
      metadata: %{},
      data: %{},
      lock_version: 1
    }

    %PromotionCode{}
    |> PromotionCode.changeset(Map.merge(defaults, attrs))
    |> TestRepo.insert!()
  end

  defp parent_coupon_heading(html) do
    html
    |> Floki.parse_document!()
    |> Floki.find("[data-ax-drill-section=parent-coupon] h2")
    |> Floki.text()
    |> String.trim()
  end
end
