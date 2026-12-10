defmodule AccrueAdmin.Storybook.Groups.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Patterns"
  def folder_index, do: 4
  def folder_open?, do: true

  def entry("component_groups"), do: [name: "Pattern contracts", index: 1]
  def entry("active_organization"), do: [name: "Active organization"]
  def entry("sidebar"), do: [name: "Sidebar"]
  def entry("subscription_detail"), do: [name: "Subscription detail"]
  def entry("audit_event_filters"), do: [name: "Audit event filters"]
  def entry(_), do: []
end
