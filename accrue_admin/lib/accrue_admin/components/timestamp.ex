defmodule AccrueAdmin.Components.Timestamp do
  @moduledoc "Renders an exact timestamp with a browser-local display."

  use Phoenix.Component

  attr(:value, :any, default: nil)
  attr(:id, :string, required: true)
  attr(:format, :atom, default: :datetime, values: [:datetime, :date])
  attr(:show_zone, :boolean, default: true)

  def timestamp(assigns) do
    case assigns.value do
      %DateTime{} = value ->
        utc = DateTime.shift_zone!(value, "Etc/UTC", Calendar.UTCOnlyTimeZoneDatabase)
        iso = DateTime.to_iso8601(utc)

        assigns =
          assigns
          |> assign(:iso, iso)
          |> assign(
            :utc_text,
            Calendar.strftime(utc, utc_format(assigns.format, assigns.show_zone))
          )

        ~H"""
        <span id={@id} class="ax-timestamp" data-time-display data-iso={@iso} data-time-format={@format} data-time-show-zone={if !@show_zone, do: "false"} phx-hook="TimeDisplay">
          <button
            id={@id <> "-copy"}
            type="button"
            class="ax-timestamp-copy"
            phx-hook="Clipboard"
            data-clipboard-text={@iso}
            data-clipboard-label="timestamp"
            title="UTC. Click to copy the exact UTC timestamp."
            aria-label={"Copy timestamp " <> @iso}
          ><time datetime={@iso}><%= @utc_text %></time></button>
          <span class="ax-timestamp-zone ax-visually-hidden" data-time-zone aria-live="polite">UTC</span>
          <span class="ax-visually-hidden" data-time-copy-status aria-live="polite"></span>
          <output class="ax-timestamp-copy-fallback" data-time-copy-fallback tabindex="0" hidden></output>
        </span>
        """

      _ ->
        ~H"""
        <span id={@id}>Time unavailable</span>
        """
    end
  end

  defp utc_format(:date, _show_zone), do: "%b %d, %Y"
  defp utc_format(:datetime, true), do: "%b %d, %Y %H:%M:%S UTC"
  defp utc_format(:datetime, false), do: "%b %d, %Y %H:%M:%S"
end
