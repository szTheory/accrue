defmodule AccrueAdmin.Storybook.CatalogNavigation do
  @moduledoc false

  alias AccrueAdmin.Nav
  alias PhoenixStorybook.FolderEntry

  @area_groups [
    {"Customer billing", ~w(customer_billing billing_records investigation)},
    {"Recovery", ~w(recovery)},
    {"Audit and webhooks", ~w(audit_delivery)},
    {"Recent activity and developer tools", ~w(activity_development)},
    {"Catalog", ~w(commercial)},
    {"Connect", ~w(connected_accounts)}
  ]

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

  def areas(folder) do
    entries = Map.new(folder.entries, &{Path.basename(&1.path), &1})

    groups =
      Enum.with_index(@area_groups, 1)
      |> Enum.map(fn {{label, slugs}, index} ->
        children =
          slugs
          |> Enum.with_index(1)
          |> Enum.map(fn {slug, child_index} ->
            %{Map.fetch!(entries, slug) | index: child_index}
          end)

        case children do
          [entry] -> %{entry | index: index}
          children -> group(folder, label, children, index)
        end
      end)

    %{folder | entries: groups}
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
