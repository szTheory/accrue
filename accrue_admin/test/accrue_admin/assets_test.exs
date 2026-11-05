defmodule AccrueAdmin.AssetsTest do
  use AccrueAdmin.ConnCase, async: true

  import Plug.Conn

  test "hashes reflect committed bundle contents" do
    brand = File.read!(Application.app_dir(:accrue, "priv/static/brand.css"))
    css = File.read!(Application.app_dir(:accrue_admin, "priv/static/accrue_admin.css"))
    js = File.read!(Application.app_dir(:accrue_admin, "priv/static/accrue_admin.js"))

    assert AccrueAdmin.Assets.brand_hash() == md5(brand)
    assert AccrueAdmin.Assets.css_hash() == md5(css)
    assert AccrueAdmin.Assets.js_hash() == md5(js)
  end

  test "registers exact package profile mark routes" do
    paths = AccrueAdmin.TestRouter.__routes__() |> Enum.map(& &1.path)

    expected_filenames = [
      "accrue-symbol-32-light.svg",
      "accrue-symbol-32-dark.svg",
      "PublicSans-normal-400-700.woff2",
      "Besley-normal-400-900.woff2",
      "IBMPlexMono-normal-400.woff2"
    ]

    for filename <- expected_filenames do
      assert "/billing/assets/#{filename}" in paths
    end

    assets = AccrueAdmin.Assets.profile_assets()
    assert Enum.map(assets, & &1.filename) |> Enum.sort() == Enum.sort(expected_filenames)

    for %{
          kind: kind,
          filename: filename,
          package_path: package_path,
          content_type: content_type,
          hash: hash
        } <- assets do
      assert MapSet.new(Map.keys(assets |> hd())) ==
               MapSet.new([:kind, :filename, :package_path, :content_type, :hash])

      expected_body = File.read!(Application.app_dir(:accrue_admin, package_path))
      assert md5(expected_body) == hash

      assert AccrueAdmin.Assets.hashed_path(kind, "/billing") ==
               "/billing/assets/#{filename}?v=#{hash}"

      conn =
        :get
        |> build_conn(AccrueAdmin.Assets.hashed_path(kind, "/billing"))
        |> Plug.Test.init_test_session(%{})
        |> AccrueAdmin.TestRouter.call([])

      assert conn.status == 200
      assert get_resp_header(conn, "cache-control") == ["public, max-age=31536000, immutable"]
      assert get_resp_header(conn, "etag") == [~s("#{hash}")]
      assert [response_type] = get_resp_header(conn, "content-type")
      assert String.starts_with?(response_type, content_type)
      assert conn.resp_body == expected_body
    end

    for path <- [
          "/billing/assets/accrue-symbol-32-unknown.svg",
          "/billing/assets/../config/test.exs"
        ] do
      assert :error == Phoenix.Router.route_info(AccrueAdmin.TestRouter, "GET", path, "localhost")
    end
  end

  test "serves the selected profile fonts with their retained OFL notices" do
    assets = AccrueAdmin.Assets.profile_assets()
    css = File.read!(Application.app_dir(:accrue_admin, "priv/static/accrue_admin.css"))

    for {family, filename, notice_filename} <- [
          {"Public Sans", "PublicSans-normal-400-700.woff2", "OFL-PublicSans.txt"},
          {"Besley", "Besley-normal-400-900.woff2", "OFL-Besley.txt"},
          {"IBM Plex Mono", "IBMPlexMono-normal-400.woff2", "OFL-IBMPlexMono.txt"}
        ] do
      font = Enum.find(assets, &(&1.filename == filename))
      assert font
      assert css =~ family
      assert css =~ "#{filename}?v=#{font.hash}"

      notice =
        File.read!(Application.app_dir(:accrue_admin, "priv/static/fonts/#{notice_filename}"))

      assert notice =~ "SIL Open Font License, Version 1.1"
    end

    assert css =~ "--ax-font-mono:\"IBM Plex Mono\""
    assert css =~ "--ax-type-metric-font:400"
    assert css =~ "data-admin-profile=accrue"
  end

  test "serves css from the mounted package route" do
    conn =
      :get
      |> build_conn(AccrueAdmin.Assets.hashed_path(:css, "/billing"))
      |> Plug.Test.init_test_session(%{})
      |> AccrueAdmin.TestRouter.call([])

    assert conn.status == 200
    assert get_resp_header(conn, "cache-control") == ["public, max-age=31536000, immutable"]
    assert get_resp_header(conn, "content-type") == ["text/css; charset=utf-8"]

    assert conn.resp_body ==
             File.read!(Application.app_dir(:accrue_admin, "priv/static/accrue_admin.css"))
  end

  test "serves js from the mounted package route" do
    conn =
      :get
      |> build_conn(AccrueAdmin.Assets.hashed_path(:js, "/billing"))
      |> Plug.Test.init_test_session(%{})
      |> AccrueAdmin.TestRouter.call([])

    assert conn.status == 200
    assert get_resp_header(conn, "content-type") == ["application/javascript; charset=utf-8"]

    assert conn.resp_body ==
             File.read!(Application.app_dir(:accrue_admin, "priv/static/accrue_admin.js"))
  end

  test "serves self-hosted fonts from the mounted package routes" do
    for {path, filename} <- [
          {"/billing/assets/geist-sans-vf.woff2", "geist-sans-vf.woff2"},
          {"/billing/assets/geist-mono-vf.woff2", "geist-mono-vf.woff2"}
        ] do
      conn =
        :get
        |> build_conn(path)
        |> Plug.Test.init_test_session(%{})
        |> AccrueAdmin.TestRouter.call([])

      expected = File.read!(Application.app_dir(:accrue_admin, "priv/static/fonts/#{filename}"))

      assert conn.status == 200
      assert get_resp_header(conn, "cache-control") == ["public, max-age=31536000, immutable"]
      assert get_resp_header(conn, "content-type") == ["font/woff2; charset=utf-8"]
      assert conn.resp_body == expected
    end
  end

  defp md5(body) do
    :md5
    |> :crypto.hash(body)
    |> Base.encode16(case: :lower)
  end
end
