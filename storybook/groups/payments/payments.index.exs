defmodule AccrueAdmin.Storybook.Groups.Payments.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Payments"
  def folder_open?, do: true

  def entry("refund_request"), do: [name: "Refund request", index: 0]
  def entry("refund_outcome"), do: [name: "Refund outcome", index: 2]
  def entry("active_filters"), do: [name: "Active payment filters", index: 4]
  def entry(_), do: []
end
