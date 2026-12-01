defmodule AccrueAdmin.Storybook.CatalogNavigation do
  @moduledoc false

  alias AccrueAdmin.Nav
  alias AccrueAdmin.Storybook.FlowStory
  alias PhoenixStorybook.FolderEntry

  def flows(folder) do
    by_path = Map.new(folder.entries, &{&1.path, &1})

    groups =
      FlowStory.groups()
      |> Enum.with_index(1)
      |> Enum.map(fn {{slug, label, _renderer, flows}, index} ->
        path = "/flows/" <> slug
        group = Map.fetch!(by_path, FlowStory.source_folder(slug))
        overview = Map.fetch!(by_path, path)
        children = Map.new(group.entries, &{&1.path, &1})

        stories =
          flows
          |> Enum.with_index(2)
          |> Enum.map(fn {{_slug, title, id}, position} ->
            child_path = FlowStory.path(id)
            story = Map.fetch!(children, FlowStory.source_path(child_path))
            %{story | name: title, index: position, path: child_path}
          end)

        %{
          group
          | path: path,
            name: label,
            index: index,
            entries: [%{overview | name: "Overview", index: 1} | stories]
        }
      end)

    group_paths =
      Enum.flat_map(FlowStory.groups(), fn {slug, _, _, _} ->
        ["/flows/" <> slug, FlowStory.source_folder(slug)]
      end)

    other = Enum.reject(folder.entries, &(&1.path in group_paths))

    %{folder | entries: groups ++ other}
  end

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
