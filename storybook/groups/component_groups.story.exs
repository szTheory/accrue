defmodule AccrueAdmin.Storybook.Groups.ComponentGroups do
  @moduledoc """
  Aggregate Storybook coverage for ComponentRegistry group contracts.
  """

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.RegistryStory

  def doc do
    "Dynamic registry coverage for component group contracts and representative proof markers."
  end

  def coverage_rows do
    RegistryStory.group_variations()
    |> Enum.map(fn group ->
      contract = group.contract

      %{
        slug: contract.slug,
        name: contract.name,
        dom_id: group.dom_id,
        proof_id: contract.proof_id,
        proof_selector: group.proof_selector,
        representative_marker: group.representative_marker,
        primary_components: contract.primary_components,
        required_states: contract.required_states,
        behavior_contracts: contract.behavior_contracts,
        hierarchy: contract.hierarchy,
        locators: contract.locators,
        phase191_handoff_tags: contract.phase191_handoff_tags
      }
    end)
  end

  def render(assigns) do
    assigns = assign(assigns, :rows, coverage_rows())

    ~H"""
    <section class="psb psb:space-y-3 psb:font-sans psb:text-slate-700 psb:dark:text-slate-300" data-storybook-component-groups>
      <details
        :for={row <- @rows}
        id={row.dom_id}
        class="psb psb:rounded psb:border psb:border-slate-300 psb:p-4 psb:text-sm psb:dark:border-slate-700"
        data-component-group={row.slug}
        data-storybook-group={row.slug}
      >
        <summary class="psb psb:cursor-pointer psb:font-semibold">
          <h2 class="psb psb:inline">{row.name}</h2>
        </summary>
        <dl class="psb psb:mt-4 psb:space-y-3">
          <div>
            <dt>Proof root</dt>
            <dd><code>{row.proof_id}</code></dd>
          </div>
          <div>
            <dt>Primary components</dt>
            <dd>{Enum.join(row.primary_components, ", ")}</dd>
          </div>

          <div>
            <dt>Required states</dt>
            <dd>
              <span :for={state <- row.required_states} class="psb psb:mr-2" data-group-state={state}>
                {state}
              </span>
            </dd>
          </div>

          <div>
            <dt>Behavior contracts</dt>
            <dd>
              <ul>
                <li :for={contract <- row.behavior_contracts}>{contract}</li>
              </ul>
            </dd>
          </div>

          <div>
            <dt>Hierarchy</dt>
            <dd>{Enum.join(row.hierarchy, " → ")}</dd>
          </div>

          <div>
            <dt>Proof selector</dt>
            <dd>
              <code data-storybook-proof-selector={row.proof_selector}>{row.proof_selector}</code>
            </dd>
          </div>
        </dl>
      </details>
    </section>
    """
  end
end
