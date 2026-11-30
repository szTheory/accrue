defmodule AccrueAdmin.Storybook.Areas.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Area"
  def folder_index, do: 3
  def folder_open?, do: true

  def entry("customer_billing"), do: [name: "Customers and subscriptions"]
  def entry("investigation"), do: [name: "Subscription investigation"]
  def entry("billing_records"), do: [name: "Invoices and payments"]
  def entry("activity_development"), do: [name: "Activity and developer tools"]
  def entry("recovery"), do: [name: "Payment recovery"]
  def entry("audit_delivery"), do: [name: "Audit events and webhooks"]
  def entry("commercial"), do: [name: "Coupons and promotion codes"]
  def entry("connected_accounts"), do: [name: "Connected accounts"]
  def entry(_), do: []
end
