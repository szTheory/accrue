defmodule AccrueAdmin.Storybook.Pages.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Screens"
  def folder_index, do: 2
  def folder_open?, do: true

  def entry("subscription"), do: [name: "Subscription screen", index: 1]
  def entry(_), do: []
end
