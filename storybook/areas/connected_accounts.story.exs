defmodule AccrueAdmin.Storybook.Areas.ConnectedAccounts do
  @moduledoc "Source-linked map of connected-account operations surfaces and flows."

  use PhoenixStorybook.Story, :page

  alias AccrueAdmin.Storybook.AdminCatalogStory

  import AdminCatalogStory, only: [area_link: 3]
  alias PhoenixStorybook.Stories.Variation

  def function, do: &__MODULE__.render/1

  def variations,
    do: [%Variation{id: :connected_accounts, description: "Connected-account catalog map"}]

  def coverage_rows, do: AdminCatalogStory.coverage_rows("area.connected-accounts")

  def render(assigns) do
    assigns =
      Phoenix.Component.assign(assigns, :groups, [
        {"Screens",
         [
           area_link(
             "screen.connected-account.collection",
             "Connected accounts",
             "collection_default"
           ),
           area_link(
             "screen.connected-account.detail",
             "Connected account detail",
             "detail_default"
           )
         ]},
        {"Flows",
         [
           area_link(
             "flow.connected-account-investigation",
             "Check a connected account",
             "connected_account_investigation"
           )
         ]}
      ])

    ~H"""
    <AdminCatalogStory.area_index
      entry_id="area.connected-accounts"
      intro="Check a connected account’s requirements, capabilities, and fee settings."
      groups={@groups}
    />
    """
  end
end
