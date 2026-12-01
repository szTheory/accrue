defmodule AccrueAdmin.Storybook.Components.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Primitives"
  def folder_index, do: 5
  def folder_open?, do: true

  def entry("component_registry"), do: [name: "Component coverage", index: 99]
  def entry(_), do: []
end
