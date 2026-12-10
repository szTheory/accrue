defmodule AccrueAdmin.Components.StepUpAuthModal do
  @moduledoc """
  Shared modal rendered when a destructive admin action requires fresh auth.

  Uses the package-local FocusTrap hook for focus containment and dismissal.
  """

  use Phoenix.Component

  alias AccrueAdmin.Components.Overlay
  alias AccrueAdmin.Copy

  attr(:pending, :boolean, required: true)
  attr(:challenge, :map, default: nil)
  attr(:error, :string, default: nil)
  attr(:return_focus, :string, default: nil)
  attr(:title, :string, default: nil)
  attr(:preview, :map, default: nil)
  slot(:context)

  def step_up_auth_modal(assigns) do
    assigns =
      assign(
        assigns,
        challenge_message: challenge_message(assigns.challenge),
        input_name: input_name(assigns.challenge),
        input_label: input_label(assigns.challenge)
      )

    ~H"""
    <Overlay.overlay
      id="accrue-admin-step-up-dialog"
      open={@pending}
      preview_fragment={@preview && @preview.fragment}
      preview_return={@preview && @preview.return_to}
      preview_staged={not is_nil(@preview) and Map.get(@preview, :staged?, true)}
      class={if @preview, do: "ax-storybook-step-up"}
      presentation={:modal}
      title={@title || Copy.step_up_title()}
      title_id="step-up-title"
      subtitle={@challenge_message}
      description_id="step-up-description"
      close_label=""
      close_event="step_up_dismiss"
      initial_focus="#step-up-code"
      focus_return_to={@return_focus}
      component_group="modal-confirm"
    >
      <%= render_slot(@context) %>
      <form
        phx-submit={unless @preview, do: "step_up_submit"}
        method={if @preview, do: "dialog"}
        data-preview-next={@preview && @preview.next}
        data-preview-verification-code={@preview && Map.get(@preview, :code)}
        data-preview-verification-error={@preview && Copy.step_up_error(denial_reason(@challenge))}
        data-preview-initial-error={@preview && (@error || "")}
        class="ax-step-up-modal-form"
      >
        <div :if={@input_name} class="ax-field">
          <label class="ax-label" for="step-up-code"><%= @input_label %></label>
          <input
            id="step-up-code"
            class="ax-input"
            type={input_type(@challenge)}
            name={@input_name}
            value=""
            required={not is_nil(@preview)}
            inputmode={if match?(%{kind: :totp}, @challenge), do: "numeric"}
            autocomplete={if @preview, do: "off", else: autocomplete(@challenge)}
            aria-invalid={if @error, do: "true", else: "false"}
            aria-describedby={step_up_input_describedby(@error)}
            data-focus-trap-initial
          />
        </div>
        <p :if={@error || @preview} id="step-up-error" class="ax-body ax-step-up-field-error" data-role="step-up-error" role="alert" hidden={is_nil(@error)}>
          <%= @error %>
        </p>

        <div class="ax-step-up-modal-actions">
          <button type="button" phx-click={unless @preview, do: "step_up_dismiss"} data-storybook-dialog-close={not is_nil(@preview)} class="ax-button ax-button-ghost" data-role="step-up-cancel">
            <%= Copy.step_up_cancel_label() %>
          </button>

          <button
            type="submit"
            class="ax-button ax-button-primary"
            data-role="step-up-submit"
            phx-disable-with={unless @preview, do: "Processing action…"}
          ><%= Copy.step_up_submit_label() %></button>
        </div>
      </form>
    </Overlay.overlay>
    """
  end

  defp input_name(%{kind: kind}) when kind in [:password, :totp], do: "code"
  defp input_name(%{kind: :webauthn}), do: "assertion"
  defp input_name(_), do: nil

  defp input_type(%{kind: :password}), do: "password"
  defp input_type(_), do: "text"

  defp input_label(%{kind: :password}), do: "Password"
  defp input_label(%{kind: :webauthn}), do: "Security key assertion"
  defp input_label(_), do: "Verification code"

  defp challenge_message(%{message: message}) when is_binary(message), do: message
  defp challenge_message(%{kind: :totp}), do: Copy.step_up_code_prompt()
  defp challenge_message(%{kind: :password}), do: Copy.step_up_password_prompt()
  defp challenge_message(_), do: Copy.step_up_default_challenge_message()

  defp autocomplete(%{kind: :totp}), do: "one-time-code"
  defp autocomplete(%{kind: :password}), do: "current-password"
  defp autocomplete(_), do: nil

  defp denial_reason(%{kind: :password}), do: :invalid_password
  defp denial_reason(%{kind: :webauthn}), do: :invalid_assertion
  defp denial_reason(_), do: :invalid_code

  defp step_up_input_describedby(nil), do: "step-up-description"
  defp step_up_input_describedby(""), do: "step-up-description"
  defp step_up_input_describedby(_error), do: "step-up-description step-up-error"
end
