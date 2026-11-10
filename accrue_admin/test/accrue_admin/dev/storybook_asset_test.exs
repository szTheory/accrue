defmodule AccrueAdmin.Dev.StorybookAssetTest do
  @moduledoc false

  use AccrueAdmin.ConnCase, async: true

  import Plug.Conn
  import Phoenix.ConnTest, only: [build_conn: 0, build_conn: 2, get: 2, html_response: 2]

  defmodule ProdLikeRouter do
    use Phoenix.Router

    import AccrueAdmin.Router

    accrue_admin("/ops", session_keys: [:admin_token], allow_live_reload: false)
  end

  test "serves committed storybook css and js bundles from the storybook asset paths" do
    assert_storybook_asset(
      :storybook_css,
      "text/css; charset=utf-8",
      "priv/static/storybook.css"
    )

    assert_storybook_asset(
      :storybook_js,
      "application/javascript; charset=utf-8",
      "priv/static/storybook.js"
    )
  end

  test "custom Storybook bundle registers hooks without starting its own LiveSocket" do
    js =
      :accrue_admin
      |> Application.app_dir("priv/static/storybook.js")
      |> File.read!()

    assert js =~ "window.storybook.Hooks"
    assert js =~ "CommandPalette"
    assert js =~ "Pagination"
    assert js =~ ~s{document.getElementById("ax-overlay-root")}
    assert js =~ ~s{document.createElement("div")}
    assert js =~ "document.documentElement"
    refute js =~ "LiveSocket"
  end

  test "Storybook dark mode applies dark semantic colors inside the preview sandbox" do
    css =
      :accrue_admin
      |> Application.app_dir("priv/static/storybook.css")
      |> File.read!()

    assert css =~ ~s(html.psb[class~="psb:dark"] .psb-sandbox.accrue-admin)
    assert css =~ "--ax-primary:#f4f7fa"
    assert css =~ ".psb-sandbox.accrue-admin .ax-shell[data-admin-profile=accrue]"
    assert css =~ "--ax-base:#17392d"
    assert css =~ "font-family:Besley"
  end

  test "Storybook serves the selected Accrue profile's fonts and marks beside its CSS" do
    for %{kind: kind, content_type: content_type} <- AccrueAdmin.Assets.profile_assets() do
      path = AccrueAdmin.Assets.hashed_path(kind, "/dev/storybook")

      conn =
        :get
        |> build_conn(path)
        |> Plug.Test.init_test_session(%{})
        |> AccrueAdmin.TestRouter.call([])

      assert conn.status == 200
      assert get_resp_header(conn, "content-type") |> List.first() =~ content_type
    end
  end

  test "storybook asset routes are dev-only and omitted from prod-like routers" do
    dev_paths = AccrueAdmin.TestRouter.__routes__() |> Enum.map(& &1.path)
    prod_paths = ProdLikeRouter.__routes__() |> Enum.map(& &1.path)

    assert AccrueAdmin.Assets.hashed_path(:storybook_css, "/dev/storybook") in dev_paths
    assert AccrueAdmin.Assets.hashed_path(:storybook_js, "/dev/storybook") in dev_paths
    assert "/billing/dev/components" in dev_paths
    assert "/ops/subscriptions" in prod_paths

    refute Enum.any?(prod_paths, &String.contains?(&1, "/dev/storybook"))
    refute Enum.any?(prod_paths, &String.contains?(&1, "/dev/components"))
  end

  test "storybook sidebar links preserve the configured Admin mount path" do
    sandbox_owner = Ecto.Adapters.SQL.Sandbox.start_owner!(AccrueAdmin.TestRepo, shared: true)
    on_exit(fn -> Ecto.Adapters.SQL.Sandbox.stop_owner(sandbox_owner) end)

    conn = get(build_conn(), "/billing/dev/storybook/flows/customer_billing")
    html = html_response(conn, 200)

    assert html =~ ~s{href="/billing/dev/storybook/flows/connected_accounts"}
    refute html =~ ~s{href="/dev/storybook/flows/connected_accounts"}
  end

  test "legacy root-relative Storybook flow URLs redirect to the configured Admin mount" do
    conn = get(build_conn(), "/dev/storybook/flows/connected_accounts?tab=investigation")

    assert conn.status == 302

    assert get_resp_header(conn, "location") == [
             "/billing/dev/storybook/flows/connected_accounts?tab=investigation"
           ]
  end

  test "phoenix_storybook remains scoped to dev and test in the package dependency list" do
    mix_source =
      Path.expand("../../../mix.exs", __DIR__)
      |> File.read!()

    assert mix_source =~ ~s({:phoenix_storybook, "~> 1.2", only: [:dev, :test]})
  end

  test "example host keeps admin dev routes disabled in its package mount" do
    router_source =
      repo_root()
      |> Path.join("examples/accrue_host/lib/accrue_host_web/router.ex")
      |> File.read!()

    assert router_source =~ "allow_live_reload: false"
    refute router_source =~ "live_storybook"
    refute router_source =~ "/dev/storybook"
  end

  defp assert_storybook_asset(kind, expected_content_type, static_path) do
    path = AccrueAdmin.Assets.hashed_path(kind, "/dev/storybook")

    conn =
      :get
      |> build_conn(path)
      |> Plug.Test.init_test_session(%{})
      |> AccrueAdmin.TestRouter.call([])

    assert conn.status == 200
    assert get_resp_header(conn, "cache-control") == ["public, max-age=31536000, immutable"]
    assert get_resp_header(conn, "content-type") == [expected_content_type]

    assert conn.resp_body ==
             File.read!(Application.app_dir(:accrue_admin, static_path))
  end

  defp repo_root do
    Path.expand("../../../../", __DIR__)
  end
end
