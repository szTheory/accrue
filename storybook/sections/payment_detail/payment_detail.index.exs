defmodule AccrueAdmin.Storybook.Sections.PaymentDetail.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Payment detail"
  def folder_open?, do: true

  def entry("payment_overview"), do: [name: "Payment overview", index: 1]
  def entry("fee_breakdown"), do: [name: "Fee breakdown", index: 2]
  def entry("refunds"), do: [name: "Refunds", index: 3]
  def entry("payment_activity"), do: [name: "Payment activity", index: 4]
  def entry("payment_diagnostics"), do: [name: "Payment diagnostics", index: 5]
  def entry("payment_data"), do: [name: "Payment data (JSON)", index: 6]
  def entry(_), do: []
end
