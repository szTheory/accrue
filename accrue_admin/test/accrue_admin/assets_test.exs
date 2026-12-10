defmodule AccrueAdmin.AssetsTest do
  use AccrueAdmin.ConnCase, async: true

  import Plug.Conn

  defmodule RootMountRouter do
    use Phoenix.Router

    import AccrueAdmin.Router

    accrue_admin("/", session_keys: [:admin_token], allow_live_reload: false)
  end

  @reviewed_inventory [
    {"priv/static/brand/accrue-symbol-32-light.svg",
     "4a0849d480a187dfa577a7228b05b5f2650ea06dc9d6536ca3697e4da517611e"},
    {"priv/static/brand/accrue-symbol-32-dark.svg",
     "51ec6cda82c61c87202984f0f4eb627f1558c0d4094c33efccedb0eb6c2f7375"},
    {"priv/static/fonts/PublicSans-normal-400-700.woff2",
     "c1b6da516e0062e9c2f341b3a51dd2d621d946da72f06c6cfe05fd9d2dd8622d"},
    {"priv/static/fonts/Besley-normal-400-900.woff2",
     "f6acafeade510fcd949a828d210b8b917350030eb039e64b20e8c8a7580ed1b1"},
    {"priv/static/fonts/IBMPlexMono-normal-400.woff2",
     "c36f509c0a8f9f85f29cb44bc8701d8a9e0b14c499e77a884f789ead7093a7ac"},
    {"priv/static/fonts/OFL-PublicSans.txt",
     "157a9e77f7580246e97c769490e2e977ae94399f9d30f4556015c41fe8c28bac"},
    {"priv/static/fonts/OFL-Besley.txt",
     "e8d81ba3b06080b764626d4385f319344e102ddf2c08bb4209412ac22d695f69"},
    {"priv/static/fonts/OFL-IBMPlexMono.txt",
     "7e6b2818edbd8f6a01ae80641cc8f16a51080d08fb4e532be3a0b6f74adb07da"}
  ]

  @profile_families [
    {"Public Sans", "PublicSans-normal-400-700.woff2", "OFL-PublicSans.txt"},
    {"Besley", "Besley-normal-400-900.woff2", "OFL-Besley.txt"},
    {"IBM Plex Mono", "IBMPlexMono-normal-400.woff2", "OFL-IBMPlexMono.txt"}
  ]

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
      "accrue-lockup-light.svg",
      "accrue-lockup-dark.svg",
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

  test "selected profile assets and notices match the reviewed inventory" do
    assets = AccrueAdmin.Assets.profile_assets()

    for {package_path, expected_sha256} <- @reviewed_inventory do
      body = File.read!(Application.app_dir(:accrue_admin, package_path))
      assert sha256(body) == expected_sha256, package_path

      if String.ends_with?(package_path, ".woff2") do
        assert binary_part(body, 0, 4) == "wOF2", package_path
      end

      if String.starts_with?(package_path, "priv/static/fonts/OFL-") do
        assert body =~ "SIL Open Font License, Version 1.1", package_path
      end
    end

    css = File.read!(Application.app_dir(:accrue_admin, "priv/static/accrue_admin.css"))

    css_font_urls =
      Regex.scan(~r/src:url\(([^?)]*)\?v=([a-f0-9]{32})\)/, css, capture: :all_but_first)
      |> Enum.map(fn [filename, hash] -> {Path.basename(filename), hash} end)
      |> Enum.sort()

    registered_font_urls =
      assets
      |> Enum.filter(&(&1.content_type == "font/woff2"))
      |> Enum.map(&{&1.filename, &1.hash})
      |> Enum.sort()

    assert css_font_urls == registered_font_urls

    assert Enum.map(@profile_families, &elem(&1, 1)) |> Enum.sort() ==
             Enum.map(registered_font_urls, &elem(&1, 0))
  end

  test "root-mounted profile asset routes return the exact package bytes" do
    for %{kind: kind, package_path: package_path, content_type: content_type} <-
          AccrueAdmin.Assets.profile_assets() do
      path = AccrueAdmin.Assets.hashed_path(kind, "/")
      expected_body = File.read!(Application.app_dir(:accrue_admin, package_path))

      conn =
        :get
        |> build_conn(path)
        |> Plug.Test.init_test_session(%{})
        |> RootMountRouter.call([])

      assert conn.status == 200
      assert conn.resp_body == expected_body
      assert [response_type] = get_resp_header(conn, "content-type")
      assert String.starts_with?(response_type, content_type)
    end
  end

  test "opt-in Hex archive contains the exact reviewed profile assets and notices" do
    if System.get_env("PHASE256_VERIFY_PACKAGE") == "1" do
      project = Mix.Project.config()
      archive_path = Path.join(File.cwd!(), "#{project[:app]}-#{project[:version]}.tar")
      assert File.regular?(archive_path), "build the package first: #{archive_path}"

      package_files = package_archive_files!(archive_path)

      for {package_path, expected_sha256} <- @reviewed_inventory do
        archived_body = Map.get(package_files, package_path)
        assert is_binary(archived_body), "archive is missing #{package_path}"
        assert sha256(archived_body) == expected_sha256, package_path

        package_body = File.read!(Application.app_dir(:accrue_admin, package_path))
        assert archived_body == package_body, "archive bytes differ for #{package_path}"
      end

      css_path = "priv/static/accrue_admin.css"

      assert Map.get(package_files, css_path) ==
               File.read!(Application.app_dir(:accrue_admin, css_path))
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

  defp sha256(body) do
    :sha256
    |> :crypto.hash(body)
    |> Base.encode16(case: :lower)
  end

  defp package_archive_files!(archive_path) do
    {:ok, outer_entries} = :erl_tar.extract(String.to_charlist(archive_path), [:memory])
    outer_files = Map.new(outer_entries, fn {path, body} -> {List.to_string(path), body} end)
    {:ok, contents_tar} = Map.fetch(outer_files, "contents.tar.gz")

    {:ok, package_entries} =
      :erl_tar.extract({:binary, contents_tar}, [:memory, :compressed])

    Map.new(package_entries, fn {path, body} -> {List.to_string(path), body} end)
  end
end
