if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.PreviewBrand do
    @moduledoc false

    @doc "Returns the Accrue brandbook profile used by synthetic Storybook screens."
    def brand do
      %{
        profile: :accrue,
        app_name: "Accrue",
        logo_url: nil,
        accent_hex: "#17392D",
        accent_contrast_hex: "#F3EEDF",
        profile_mark_light_path:
          AccrueAdmin.Assets.hashed_path(:profile_symbol_32_light, "/billing"),
        profile_mark_dark_path:
          AccrueAdmin.Assets.hashed_path(:profile_symbol_32_dark, "/billing"),
        profile_lockup_light_path:
          AccrueAdmin.Assets.hashed_path(:profile_lockup_light, "/billing"),
        profile_lockup_dark_path: AccrueAdmin.Assets.hashed_path(:profile_lockup_dark, "/billing")
      }
    end
  end
end
