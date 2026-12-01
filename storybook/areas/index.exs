defmodule AccrueAdmin.Storybook.Areas.Index do
  @moduledoc false
  use PhoenixStorybook.Index

  def folder_name, do: "Billing domains"
  def folder_index, do: 3
  def folder_open?, do: true

  def entry("overview"), do: [name: "Browse billing domains", index: 1]
  def entry("customer_billing"), do: [name: "Customers and subscriptions", index: 2]
  def entry("investigation"), do: [name: "Subscription investigation", index: 3]
  def entry("billing_records"), do: [name: "Invoices and payments", index: 4]
  def entry("activity_development"), do: [name: "Activity and developer tools", index: 5]
  def entry("recovery"), do: [name: "Payment recovery", index: 6]
  def entry("audit_delivery"), do: [name: "Audit events and webhooks", index: 7]
  def entry("commercial"), do: [name: "Coupons and promotion codes", index: 8]
  def entry("connected_accounts"), do: [name: "Connected accounts", index: 9]
  def entry(_), do: []
end
