defmodule AccrueAdmin.RouterTest do
  use AccrueAdmin.ConnCase, async: true

  defmodule ProdLikeRouter do
    use Phoenix.Router

    import AccrueAdmin.Router

    accrue_admin("/ops", session_keys: [:admin_token], allow_live_reload: false)
  end

  defmodule RootMountRouter do
    use Phoenix.Router

    import AccrueAdmin.Router

    accrue_admin("/", session_keys: [:admin_token], allow_live_reload: false)
  end

  test "mount macro emits isolated asset routes and live session routes" do
    paths =
      AccrueAdmin.TestRouter.__routes__()
      |> Enum.map(& &1.path)

    assert "/billing/assets/css-#{AccrueAdmin.Assets.css_hash()}" in paths
    assert "/billing/assets/js-#{AccrueAdmin.Assets.js_hash()}" in paths
    assert "/billing/assets/brand-#{AccrueAdmin.Assets.brand_hash()}" in paths
    assert "/billing" in paths
    assert "/billing/dev/clock" in paths
    assert "/billing/dev/email-preview" in paths
    assert "/billing/dev/webhook-fixtures" in paths
    assert "/billing/dev/components" in paths
    assert "/billing/dev/fake-inspect" in paths
  end

  test "route source identity retains router, method, path, LiveView module, and action" do
    alias AccrueAdmin.Dev.AdminCatalog

    route =
      Enum.find(AccrueAdmin.TestRouter.__routes__(), &(&1.path == "/billing/subscriptions/:id"))

    rows =
      AdminCatalog.source_rows(%{
        router: [%{router: "billing-test", mount: "/billing", route: route}]
      })

    assert Enum.any?(rows, fn row ->
             row.source == :router and
               row.key =~ "billing-test" and
               row.key =~ "GET" and
               row.key =~ "/billing/subscriptions/:id" and
               row.key =~ "AccrueAdmin.Live.SubscriptionLive" and
               row.key =~ "show"
           end)
  end

  test "optional Mailglass development routes are observed only when the package is available" do
    routes = AccrueAdmin.TestRouter.__routes__()
    mailglass_routes = Enum.filter(routes, &String.starts_with?(&1.path, "/billing/dev/mail"))

    if Code.ensure_loaded?(MailglassAdmin.Router) do
      assert Enum.any?(mailglass_routes, &String.starts_with?(&1.path, "/billing/dev/mail"))
    else
      assert mailglass_routes == []
    end
  end

  test "root mount keeps the existing customer billing route suffixes registered" do
    root_paths = RootMountRouter.__routes__() |> Enum.map(& &1.path)
    billing_paths = AccrueAdmin.TestRouter.__routes__() |> Enum.map(& &1.path)

    for {root_path, billing_path} <- [
          {"/", "/billing"},
          {"/customers", "/billing/customers"},
          {"/customers/:id", "/billing/customers/:id"},
          {"/subscriptions", "/billing/subscriptions"},
          {"/subscriptions/:id", "/billing/subscriptions/:id"},
          {"/invoices", "/billing/invoices"},
          {"/invoices/:id", "/billing/invoices/:id"},
          {"/payments", "/billing/payments"},
          {"/payments/:id", "/billing/payments/:id"},
          {"/analytics/recovery", "/billing/analytics/recovery"},
          {"/events", "/billing/events"},
          {"/webhooks", "/billing/webhooks"},
          {"/coupons", "/billing/coupons"},
          {"/promotion-codes", "/billing/promotion-codes"},
          {"/connect", "/billing/connect"}
        ] do
      assert root_path in root_paths
      assert billing_path in billing_paths
    end
  end

  test "session callback only forwards explicit host session keys" do
    conn =
      build_conn()
      |> Plug.Test.init_test_session(%{
        "admin_token" => "token-123",
        "ignored" => "secret"
      })

    session =
      conn
      |> AccrueAdmin.CSPPlug.call([])
      |> AccrueAdmin.BrandPlug.call([])
      |> AccrueAdmin.Router.__session__([:admin_token], "/billing")

    assert session["admin_token"] == "token-123"
    refute Map.has_key?(session, "ignored")

    assert session["accrue_admin"]["brand_css_path"] ==
             AccrueAdmin.Assets.hashed_path(:brand, "/billing")

    assert session["accrue_admin"]["assets_css_path"] ==
             AccrueAdmin.Assets.hashed_path(:css, "/billing")

    assert session["accrue_admin"]["assets_js_path"] ==
             AccrueAdmin.Assets.hashed_path(:js, "/billing")

    assert session["accrue_admin"]["mount_path"] == "/billing"
    assert session["accrue_admin"]["theme"] == "system"
  end

  test "root-mounted session asset URLs use one leading slash" do
    conn =
      build_conn()
      |> Plug.Test.init_test_session(%{})
      |> AccrueAdmin.CSPPlug.call([])
      |> AccrueAdmin.BrandPlug.call([])

    session = AccrueAdmin.Router.__session__(conn, [], "/")
    admin_session = session["accrue_admin"]

    assert admin_session["brand_css_path"] == AccrueAdmin.Assets.hashed_path(:brand, "/")
    assert admin_session["assets_css_path"] == AccrueAdmin.Assets.hashed_path(:css, "/")
    assert admin_session["assets_js_path"] == AccrueAdmin.Assets.hashed_path(:js, "/")
    refute admin_session["brand_css_path"] =~ "//assets/"
    refute admin_session["assets_css_path"] =~ "//assets/"
    refute admin_session["assets_js_path"] =~ "//assets/"
    assert AccrueAdmin.Assets.hashed_path(:storybook_css, "/") =~ ~r{^/assets/}
    assert AccrueAdmin.Assets.hashed_path(:storybook_js, "/") =~ ~r{^/assets/}
  end

  test "prod-like compilation omits dev routes" do
    prod_paths = Enum.map(ProdLikeRouter.__routes__(), & &1.path)
    refute "/ops/dev/clock" in prod_paths
    assert "/ops" in prod_paths
  end

  test "mounted asset routes resolve without host static configuration" do
    conn =
      :get
      |> build_conn("/billing/assets/css-#{AccrueAdmin.Assets.css_hash()}")
      |> Plug.Test.init_test_session(%{})
      |> AccrueAdmin.TestRouter.call([])

    assert conn.status == 200
  end

  # Wave 2: RedirectController and router changes shipped in 175-03.
  describe "/charges redirects" do
    test "GET /billing/charges redirects 302 to /billing/payments" do
      conn =
        :get
        |> build_conn("/billing/charges")
        |> Plug.Test.init_test_session(%{})
        |> AccrueAdmin.TestRouter.call([])

      assert conn.status == 302
      location = conn |> get_resp_header("location") |> List.first()
      assert location =~ "/payments"
    end

    test "GET /billing/charges/:id redirects 302 to /billing/payments/:id" do
      charge_id = "charge_abc123"

      conn =
        :get
        |> build_conn("/billing/charges/#{charge_id}")
        |> Plug.Test.init_test_session(%{})
        |> AccrueAdmin.TestRouter.call([])

      assert conn.status == 302
      location = conn |> get_resp_header("location") |> List.first()
      assert location =~ "/payments/#{charge_id}"
    end
  end
end
