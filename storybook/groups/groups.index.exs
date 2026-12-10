defmodule AccrueAdmin.Storybook.Groups.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Patterns"
  def folder_index, do: 4
  def folder_open?, do: true

  def entry("component_groups"), do: [name: "Pattern contracts", index: 1]
  def entry("detail_summary"), do: [name: "Detail summary", index: 2]
  def entry("identity_verification"), do: [name: "Identity verification", index: 3]
  def entry(_), do: []
end
