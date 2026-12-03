defmodule AccrueAdmin.Storybook.Groups.IdentityVerification do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Components.{Button, FlashGroup, StepUpAuthModal}
  alias AccrueAdmin.Copy
  alias AccrueAdmin.Storybook.PreviewSurface

  @states [
    {:authenticator, "Authenticator code", :totp, nil},
    {:incorrect_code, "Incorrect code", :totp, :invalid_code},
    {:expired_code, "Expired code", :totp, :expired_code},
    {:password, "Password", :password, nil},
    {:incorrect_password, "Incorrect password", :password, :invalid_password},
    {:security_key, "Security key error", :webauthn, :invalid_assertion}
  ]

  def doc do
    "Verify identity before replaying a webhook. Use 041872 for the authenticator examples or Riverside-Desk-784 for password. The security key example shows a host verification failure."
  end

  def function, do: &__MODULE__.render/1
  def navigation, do: Enum.map(@states, fn {id, title, _, _} -> {id, title, nil} end)

  def render(assigns) do
    {state, _, kind, error} =
      Enum.find(@states, hd(@states), fn {id, _, _, _} ->
        to_string(id) == to_string(assigns[:tab])
      end)

    assigns =
      assign(assigns,
        state: state,
        challenge: %{kind: kind},
        error: if(error, do: Copy.step_up_error(error)),
        notice: Copy.webhook_replay_queued_notice(),
        preview: %{
          fragment: "#verify-webhook-replay",
          return_to: nil,
          next: "#replay-queued",
          staged?: false,
          code: verification_code(kind)
        }
      )

    ~H"""
    <PreviewSurface.preview_surface
      data-storybook-dialog-viewport
      data-storybook-dialog-open-on-entry={@state}
      data-admin-profile="accrue"
    >
      <Button.button href={@preview.fragment} data-ax-primary-action aria-haspopup="dialog">
        Replay webhook
      </Button.button>
      <StepUpAuthModal.step_up_auth_modal pending={true} challenge={@challenge} error={@error} preview={@preview} />
      <div id="replay-queued" tabindex="-1" data-storybook-verification-outcome>
        <FlashGroup.notice kind={@notice.kind} title={@notice.title} message={@notice.message} />
      </div>
    </PreviewSurface.preview_surface>
    """
  end

  defp verification_code(:totp), do: "041872"
  defp verification_code(:password), do: "Riverside-Desk-784"
  defp verification_code(:webauthn), do: nil
end
