defmodule AccrueAdmin.Storybook.Components.ComponentRegistry do
  @moduledoc """
  Aggregate Storybook coverage for every component family in ComponentRegistry.
  """

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.RegistryStory

  def variations, do: RegistryStory.component_variations()

  def coverage_rows do
    RegistryStory.component_variations()
    |> Enum.map(fn group ->
      %{
        family: group.family,
        dom_id: group.dom_id,
        entries: group.entries,
        applicable_states: group.applicable_states,
        na_states: Enum.map(group.na_states, & &1.state),
        variation_ids: Enum.map(group.variations, & &1.id)
      }
    end)
  end

  def render(assigns) do
    assigns = assign(assigns, :rows, coverage_rows())

    ~H"""
    <section class="psb psb:space-y-6 psb:text-slate-700 psb:dark:text-slate-300" data-storybook-component-registry>
      <p class="psb psb:max-w-xl psb:text-sm psb:leading-6">
        Check which component variants and states have Storybook coverage. Open a Primitive or Pattern from the sidebar to see it in use.
      </p>

      <details
        :for={row <- @rows}
        id={row.dom_id}
        class="psb psb:space-y-2"
        data-storybook-family={row.family}
      >
        <summary class="psb psb:cursor-pointer psb:font-semibold">
          {row.family |> String.replace("-", " ") |> String.capitalize()}
        </summary>

        <dl class="ax-description-list">
          <div>
            <dt>Variants</dt>
            <dd>
              <span
                :for={entry <- row.entries}
                class="ax-token"
                data-storybook-entry={"#{entry.family}/#{entry.variant}"}
              >
                {entry.variant}
              </span>
            </dd>
          </div>

          <div>
            <dt>Applicable states</dt>
            <dd>
              <span
                :for={state <- row.applicable_states}
                class="ax-token"
                data-storybook-state={state}
              >
                {state}
              </span>
            </dd>
          </div>

          <div>
            <dt>Not-applicable states</dt>
            <dd>
              <span :for={state <- row.na_states} class="ax-token" data-storybook-na-state={state}>
                {state}
              </span>
            </dd>
          </div>

          <div>
            <dt>Storybook variation IDs</dt>
            <dd>
              <code
                :for={variation_id <- row.variation_ids}
                class="ax-code"
                data-storybook-variation={to_string(variation_id)}
              >
                {to_string(variation_id)}
              </code>
            </dd>
          </div>
        </dl>
      </details>
    </section>
    """
  end
end
