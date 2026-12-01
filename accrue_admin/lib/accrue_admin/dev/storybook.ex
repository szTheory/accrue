if Mix.env() != :prod do
  defmodule AccrueAdmin.Dev.Storybook do
    @moduledoc false

    # D-17 spike C recorded decision: inert attribute chosen as background-suppression
    # mechanism over aria-hidden+focusguard. The `inert` attribute is the most correct
    # and lowest-overhead mechanism for suppressing background interaction when an overlay
    # is open. Browser floor (Chrome 102+, Firefox 112+, Safari 15.5+) is satisfied by
    # accrue_admin's target audience (SaaS operators on modern tooling). The
    # aria-hidden+focusguard fallback would require a JS polyfill and a more complex
    # focus-management contract. Phase 199 enforces inert usage across all overlay surfaces.

    use PhoenixStorybook,
      otp_app: :accrue_admin,
      title: "Accrue Admin",
      content_path: Path.expand("../../../../storybook", __DIR__),
      css_path: AccrueAdmin.Assets.hashed_path(:storybook_css, "/dev/storybook"),
      js_path: AccrueAdmin.Assets.hashed_path(:storybook_js, "/dev/storybook"),
      sandbox_class: "accrue-admin",
      color_mode: true,
      color_mode_sandbox_dark_class: "ax-theme-dark-shim"

    if PhoenixStorybook.enabled?() do
      @payment_sections ~w(payment_overview fee_breakdown refunds payment_activity payment_diagnostics payment_data)
      @registry_entries ~w(/components/component_registry /groups/component_groups)
      defoverridable content_tree: 0, flat_list: 0, load_story: 1, find_entry_by_path: 1

      def load_story("groups/payments/" <> slug) when slug in @payment_sections,
        do: super("sections/payment_detail/" <> slug)

      def load_story(path), do: super(path)

      def find_entry_by_path("/groups/payments/" <> slug) when slug in @payment_sections,
        do: super("/sections/payment_detail/" <> slug)

      def find_entry_by_path(path), do: super(path)

      def flat_list do
        Enum.reject(super(), fn entry ->
          entry.path in @registry_entries or entry.path == "/areas" or
            String.starts_with?(entry.path, "/areas/")
        end)
      end

      def content_tree do
        [root] = super()

        entries =
          root.entries
          |> Enum.reject(&(&1.path == "/areas"))
          |> Enum.map(fn
            %PhoenixStorybook.FolderEntry{path: path} = folder
            when path in ["/components", "/groups"] ->
              %{folder | entries: Enum.reject(folder.entries, &(&1.path in @registry_entries))}

            %PhoenixStorybook.FolderEntry{path: "/pages"} = folder ->
              AccrueAdmin.Storybook.CatalogNavigation.screens(folder)

            entry ->
              entry
          end)

        [%{root | entries: entries}]
      end
    end
  end
end
