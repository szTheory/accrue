defmodule AccrueAdmin.Storybook.Areas.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Area"
  def folder_index, do: 3
  def folder_open?, do: true

  def entry("investigation"), do: [name: "Subscription investigation", index: 1]
  def entry(_), do: []
end
