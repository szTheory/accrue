defmodule AccrueAdmin.Components.JsonViewer do
  @moduledoc """
  Shared escaped payload viewer with Tree and Raw tabs and a separate Copy action.
  """

  use Phoenix.Component

  attr(:id, :string, required: true)
  attr(:payload, :any, required: true)
  attr(:active_tab, :string, default: "tree")
  attr(:raw_only, :boolean, default: false)
  attr(:label, :string, default: "Payload")
  attr(:show_heading, :boolean, default: true)
  attr(:show_root, :boolean, default: true)
  attr(:copy_button_label, :string, default: "Copy payload")
  attr(:max_depth, :integer, default: 8)

  def json_viewer(assigns) do
    normalized = normalize_payload(assigns.payload)
    raw_json = Jason.encode_to_iodata!(normalized, pretty: true) |> IO.iodata_to_binary()

    assigns =
      assigns
      |> assign(:normalized_payload, normalized)
      |> assign(:raw_json, raw_json)
      |> assign(
        :active_tab,
        if(assigns.raw_only, do: "raw", else: normalize_tab(assigns.active_tab))
      )

    ~H"""
    <section
      id={@id}
      class={["ax-json-viewer", if(@raw_only, do: "ax-json-viewer-inline", else: "ax-card")]}
      aria-labelledby={@id <> "-title"}
      phx-hook={if !@raw_only, do: "JsonViewerTabs"}
    >
      <header class="ax-json-viewer-header">
        <div>
          <h3 id={@id <> "-title"} class={if(@show_heading, do: "ax-heading", else: "ax-visually-hidden")}><%= @label %></h3>
        </div>

        <nav :if={!@raw_only} class="ax-tabs" role="tablist" aria-label="Payload views" data-json-tabs>
          <button
            :for={tab <- ["tree", "raw"]}
            id={@id <> "-" <> tab <> "-tab"}
            type="button"
            role="tab"
            class={["ax-tab", @active_tab == tab && "ax-tab-active"]}
            aria-controls={@id <> "-" <> tab <> "-panel"}
            aria-selected={if(@active_tab == tab, do: "true", else: "false")}
            tabindex={if(@active_tab == tab, do: "0", else: "-1")}
            data-json-tab={tab}
          >
            <%= String.capitalize(tab) %>
          </button>
        </nav>

        <button
          id={@id <> "-copy"}
          type="button"
          class={["ax-button ax-button-secondary", @raw_only && "ax-button-sm"]}
          phx-hook="Clipboard"
          data-clipboard-text={@raw_json}
          data-clipboard-label={String.downcase(@label)}
          aria-label={"Copy " <> String.downcase(@label)}
        >
          <%= @copy_button_label %>
        </button>
      </header>

      <div
        :if={!@raw_only}
        id={@id <> "-tree-panel"}
        role="tabpanel"
        aria-labelledby={@id <> "-tree-tab"}
        tabindex="0"
        class="ax-json-tree"
        hidden={@active_tab != "tree"}
        data-json-panel="tree"
      >
        <ul class="ax-json-tree-root">
          <%= if @show_root || !expandable?(@normalized_payload, 0, @max_depth) do %>
            <.tree_node value={@normalized_payload} depth={0} max_depth={@max_depth} />
          <% else %>
            <.tree_node
              :for={child <- child_entries(@normalized_payload)}
              name={child.name}
              value={child.value}
              depth={1}
              max_depth={@max_depth}
            />
          <% end %>
        </ul>
      </div>

      <pre
        id={@id <> "-raw-panel"}
        role={if !@raw_only, do: "tabpanel"}
        aria-labelledby={if !@raw_only, do: @id <> "-raw-tab"}
        tabindex="0"
        class="ax-json-raw"
        hidden={@active_tab != "raw"}
        data-json-panel="raw"
      ><%= @raw_json %></pre>
    </section>
    """
  end

  attr(:value, :any, required: true)
  attr(:name, :string, default: nil)
  attr(:depth, :integer, default: 0)
  attr(:max_depth, :integer, default: 8)

  defp tree_node(assigns) do
    assigns =
      assigns
      |> assign(:expandable, expandable?(assigns.value, assigns.depth, assigns.max_depth))
      |> assign(:children, child_entries(assigns.value))
      |> assign(:summary, node_summary(assigns.value))
      |> assign(:name, normalize_name(assigns.name))

    ~H"""
    <li class="ax-json-node">
      <details :if={@expandable} class="ax-json-details" open={@depth < 1}>
        <summary>
          <span :if={@name} class="ax-json-key"><%= @name %></span>
          <span class="ax-json-summary"><%= @summary %></span>
        </summary>
        <ul class="ax-json-children">
          <.tree_node
            :for={child <- @children}
            name={child.name}
            value={child.value}
            depth={@depth + 1}
            max_depth={@max_depth}
          />
        </ul>
      </details>

      <div :if={!@expandable} class="ax-json-leaf">
        <span :if={@name} class="ax-json-key"><%= @name %></span>
        <span class="ax-json-value"><%= scalar_preview(@value) %></span>
      </div>
    </li>
    """
  end

  defp normalize_tab(tab) when tab in ["tree", "raw"], do: tab
  defp normalize_tab(_tab), do: "tree"

  defp normalize_name(nil), do: nil
  defp normalize_name(name) when is_binary(name), do: name
  defp normalize_name(name), do: to_string(name)

  defp expandable?(_value, depth, max_depth) when depth >= max_depth, do: false
  defp expandable?(value, _depth, _max_depth) when is_map(value), do: map_size(value) > 0
  defp expandable?(value, _depth, _max_depth) when is_list(value), do: value != []
  defp expandable?(_value, _depth, _max_depth), do: false

  defp child_entries(value) when is_map(value) do
    value
    |> Enum.sort_by(fn {key, _value} -> to_string(key) end)
    |> Enum.map(fn {key, child} -> %{name: to_string(key), value: child} end)
  end

  defp child_entries(value) when is_list(value) do
    value
    |> Enum.with_index()
    |> Enum.map(fn {child, index} -> %{name: "[#{index}]", value: child} end)
  end

  defp child_entries(_value), do: []

  defp node_summary(value) when is_map(value), do: "Object (#{map_size(value)} keys)"
  defp node_summary([_value]), do: "List (1 item)"
  defp node_summary(value) when is_list(value), do: "List (#{length(value)} items)"
  defp node_summary(value), do: scalar_preview(value)

  defp scalar_preview(nil), do: "null"
  defp scalar_preview(true), do: "true"
  defp scalar_preview(false), do: "false"
  defp scalar_preview(value) when is_binary(value), do: value
  defp scalar_preview(value) when is_atom(value), do: Atom.to_string(value)
  defp scalar_preview(%Decimal{} = value), do: Decimal.to_string(value)
  defp scalar_preview(value) when is_integer(value) or is_float(value), do: to_string(value)
  defp scalar_preview(value), do: inspect(value)

  defp normalize_payload(%DateTime{} = value), do: DateTime.to_iso8601(value)
  defp normalize_payload(%NaiveDateTime{} = value), do: NaiveDateTime.to_iso8601(value)
  defp normalize_payload(%Date{} = value), do: Date.to_iso8601(value)
  defp normalize_payload(%Time{} = value), do: Time.to_iso8601(value)
  defp normalize_payload(%Decimal{} = value), do: Decimal.to_string(value)

  defp normalize_payload(%mod{} = _value) do
    %{"__struct__" => inspect(mod)}
  end

  defp normalize_payload(value) when is_map(value) do
    Enum.into(value, %{}, fn {key, child} ->
      {to_string(key), normalize_payload(child)}
    end)
  end

  defp normalize_payload(value) when is_list(value), do: Enum.map(value, &normalize_payload/1)
  defp normalize_payload(value) when value in [nil, true, false], do: value
  defp normalize_payload(value) when is_atom(value), do: Atom.to_string(value)
  defp normalize_payload(value), do: value
end
