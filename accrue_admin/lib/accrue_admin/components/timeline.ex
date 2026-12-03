defmodule AccrueAdmin.Components.Timeline do
  @moduledoc """
  Shared vertical timeline for billing events and webhook attempt history.
  """

  use Phoenix.Component

  alias AccrueAdmin.Components.EventIcon
  alias AccrueAdmin.Components.Icon
  alias AccrueAdmin.Components.IdBadge
  alias AccrueAdmin.Components.StatusBadge
  alias AccrueAdmin.Components.Timestamp
  alias AccrueAdmin.Copy

  attr(:items, :list, required: true)
  attr(:label, :string, default: "Timeline")
  attr(:empty_label, :string, default: "No events yet")
  attr(:class, :string, default: nil)
  attr(:variant, :atom, values: [:default, :activity, :compact], default: :default)
  attr(:id_suffix, :string, default: "")
  attr(:show_zone, :boolean, default: true)
  slot(:details)

  def timeline(assigns) do
    ~H"""
    <section class={["ax-timeline", @class, @variant == :activity && "ax-dashboard-activity", @variant == :compact && "ax-timeline-compact"]} aria-label={@label}>
      <ol :if={@items != []} class="ax-timeline-list">
        <li :for={item <- @items} class={["ax-timeline-item", Map.has_key?(item, :event_type) && "ax-timeline-item-with-icon"]}>
          <span :if={Map.has_key?(item, :event_type)} class="ax-timeline-marker" aria-hidden="true">
            <EventIcon.event_icon type={item.event_type} size="lg" />
          </span>
          <span :if={!Map.has_key?(item, :event_type)} class={["ax-timeline-dot", "ax-timeline-dot-" <> tone(item)]} aria-hidden="true"></span>

          <div class={["ax-timeline-card", Map.get(item, :subject_id) && "ax-timeline-record"]}>
            <div class="ax-timeline-header">
              <div>
                <div class="ax-timeline-heading">
                  <p class={if(@variant == :activity, do: "ax-activity-event", else: "ax-label")}>
                    <a
                      :if={title_link?(item)}
                      class="ax-link ax-timeline-title-link"
                      href={item.href}
                      aria-label={"Open #{Map.get(item, :title, "billing")} event #{Map.get(item, :id, "")}"}
                    ><%= Map.get(item, :title, "Event") %></a>
                    <span :if={!title_link?(item)}><%= Map.get(item, :title, "Event") %></span>
                    <span :if={@variant == :activity && Map.get(item, :subject_reference)} class="ax-activity-subject">
                      <%= item.subject_reference %>
                    </span>
                  </p>
                  <p :if={@variant == :compact && Map.get(item, :body)} class="ax-body"><%= item.body %></p>
                </div>
                <Timestamp.timestamp
                  :if={match?(%DateTime{}, Map.get(item, :at))}
                  value={Map.get(item, :at)}
                  id={item_id("timestamp", item, @id_suffix)}
                  show_zone={@show_zone}
                />
                <time
                  :if={Map.get(item, :at) && not match?(%DateTime{}, Map.get(item, :at))}
                  class="ax-timeline-time"
                  datetime={Map.get(item, :datetime)}
                ><%= Map.get(item, :at) %></time>
              </div>
              <StatusBadge.status_badge :if={Map.get(item, :status)} status={Map.get(item, :status)} tone={tone(item)} />
            </div>

            <details :if={@variant == :activity && event_facts?(item)} class="ax-activity-record-details">
              <summary>Record details <Icon.icon name={:chevron_down} size="sm" /></summary>
              <.event_facts item={item} id_suffix={@id_suffix} />
            </details>
            <.event_facts :if={@variant == :default && event_facts?(item)} item={item} id_suffix={@id_suffix} />
            <p :if={@variant != :compact && Map.get(item, :body)} class="ax-body"><%= Map.get(item, :body) %></p>

            <details :if={Map.get(item, :details)} class="ax-timeline-details" open={Map.get(item, :expanded, false)}>
              <summary><%= Map.get(item, :details_label, "Inspect details") %></summary>
              <%= if @details == [] do %>
                <pre><%= Map.get(item, :details) %></pre>
              <% else %>
                <%= render_slot(@details, item) %>
              <% end %>
            </details>

            <div :if={Map.get(item, :meta)} class="ax-timeline-meta"><%= Map.get(item, :meta) %></div>

            <a :if={Map.get(item, :href) && !title_link?(item)} class="ax-timeline-link" href={Map.get(item, :href)}>
              <%= Map.get(item, :href_label, "Open details") %>
            </a>
          </div>
        </li>
      </ol>

      <p :if={@items == []} class="ax-body ax-timeline-empty"><%= @empty_label %></p>
    </section>
    """
  end

  defp event_facts(assigns) do
    ~H"""
    <dl class="ax-timeline-facts" aria-label="Event metadata">
      <div :if={Map.get(@item, :subject_id)} class="ax-timeline-fact">
        <dt class="ax-timeline-fact-label"><%= subject_label(@item) %></dt>
        <dd class="ax-timeline-fact-value">
          <IdBadge.id_badge
            id={item_id("subject", @item, @id_suffix)}
            variant="plain"
            id_value={to_string(@item.subject_id)}
            copy_label={String.downcase(Map.get(@item, :subject_type) || "record") <> " ID"}
            label={"Copy #{Map.get(@item, :subject_type) || "record"} ID #{@item.subject_id}"}
          />
        </dd>
      </div>
      <div :if={actor_visible?(@item)} class="ax-timeline-fact">
        <dt class="ax-timeline-fact-label">Actor</dt>
        <dd class="ax-timeline-fact-value">
          <%= actor_label(@item) %>
          <IdBadge.id_badge :if={Map.get(@item, :actor_id)} id={item_id("actor", @item, @id_suffix)} id_value={to_string(@item.actor_id)} label="Copy actor ID" copy_label="actor ID" variant="plain" />
        </dd>
      </div>
    </dl>
    """
  end

  defp title_link?(item), do: Map.has_key?(item, :event_type) && is_binary(Map.get(item, :href))

  defp subject_label(item), do: (Map.get(item, :subject_type) || "Record") <> " ID"

  defp actor_visible?(item) do
    Map.has_key?(item, :event_type) || Map.has_key?(item, :actor) || Map.has_key?(item, :actor_id)
  end

  defp actor_label(%{event_type: _} = item),
    do: Copy.billing_event_actor_label(Map.get(item, :actor))

  defp actor_label(item) do
    case Map.get(item, :actor) do
      actor when is_binary(actor) ->
        actor = String.trim(actor)

        cond do
          actor == "" -> "Unknown actor"
          String.downcase(actor) == "unknown" -> "Unknown actor"
          String.downcase(actor) == "system" -> "System"
          true -> actor
        end

      _ ->
        "Unknown actor"
    end
  end

  defp event_facts?(item), do: Map.get(item, :subject_id) || actor_visible?(item)

  defp tone(item) do
    case Map.get(item, :tone) || Map.get(item, :status) do
      value when value in ["moss", "cobalt", "amber", "slate", "ink"] -> value
      value when value in [:moss, :cobalt, :amber, :slate, :ink] -> Atom.to_string(value)
      value when value in [:success, :succeeded, :paid, :active] -> "moss"
      value when value in [:info, :processing, :queued, :retrying] -> "cobalt"
      value when value in [:warning, :past_due, :failed_retry, :grace_period, :dlq] -> "amber"
      value when value in [:neutral, :void, :canceled] -> "slate"
      _ -> "ink"
    end
  end

  defp item_id(kind, item, suffix),
    do: "timeline-#{kind}-#{Map.get(item, :id, :erlang.phash2(item))}#{suffix}"
end
