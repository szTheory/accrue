defmodule AccruePortal.AdminProfileIsolationTest do
  use AccruePortal.ConnCase, async: false

  setup do
    branding = Application.get_env(:accrue, :branding)
    admin_branding = Application.get_env(:accrue, :admin_branding)

    on_exit(fn ->
      if is_nil(branding) do
        Application.delete_env(:accrue, :branding)
      else
        Application.put_env(:accrue, :branding, branding)
      end

      if is_nil(admin_branding) do
        Application.delete_env(:accrue, :admin_branding)
      else
        Application.put_env(:accrue, :admin_branding, admin_branding)
      end
    end)

    Application.put_env(:accrue, :branding,
      business_name: "Host Billing",
      from_email: "billing@host.test",
      support_email: "support@host.test",
      logo_url: "https://host.test/host-mark.svg",
      accent_color: "#A24D73",
      secondary_color: "#404B5A",
      font_stack: "Host Sans, sans-serif",
      theme: :system
    )

    Application.put_env(:accrue, :admin_branding, profile: :accrue)

    :ok
  end

  test "Portal session, root and shared stylesheet remain host-branded with Admin profile selected" do
    session =
      build_conn()
      |> Plug.Test.init_test_session(%{})
      |> AccruePortal.BrandPlug.call([])
      |> AccruePortal.Router.__session__([], "/billing")

    portal = session["accrue_portal"]
    brand = portal["brand"]

    assert brand == %{
             business_name: "Host Billing",
             logo_url: "https://host.test/host-mark.svg",
             accent_color: "#A24D73",
             secondary_color: "#404B5A",
             font_stack: "Host Sans, sans-serif",
             support_email: "support@host.test"
           }

    assert portal["brand_css_path"] == AccruePortal.Assets.hashed_path(:brand, "/billing")
    assert portal["assets_css_path"] == AccruePortal.Assets.hashed_path(:css, "/billing")
    assert portal["assets_js_path"] == AccruePortal.Assets.hashed_path(:js, "/billing")

    html =
      render_component(&AccruePortal.Layouts.root/1, %{
        brand: brand,
        theme: portal["theme"],
        theme_locked: portal["theme_locked"],
        csp_nonce: "portal-nonce",
        brand_css_path: portal["brand_css_path"],
        assets_css_path: portal["assets_css_path"],
        assets_js_path: portal["assets_js_path"],
        phoenix_js_path: portal["phoenix_js_path"],
        live_view_js_path: portal["live_view_js_path"],
        base_path: portal["mount_path"],
        inner_content: Phoenix.HTML.raw("<main>Portal content</main>")
      })

    assert html =~ ~s(src="https://host.test/host-mark.svg")
    assert html =~ ~s(alt="Host Billing")
    assert html =~ ~s(--accrue-brand-accent:#A24D73;)
    assert html =~ ~s(--accrue-brand-secondary:#404B5A;)
    assert html =~ ~s(--accrue-brand-font:Host Sans, sans-serif;)
    assert html =~ portal["brand_css_path"]
    assert html =~ portal["assets_css_path"]
    assert html =~ portal["assets_js_path"]
    refute html =~ "data-admin-profile"
    refute html =~ "accrue-admin"
    refute html =~ "/admin/assets/css-"
    refute html =~ "/admin/assets/js-"

    asset_path = AccruePortal.Assets.hashed_path(:brand, "/billing")
    asset_response = get(build_conn(), asset_path)
    expected_css = File.read!(Application.app_dir(:accrue, "priv/static/brand.css"))

    assert response(asset_response, 200) == expected_css

    assert get_resp_header(asset_response, "cache-control") == [
             "public, max-age=31536000, immutable"
           ]
  end
end
