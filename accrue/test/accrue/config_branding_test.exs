defmodule Accrue.ConfigBrandingTest do
  @moduledoc """
  Nested `:branding` NimbleOptions schema + helpers + `validate_hex/1`
  custom validator.
  """
  use ExUnit.Case, async: false

  alias Accrue.Config

  setup do
    # Snapshot + restore brand-related app env so per-test
    # manipulation doesn't bleed into other suites running in the same BEAM.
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

    :ok
  end

  describe "branding/0 and branding/1" do
    test "branding/0 returns keyword list with all branding keys populated with defaults" do
      kw = Config.branding()
      assert is_list(kw)

      expected_keys = [
        :business_name,
        :from_name,
        :from_email,
        :support_email,
        :reply_to_email,
        :logo_url,
        :logo_dark_url,
        :accent_color,
        :secondary_color,
        :font_stack,
        :company_address,
        :support_url,
        :social_links,
        :list_unsubscribe_url,
        :theme
      ]

      for k <- expected_keys do
        assert Keyword.has_key?(kw, k), "expected branding key #{inspect(k)}"
      end
    end

    test "theme default is :system" do
      assert Config.branding(:theme) == :system
    end

    test "theme accepts :light and :dark" do
      Application.put_env(:accrue, :branding,
        from_email: "noreply@example.test",
        support_email: "support@example.test",
        theme: :dark
      )

      assert Config.branding(:theme) == :dark
    end

    test "branding/1 returns default business_name Accrue" do
      assert Config.branding(:business_name) == "Accrue"
    end

    test "branding/1 returns default accent_color #1F6FEB" do
      assert Config.branding(:accent_color) == "#1F6FEB"
    end

    test "branding/1 returns default secondary_color #6B7280" do
      assert Config.branding(:secondary_color) == "#6B7280"
    end

    test "social_links default is empty keyword list" do
      assert Config.branding(:social_links) == []
    end

    test "reply_to_email default is nil" do
      assert Config.branding(:reply_to_email) == nil
    end
  end

  describe "admin_branding/0 and admin_branding/1" do
    test "falls back to customer billing branding when no admin override is configured" do
      Application.put_env(:accrue, :branding,
        business_name: "Acme Billing",
        from_email: "billing@acme.test",
        support_email: "support@acme.test",
        logo_url: "https://example.test/logo.svg",
        accent_color: "#5E9E84"
      )

      Application.delete_env(:accrue, :admin_branding)

      assert Config.admin_branding(:app_name) == "Acme Billing"
      assert Config.admin_branding(:logo_url) == "https://example.test/logo.svg"
      assert Config.admin_branding(:accent_color) == "#5E9E84"
      assert Config.admin_branding(:theme) == :system
    end

    test "unset and empty Admin branding keep the host-derived fallback" do
      Application.put_env(:accrue, :branding,
        business_name: "Host Billing",
        from_email: "billing@host.test",
        support_email: "support@host.test",
        logo_url: "https://host.test/logo.svg",
        accent_color: "#397A64",
        theme: :system
      )

      for admin_branding <- [:unset, []] do
        case admin_branding do
          :unset -> Application.delete_env(:accrue, :admin_branding)
          [] -> Application.put_env(:accrue, :admin_branding, [])
        end

        assert Config.admin_branding(:app_name) == "Host Billing"
        assert Config.admin_branding(:logo_url) == "https://host.test/logo.svg"
        assert Config.admin_branding(:accent_color) == "#397A64"
        assert Config.admin_branding(:theme) == :system
      end
    end

    test "uses explicit admin branding without changing customer billing branding" do
      Application.put_env(:accrue, :branding,
        business_name: "CohortFlow",
        from_email: "billing@cohortflow.test",
        support_email: "support@cohortflow.test",
        accent_color: "#26785F"
      )

      Application.put_env(:accrue, :admin_branding,
        app_name: "Accrue Admin",
        accent_color: "#5D79F6"
      )

      assert Config.branding(:business_name) == "CohortFlow"
      assert Config.admin_branding(:app_name) == "Accrue Admin"
      assert Config.admin_branding(:logo_url) == nil
      assert Config.admin_branding(:accent_color) == "#5D79F6"
      assert Config.admin_branding(:theme) == :system
    end

    test "partial and full legacy overrides retain their existing defaults" do
      Application.delete_env(:accrue, :admin_branding)

      Application.put_env(:accrue, :admin_branding, app_name: "Operations")

      assert Config.admin_branding(:app_name) == "Operations"
      assert Config.admin_branding(:logo_url) == nil
      assert Config.admin_branding(:accent_color) == "#5D79F6"
      assert Config.admin_branding(:theme) == :system

      Application.put_env(:accrue, :admin_branding,
        app_name: "Complete Operations",
        logo_url: "https://host.test/admin.svg",
        accent_color: "#335544",
        theme: :dark
      )

      assert Config.admin_branding() == [
               app_name: "Complete Operations",
               logo_url: "https://host.test/admin.svg",
               accent_color: "#335544",
               theme: :dark
             ]
    end

    test "accepts a host-forced admin theme" do
      Application.put_env(:accrue, :admin_branding,
        app_name: "Accrue Admin",
        theme: :dark
      )

      assert Config.admin_branding(:theme) == :dark
    end

    test "selected Accrue profile supplies identity before legacy defaults" do
      Application.put_env(:accrue, :admin_branding, profile: :accrue)

      assert Config.admin_branding(:profile) == :accrue
      assert Config.admin_branding(:app_name) == "Accrue Admin"
      assert Config.admin_branding(:accent_color) == "#17392D"
    end

    test "explicit Admin identity values override the selected profile" do
      Application.put_env(:accrue, :admin_branding,
        profile: :accrue,
        app_name: "Operator Desk",
        accent_color: "#274D3A"
      )

      assert Config.admin_branding(:app_name) == "Operator Desk"
      assert Config.admin_branding(:accent_color) == "#274D3A"
    end

    test "profile overrides win by key presence including nil and empty logos" do
      for logo_url <- [nil, "", "https://host.test/mark.svg"] do
        Application.put_env(:accrue, :admin_branding,
          profile: :accrue,
          app_name: "Operator Desk",
          logo_url: logo_url,
          accent_color: "#5D79F6",
          theme: :light
        )

        branding = Config.admin_branding()

        assert branding[:profile] == :accrue
        assert branding[:app_name] == "Operator Desk"
        assert branding[:logo_url] == logo_url
        assert branding[:accent_color] == "#5D79F6"
        assert branding[:accent_color_explicit?]
        assert branding[:logo_url_explicit?]
        assert branding[:theme] == :light
      end
    end

    test "profile selection preserves the supplied keys through validation" do
      normalized =
        Config.validate!(repo: Accrue.TestRepo, admin_branding: [profile: :accrue])

      normalized_admin_branding = Keyword.fetch!(normalized, :admin_branding)

      assert normalized_admin_branding == [profile: :accrue]

      Application.put_env(:accrue, :admin_branding, normalized_admin_branding)

      assert Config.admin_branding(:app_name) == "Accrue Admin"
      assert Config.admin_branding(:accent_color) == "#17392D"
    end

    test "normalized profile config keeps every explicitly supplied key" do
      normalized =
        Config.validate!(
          repo: Accrue.TestRepo,
          admin_branding: [
            profile: :accrue,
            app_name: "Normalized Desk",
            logo_url: nil,
            theme: :dark
          ]
        )

      normalized_admin_branding = Keyword.fetch!(normalized, :admin_branding)

      assert Keyword.keys(normalized_admin_branding) == [:profile, :app_name, :logo_url, :theme]

      Application.put_env(:accrue, :admin_branding, normalized_admin_branding)
      resolved = Config.admin_branding()

      assert resolved[:app_name] == "Normalized Desk"
      assert resolved[:logo_url] == nil
      assert resolved[:logo_url_explicit?]
      assert resolved[:theme] == :dark
      assert resolved[:accent_color] == "#17392D"
      refute resolved[:accent_color_explicit?]
    end

    test "rejects an unsupported Admin profile" do
      assert_raise NimbleOptions.ValidationError, fn ->
        Config.validate!(admin_branding: [profile: :unsupported])
      end
    end

    test "rejects malformed Admin profile values and non-keyword config" do
      for invalid <- ["accrue", :unsupported] do
        assert_raise NimbleOptions.ValidationError, fn ->
          Config.validate!(admin_branding: [profile: invalid])
        end
      end

      assert_raise NimbleOptions.ValidationError, fn ->
        Config.validate!(admin_branding: :accrue)
      end
    end

    test "rejects alpha accent overrides for the selected Accrue profile" do
      accent_color = "#17392D80"

      error =
        assert_raise NimbleOptions.ValidationError, ~r/opaque hex color/, fn ->
          Config.validate!(
            repo: Accrue.TestRepo,
            admin_branding: [profile: :accrue, accent_color: accent_color]
          )
        end

      assert error.key == :accent_color
      assert error.keys_path == [:admin_branding]
      assert error.value == accent_color

      Application.put_env(:accrue, :admin_branding,
        profile: :accrue,
        accent_color: accent_color
      )

      assert_raise NimbleOptions.ValidationError, ~r/opaque hex color/, fn ->
        Config.validate_at_boot!()
      end

      shared_branding =
        Config.validate!(repo: Accrue.TestRepo, branding: [accent_color: accent_color])
        |> Keyword.fetch!(:branding)

      legacy_admin_branding =
        Config.validate!(repo: Accrue.TestRepo, admin_branding: [accent_color: accent_color])
        |> Keyword.fetch!(:admin_branding)

      assert shared_branding[:accent_color] == accent_color
      assert legacy_admin_branding[:accent_color] == accent_color

      Application.put_env(:accrue, :branding, accent_color: accent_color)
      Application.put_env(:accrue, :admin_branding, accent_color: accent_color)

      assert :ok = Config.validate_at_boot!()
    end
  end

  describe "validate_hex/1" do
    test "accepts #rgb (3-char)" do
      assert Config.validate_hex("#fff") == {:ok, "#fff"}
      assert Config.validate_hex("#0A1") == {:ok, "#0A1"}
    end

    test "accepts #rrggbb (6-char)" do
      assert Config.validate_hex("#1F6FEB") == {:ok, "#1F6FEB"}
      assert Config.validate_hex("#6b7280") == {:ok, "#6b7280"}
    end

    test "accepts #rrggbbaa (8-char)" do
      assert Config.validate_hex("#1F6FEBff") == {:ok, "#1F6FEBff"}
    end

    test "rejects non-hex string" do
      assert {:error, _} = Config.validate_hex("not-hex")
    end

    test "rejects non-hex characters inside # prefix" do
      assert {:error, _} = Config.validate_hex("#xyz")
      assert {:error, _} = Config.validate_hex("#gggggg")
    end

    test "rejects wrong length" do
      assert {:error, _} = Config.validate_hex("#12")
      assert {:error, _} = Config.validate_hex("#12345")
      assert {:error, _} = Config.validate_hex("#1234567")
    end

    test "rejects non-string input" do
      assert {:error, _} = Config.validate_hex(nil)
      assert {:error, _} = Config.validate_hex(123)
      assert {:error, _} = Config.validate_hex(:red)
    end
  end

  describe "validate_at_boot!/0 with branding schema" do
    test "read-only config may omit :from_email" do
      Application.put_env(:accrue, :branding, support_email: "support@example.test")
      assert :ok = Config.validate_at_boot!()
    end

    test "read-only config may omit :support_email" do
      Application.put_env(:accrue, :branding, from_email: "noreply@example.test")
      assert :ok = Config.validate_at_boot!()
    end

    test "read-only config may omit branding entirely" do
      Application.delete_env(:accrue, :branding)
      assert :ok = Config.validate_at_boot!()
    end

    test "fails loud when accent_color is not hex" do
      Application.put_env(:accrue, :branding,
        from_email: "noreply@example.test",
        support_email: "support@example.test",
        accent_color: "red"
      )

      assert_raise NimbleOptions.ValidationError, ~r/hex/, fn ->
        Config.validate_at_boot!()
      end
    end

    test "fails loud when admin accent_color is not hex" do
      Application.put_env(:accrue, :admin_branding,
        app_name: "Accrue Admin",
        accent_color: "cobalt"
      )

      assert_raise NimbleOptions.ValidationError, ~r/hex/, fn ->
        Config.validate_at_boot!()
      end
    end
  end
end
