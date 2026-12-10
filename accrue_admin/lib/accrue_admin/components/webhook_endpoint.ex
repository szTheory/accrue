defmodule AccrueAdmin.Components.WebhookEndpoint do
  @moduledoc false
  use Phoenix.Component

  alias AccrueAdmin.Copy

  attr(:webhook, :map, required: true)

  def endpoint(assigns) do
    ~H"""
    <span class="ax-webhook-endpoint">
      <span><%= Copy.webhook_endpoint_label(@webhook.endpoint, @webhook.processor) %></span>
      <span :if={@webhook.livemode != true} class="ax-badge">
        <%= if @webhook.livemode == false, do: "Test", else: "Unknown mode" %>
      </span>
    </span>
    """
  end
end
