defmodule AccrueAdmin.E2E.BrandProfileTest do
  use ExUnit.Case, async: false

  alias AccrueAdmin.E2E.Server

  @profile_env "ACCRUE_ADMIN_E2E_BRAND_PROFILE"
  @phase252_envs ~w(
    PHASE252_E2E_NONCE
    PHASE252_E2E_DATABASE
    PHASE252_E2E_ROLE
    PHASE252_E2E_ADDRESS
    PHASE252_E2E_PGHOST
    PHASE252_E2E_PORT
    PHASE252_E2E_PARTITION
    PHASE252_E2E_LANE
    PHASE252_E2E_PARENT_PID
  )

  @app_envs [
    {:accrue, :env},
    {:accrue, :auth_adapter},
    {:accrue, :repo},
    {:accrue, :processor},
    {:accrue, :branding},
    {:accrue, :admin_branding},
    {:accrue_admin, :cursor_secret},
    {:accrue_admin, AccrueAdmin.TestEndpoint}
  ]

  setup do
    saved_env = Map.new([@profile_env | @phase252_envs], &{&1, System.get_env(&1)})

    saved_app_env =
      Map.new(@app_envs, fn {app, key} ->
        {{app, key}, Application.fetch_env(app, key)}
      end)

    Enum.each([@profile_env | @phase252_envs], &System.delete_env/1)

    # Force the server's existing identity check to fail before migration or startup.
    System.put_env("PHASE252_E2E_NONCE", "partial-identity")

    on_exit(fn ->
      Enum.each(saved_env, fn
        {key, nil} -> System.delete_env(key)
        {key, value} -> System.put_env(key, value)
      end)

      Enum.each(saved_app_env, fn
        {{app, key}, :error} -> Application.delete_env(app, key)
        {{app, key}, {:ok, value}} -> Application.put_env(app, key, value)
      end)
    end)

    :ok
  end

  test "rejects an unsupported profile before starting the E2E endpoint" do
    System.put_env(@profile_env, "unknown-profile")

    error = assert_raise Mix.Error, fn -> Server.start!() end

    assert Exception.message(error) =~ @profile_env
    assert Exception.message(error) =~ "accrue"
  end

  test "an absent profile preserves the existing E2E branding" do
    error = assert_raise Mix.Error, ~r/Phase 252 E2E identity is incomplete/, fn -> Server.start!() end

    assert Exception.message(error) =~ "endpoint startup"

    brand = Accrue.Config.admin_branding()
    assert brand[:app_name] == "Accrue Ops"
    assert brand[:logo_url] == "https://example.test/logo.svg"
    assert brand[:accent_color] == "#5D79F6"
    refute Keyword.has_key?(Application.get_env(:accrue, :admin_branding), :profile)
  end

  test "empty profile selection preserves the existing E2E branding" do
    System.put_env(@profile_env, "")

    assert Server.brand_profile_from_env!() == nil
  end

  test "the accrue profile selector resolves to the supported profile" do
    System.put_env(@profile_env, "accrue")

    assert Server.brand_profile_from_env!() == :accrue
  end

  test "the selected profile is applied before existing startup guards run" do
    System.put_env(@profile_env, "accrue")

    assert_raise Mix.Error, ~r/Phase 252 E2E identity is incomplete/, fn -> Server.start!() end

    assert Accrue.Config.admin_branding(:profile) == :accrue
  end
end
