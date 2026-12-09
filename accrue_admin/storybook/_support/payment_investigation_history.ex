defmodule AccrueAdmin.Storybook.PaymentInvestigationHistory do
  @moduledoc """
  Shared payment history for the browse and search steps of the refund walkthrough.

  The walkthrough shows recorded sample rows. Its fixture queries support search
  and date ranges and use the Admin table's cursor format.
  """

  @behaviour AccrueAdmin.Queries.Behaviour

  alias AccrueAdmin.OwnerScope
  alias AccrueAdmin.Queries.{Behaviour, Charges}
  alias AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios
  alias AccrueAdmin.Storybook.PaymentPageScenarios

  @impl true
  defdelegate decode_filter(params), to: Charges

  @impl true
  defdelegate encode_filter(filter), to: Charges

  def owner_scope do
    %OwnerScope{
      mode: :global,
      current_admin: %{id: "0968dc8e-ae9c-4295-860a-fd96113018fd", role: :admin},
      platform_admin?: true,
      admin_org_ids: []
    }
  end

  def status_summary(_opts) do
    rows = rows()
    %{total_count: length(rows), status_counts: Enum.frequencies_by(rows, & &1.status)}
  end

  @impl true
  def list(opts) do
    cursor = cursor_key(opts)
    limit = Behaviour.normalize_limit(opts)

    opts
    |> matching_rows()
    |> Enum.filter(&(is_nil(cursor) or sort_key(&1) < cursor))
    |> Enum.sort_by(&sort_key/1, :desc)
    |> Behaviour.paginate(limit, :inserted_at)
  end

  @impl true
  def count_newer_than(opts) do
    case cursor_key(opts) do
      nil -> 0
      cursor -> opts |> matching_rows() |> Enum.count(&(sort_key(&1) > cursor))
    end
  end

  def filter_preview_rows do
    Enum.map(rows(), fn row ->
      %{
        recorded_on: recorded_on(row),
        search_values: search_values(row)
      }
    end)
  end

  def count_matching(opts), do: opts |> matching_rows() |> Enum.count()

  defp matching_rows(opts) do
    filter = Keyword.get(opts, :filter, %{})
    term = String.downcase(filter[:q] || "")

    Enum.filter(rows(), fn row ->
      date = recorded_on(row)

      (is_nil(filter[:recorded_from]) or date >= filter.recorded_from) and
        (is_nil(filter[:recorded_through]) or date <= filter.recorded_through) and
        (term == "" or Enum.any?(search_values(row), &String.contains?(&1, term)))
    end)
  end

  defp search_values(row) do
    Enum.map(
      [row.customer_name, row.customer_email, row.processor_id, row.customer_id, row.id],
      &String.downcase/1
    )
  end

  defp recorded_on(row), do: row.inserted_at |> DateTime.to_date() |> Date.to_iso8601()

  defp cursor_key(opts) do
    case Behaviour.decode_cursor(opts) do
      {time, id} -> {DateTime.to_unix(time, :microsecond), id}
      nil -> nil
    end
  end

  defp sort_key(row), do: {DateTime.to_unix(row.inserted_at, :microsecond), row.id}

  defp rows do
    %{customer: customer} = AdminCatalogCustomerBillingScenarios.ordinary_investigation_fixture()

    riverside = [
      row(PaymentPageScenarios.payment_fixture(), customer),
      row(PaymentPageScenarios.previous_payment_fixture(), customer),
      renewal(customer, ~U[2026-11-28 14:12:07Z], 3),
      renewal(customer, ~U[2026-08-28 14:12:39Z], 3),
      renewal(customer, ~U[2026-07-28 14:12:16Z], 2)
    ]

    practices =
      AdminCatalogCustomerBillingScenarios.busy_customers()
      |> Enum.map(fn {practice, _has_payment_method?} ->
        Map.put(practice, :id, fixture_id(practice.processor_id))
      end)
      |> Enum.with_index()

    november =
      Enum.map(practices, fn {practice, index} ->
        recorded_at = DateTime.add(~U[2026-11-30 17:38:26Z], -index * 87, :minute)
        status = if index == 12, do: "failed", else: "succeeded"
        renewal(practice, recorded_at, 2 + rem(index * 7, 11), status)
      end)

    october =
      for {practice, index} <- Enum.take(practices, 8) do
        recorded_at = DateTime.add(~U[2026-10-30 17:38:26Z], -index * 87, :minute)
        renewal(practice, recorded_at, 2 + rem(index * 7, 11))
      end

    riverside ++ november ++ october
  end

  defp renewal(customer, time, seats, status \\ "succeeded") do
    key = "#{customer.processor_id}:#{DateTime.to_iso8601(time)}"

    reference =
      :crypto.hash(:sha256, key) |> Base.url_encode64(padding: false) |> binary_part(0, 18)

    row(
      %{
        id: fixture_id(key),
        processor_id: "ch_" <> reference,
        status: status,
        amount_cents: 3_160 * seats,
        currency: "usd",
        inserted_at: time
      },
      customer
    )
  end

  defp row(payment, customer) do
    payment
    |> Map.take([:id, :processor_id, :status, :amount_cents, :currency, :inserted_at])
    |> Map.merge(%{
      customer_id: customer.id,
      customer_name: customer.name,
      customer_email: customer.email
    })
  end

  defp fixture_id(key) do
    <<uuid::binary-size(16), _::binary>> = :crypto.hash(:sha256, key)
    Ecto.UUID.load!(uuid)
  end
end
