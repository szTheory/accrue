defmodule AccrueAdmin.Storybook.Groups.Payments.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Payments"
  def folder_open?, do: true

  def entry("payment_overview"), do: [name: "Payment overview", index: 1]
  def entry("fee_breakdown"), do: [name: "Fee breakdown", index: 2]
  def entry("refunds"), do: [name: "Refunds", index: 3]
  def entry("refund_review"), do: [name: "Refund review", index: 4]
  def entry("refund_outcome"), do: [name: "Refund outcome", index: 5]
  def entry("payment_activity"), do: [name: "Payment activity", index: 6]
  def entry("payment_diagnostics"), do: [name: "Payment diagnostics", index: 7]
  def entry("payment_data"), do: [name: "Payment data (JSON)", index: 8]
  def entry("payment_views"), do: [name: "Payment views", index: 9]
  def entry("active_filters"), do: [name: "Active payment filters", index: 10]
  def entry(_), do: []
end
