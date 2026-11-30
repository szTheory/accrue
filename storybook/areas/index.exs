defmodule AccrueAdmin.Storybook.Areas.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Area"
  def folder_index, do: 3
  def folder_open?, do: true

  def entry("investigation"), do: [name: "Subscription investigation", index: 1]
  def entry("activity_development"), do: [name: "Recent activity and development"]
  def entry("audit_delivery"), do: [name: "Audit and delivery"]
  def entry(_), do: []
end
