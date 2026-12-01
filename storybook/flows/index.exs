defmodule AccrueAdmin.Storybook.Flows.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Flows"
  def folder_index, do: 1
  def folder_open?, do: true

  def entry("activity_development"), do: [name: "Recent activity"]
  def entry(_), do: []
end
