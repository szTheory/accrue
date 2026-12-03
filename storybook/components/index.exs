defmodule AccrueAdmin.Storybook.Components.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Primitives"
  def folder_index, do: 5
  def folder_open?, do: true

  def entry("component_registry"), do: [name: "Component coverage", index: 99]
  def entry("breadcrumbs"), do: [name: "Breadcrumbs"]
  def entry("disclosure"), do: [name: "Disclosure"]
  def entry("id_badge"), do: [name: "Copyable ID"]
  def entry("filter_field"), do: [name: "Filter field"]
  def entry("filter_chip"), do: [name: "Filter chip"]
  def entry("notice"), do: [name: "Notice"]
  def entry(_), do: []
end
