defmodule AccrueAdmin.Storybook.CatalogNavigation do
  @moduledoc false

  alias AccrueAdmin.Nav
  alias PhoenixStorybook.FolderEntry

  def screens(folder) do
    entries = Map.new(folder.entries, &{&1.path, &1})

    primary =
      Nav.items("/", "/")
      |> Enum.with_index(1)
      |> Enum.map(fn {%{href: path, label: label}, index} ->
        entry = Map.fetch!(entries, "/pages/" <> screen_slug(path))

        case entry do
          %FolderEntry{} ->
            children =
              Enum.map(entry.entries, fn child ->
                %{child | index: if(Path.basename(child.path) == "overview", do: 1, else: 2)}
              end)

            %{entry | name: label, index: index, entries: children}

          _ ->
            %{entry | name: label, index: index}
        end
      end)

    other =
      Enum.reject(folder.entries, fn entry -> Enum.any?(primary, &(&1.path == entry.path)) end)

    %{
      folder
      | entries: primary ++ [group(folder, "All screen states", other, length(primary) + 1)]
    }
  end

  defp group(folder, label, entries, index) do
    slug = label |> String.downcase() |> String.replace(" ", "_")

    %FolderEntry{
      path: folder.path <> "/group-" <> slug,
      name: label,
      entries: entries,
      index: index
    }
  end

  defp screen_slug("/"), do: "recent_activity"
  defp screen_slug("/analytics/recovery"), do: "payment_recovery"
  defp screen_slug("/events"), do: "audit_events"
  defp screen_slug(path), do: path |> Path.basename() |> String.replace("-", "_")
end
