defmodule AccrueAdmin.Nav do
  @moduledoc false

  def items(mount_path, current_path) do
    org = org_slug(current_path)

    # Grouped by the operator's mental model, not by internal module. Activity stays
    # with the customer billing records it describes. Eyebrow sublabels dropped (Phase 169): they
    # added jargon without prediction value. Icons via AccrueAdmin.Components.Icon.
    [
      %{
        label: "Customers",
        href: nav_href(mount_path, "/customers", org),
        icon: :users,
        group: "Customer billing"
      },
      %{
        label: "Subscriptions",
        href: nav_href(mount_path, "/subscriptions", org),
        icon: :subscriptions,
        group: "Customer billing"
      },
      %{
        label: "Invoices",
        href: nav_href(mount_path, "/invoices", org),
        icon: :invoices,
        group: "Customer billing"
      },
      %{
        label: "Payments",
        href: nav_href(mount_path, "/payments", org),
        icon: :payments,
        group: "Customer billing"
      },
      %{
        label: "Recent activity",
        href: nav_href(mount_path, "", org),
        icon: :clock,
        group: "Customer billing",
        exact: true
      },
      %{
        label: "Payment recovery",
        href: nav_href(mount_path, "/analytics/recovery", org),
        icon: :recovery,
        group: "Recovery"
      },
      %{
        label: "Audit Events",
        href: nav_href(mount_path, "/events", org),
        icon: :events,
        group: "Audit"
      },
      %{
        label: "Webhooks",
        href: nav_href(mount_path, "/webhooks", org),
        icon: :webhooks,
        group: "Developer"
      },
      %{
        label: "Coupons",
        href: nav_href(mount_path, "/coupons", org),
        icon: :coupons,
        group: "Catalog"
      },
      %{
        label: "Promotion codes",
        href: nav_href(mount_path, "/promotion-codes", org),
        icon: :promotions,
        group: "Catalog"
      },
      %{
        label: "Connect",
        href: nav_href(mount_path, "/connect", org),
        icon: :connect,
        group: "Connect"
      }
    ]
  end

  defp org_slug(current_path) do
    current_path
    |> URI.parse()
    |> Map.get(:query)
    |> case do
      nil -> nil
      query -> query |> URI.decode_query() |> Map.get("org")
    end
  end

  defp nav_href(mount_path, suffix, slug) when is_binary(slug) and slug != "" do
    nav_path(mount_path, suffix) <> "?org=" <> URI.encode_www_form(slug)
  end

  defp nav_href(mount_path, suffix, _slug), do: nav_path(mount_path, suffix)

  defp nav_path(mount_path, suffix) do
    normalized_mount = AccrueAdmin.Assets.normalize_mount_path(mount_path)
    prefix = if normalized_mount == "/", do: "", else: normalized_mount
    path = prefix <> suffix

    if path == "", do: "/", else: path
  end
end
