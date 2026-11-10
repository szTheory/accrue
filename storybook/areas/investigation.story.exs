defmodule AccrueAdmin.Storybook.Areas.Investigation do
  @moduledoc """
  Subscription investigation area entry linked to its existing production-backed screen.
  """

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory

  def doc do
    "Source-linked subscription investigation job, ownership context, and screen path."
  end

  def navigation do
    [{:subscription_detail, "Subscription detail"}]
  end

  def render(assigns) do
    assigns =
      Phoenix.Component.assign(assigns,
        catalog: AccrueAdmin.Dev.AdminCatalog.entry!("area.subscription-investigation"),
        screen: AccrueAdmin.Dev.AdminCatalog.entry!("screen.subscription.detail"),
        audit_ref:
          AccrueAdmin.Dev.AdminCatalog.entry!("screen.subscription.detail").audit_refs
          |> List.first()
      )

    ~H"""
    <section
      id="subscription-investigation"
      class="ax-stack-lg"
      data-catalog-entry="area.subscription-investigation"
      data-catalog-state="catalog"
      data-catalog-tier="Area"
    >
      <header class="ax-stack-sm">
        <p class="ax-eyebrow">{@catalog.audience}</p>
        <h1 class="ax-heading-xl">Subscription investigation</h1>
        <p class="ax-body">{@catalog.job}</p>
      </header>
      <article class="ax-card ax-stack-sm">
        <h2 class="ax-heading-md">Job path</h2>
        <p>Review the subscription state and owner scope, then choose a supported next step.</p>
        <a href={AdminCatalogStory.area_child_href(@screen)} data-catalog-child={@screen.id}>
          Inspect the production-backed subscription screen
        </a>
        <a href="#subscription-investigation-audit" data-catalog-audit-ref={@audit_ref}>
          Read the evidence-bounded audit
        </a>
      </article>
      <section id="subscription-investigation-audit" class="ax-card" aria-label="Audit reference">
        <h2 class="ax-heading-md">Subscription audit</h2>
        <code>{@audit_ref}</code>
      </section>
      <p class="ax-body-sm">
        Static scenario facts do not establish mounted authorization, action dispatch, persistence, or provider completion.
      </p>
    </section>
    """
  end
end
