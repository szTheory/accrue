defmodule AccrueAdmin.Storybook.Areas.Overview do
  @moduledoc false
  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Dev.Storybook
  alias PhoenixStorybook.StoryEntry

  def render(assigns) do
    domains =
      for %StoryEntry{path: "/areas/" <> slug} = entry <- Storybook.flat_list(),
          slug != "overview" do
        %{slug: slug, name: entry.name, index: entry.index}
      end

    assigns = assign(assigns, :domains, Enum.sort_by(domains, &{&1.index, &1.name}))

    ~H"""
    <nav aria-label="Billing domains" class="psb psb:space-y-4 psb:text-slate-700 psb:dark:text-slate-300">
      <p class="psb psb:text-sm">Find the screens and workflows for each billing domain.</p>
      <ul role="list" class="psb psb:space-y-2 psb:text-sm psb:leading-6">
        <li :for={domain <- @domains}>
          <a class="psb psb:font-medium psb:text-indigo-600 psb:dark:text-sky-400 psb:hover:underline" href={domain.slug}>
            {domain.name}
          </a>
        </li>
      </ul>
    </nav>
    """
  end
end
