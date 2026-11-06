defmodule AccrueAdmin.Storybook.Flows.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Flow"
  def folder_index, do: 5
  def folder_open?, do: true

  def entry(_), do: []
end
