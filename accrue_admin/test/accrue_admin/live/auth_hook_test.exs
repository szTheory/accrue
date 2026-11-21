defmodule AccrueAdmin.AuthHookTest do
  use AccrueAdmin.LiveCase, async: false

  require Phoenix.ChannelTest

  defmodule AuthAdapter do
    @behaviour Accrue.Auth

    @impl Accrue.Auth
    def current_user(%{"admin_token" => "admin"}), do: %{id: "admin_1", role: :admin}
    def current_user(%{"admin_token" => "staff"}), do: %{id: "staff_1", role: :support}
    def current_user(_), do: nil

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
    :ok
  end

  test "admin sessions mount the billing page", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")

    assert {:ok, _view, html} = live(conn, "/billing")
    assert html =~ "<title>Recent activity</title>"
  end

  test "non-admin sessions are redirected before render", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "staff")

    assert {:error, {:redirect, %{to: "/"}}} = live(conn, "/billing")
  end

  test "router-mounted LiveView joins without a URL are rejected", %{conn: conn} do
    conn = Phoenix.ConnTest.init_test_session(conn, admin_token: "admin")
    conn = get(conn, "/billing")
    document = Floki.parse_document!(html_response(conn, 200))
    [root] = Floki.find(document, "[data-phx-main]")
    [view_id] = Floki.attribute(root, "id")
    [session_token] = Floki.attribute(root, "data-phx-session")
    [static_token] = Floki.attribute(root, "data-phx-static")

    {:ok, socket} =
      Phoenix.ChannelTest.connect(Phoenix.LiveView.Socket, %{},
        connect_info: %{session: Plug.Conn.get_session(conn)}
      )

    assert {:error, %{reason: "unauthorized"}} =
             Phoenix.ChannelTest.join(socket, "lv:#{view_id}", %{
               "session" => session_token,
               "static" => static_token
             })
  end

  test "invalid and non-admin sessions are denied before collection routes render" do
    collections = [
      {"customers", "/billing/customers"},
      {"subscriptions", "/billing/subscriptions"},
      {"invoices", "/billing/invoices"},
      {"payments", "/billing/payments"},
      {"events", "/billing/events"},
      {"webhooks", "/billing/webhooks"},
      {"coupons", "/billing/coupons"},
      {"promotion codes", "/billing/promotion-codes"},
      {"Connect", "/billing/connect"}
    ]

    for {access, token} <- [support: "staff", invalid: "invalid"] do
      for {collection, path} <- collections do
        conn =
          Phoenix.ConnTest.init_test_session(Phoenix.ConnTest.build_conn(), admin_token: token)

        assert {:error, {:redirect, %{to: "/"}}} = live(conn, path),
               "#{access} access rendered the #{collection} collection"
      end
    end
  end
end
