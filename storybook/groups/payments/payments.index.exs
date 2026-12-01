defmodule AccrueAdmin.Storybook.Groups.Payments.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Payments"
  def folder_open?, do: true

  def entry("refund_review"), do: [name: "Refund review", index: 1]
  def entry("refund_outcome"), do: [name: "Refund outcome", index: 2]
  def entry("payment_views"), do: [name: "Payment views", index: 3]
  def entry("active_filters"), do: [name: "Active payment filters", index: 4]
  def entry(_), do: []
end
