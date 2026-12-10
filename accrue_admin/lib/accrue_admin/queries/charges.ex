defmodule AccrueAdmin.Queries.Charges do
  @moduledoc """
  Cursor-paginated charge queries for admin UI surfaces.
  """

  @behaviour AccrueAdmin.Queries.Behaviour

  import Ecto.Query

  alias Accrue.Billing.{Charge, Customer}
  alias Accrue.Repo
  alias AccrueAdmin.OwnerScope
  alias AccrueAdmin.Queries.Behaviour

  @time_field :inserted_at

  @impl true
  def list(opts \\ []) do
    limit = Behaviour.normalize_limit(opts)
    cursor = Behaviour.decode_cursor(opts)

    opts
    |> filtered_charges()
    |> Behaviour.apply_cursor(@time_field, cursor)
    |> order_by([charge, _customer], desc: charge.inserted_at, desc: charge.id)
    |> limit(^Enum.max([limit + 1, 2]))
    |> select([charge, customer], %{
      id: charge.id,
      customer_id: charge.customer_id,
      customer_name: customer.name,
      customer_email: customer.email,
      owner_type: customer.owner_type,
      owner_id: customer.owner_id,
      subscription_id: charge.subscription_id,
      payment_method_id: charge.payment_method_id,
      processor_id: charge.processor_id,
      status: charge.status,
      currency: charge.currency,
      amount_cents: charge.amount_cents,
      stripe_fee_amount_minor: charge.stripe_fee_amount_minor,
      stripe_fee_currency: charge.stripe_fee_currency,
      fees_settled_at: charge.fees_settled_at,
      inserted_at: charge.inserted_at
    })
    |> Repo.all()
    |> Behaviour.paginate(limit, @time_field)
  end

  @impl true
  def count_newer_than(opts \\ []) do
    cursor = Behaviour.decode_cursor(opts)

    opts
    |> filtered_charges()
    |> Behaviour.count_newer(@time_field, cursor)
    |> Repo.aggregate(:count)
  end

  @doc "Counts payments by recorded status within the given scope."
  def status_summary(opts) do
    status_counts =
      opts
      |> filtered_charges()
      |> group_by([charge, _customer], charge.status)
      |> select([charge, _customer], {charge.status, count(charge.id)})
      |> Repo.all()
      |> Map.new()

    %{status_counts: status_counts, total_count: status_counts |> Map.values() |> Enum.sum()}
  end

  defp filtered_charges(opts) do
    Charge
    |> join(:inner, [charge], customer in Customer, on: customer.id == charge.customer_id)
    |> scope_query(Keyword.get(opts, :owner_scope))
    |> filter_query(Keyword.get(opts, :filter, %{}))
  end

  def detail(id, owner_scope) when is_binary(id) do
    Charge
    |> join(:inner, [charge], customer in Customer, on: customer.id == charge.customer_id)
    |> scope_query(owner_scope)
    |> where([charge, _customer], charge.id == ^id)
    |> select([charge, _customer], charge)
    |> Repo.one()
    |> case do
      nil ->
        :not_found

      charge ->
        {:ok, Repo.preload(charge, [:customer, :refunds])}
    end
  end

  @impl true
  def decode_filter(params) when is_map(params) do
    %{
      q: Behaviour.normalize_string(Map.get(params, "q") || Map.get(params, :q)),
      status: Behaviour.normalize_string(Map.get(params, "status") || Map.get(params, :status)),
      customer_id:
        Behaviour.normalize_string(
          Map.get(params, "customer_id") || Map.get(params, :customer_id)
        ),
      recorded_from:
        date_filter(Map.get(params, "recorded_from") || Map.get(params, :recorded_from)),
      recorded_through:
        date_filter(Map.get(params, "recorded_through") || Map.get(params, :recorded_through)),
      fees_settled:
        Behaviour.parse_boolean(Map.get(params, "fees_settled") || Map.get(params, :fees_settled))
    }
    |> Behaviour.compact_filter()
  end

  @impl true
  def encode_filter(filter) when is_map(filter), do: Behaviour.compact_filter(filter)

  defp date_filter(value) when is_binary(value) do
    case Date.from_iso8601(value) do
      {:ok, _date} -> value
      {:error, _reason} -> nil
    end
  end

  defp date_filter(_value), do: nil

  defp filter_query(query, filter) do
    Enum.reduce(filter, query, fn
      {:q, term}, query ->
        pattern = "%#{term}%"

        text_match =
          dynamic(
            [charge, customer],
            ilike(charge.processor_id, ^pattern) or
              ilike(customer.processor_id, ^pattern) or
              ilike(customer.email, ^pattern) or
              ilike(customer.name, ^pattern)
          )

        match =
          case Ecto.UUID.cast(term) do
            {:ok, uuid} ->
              dynamic(
                [charge, customer],
                ^text_match or charge.id == ^uuid or customer.id == ^uuid
              )

            :error ->
              text_match
          end

        where(query, ^match)

      {:status, status}, query ->
        filter_status(query, status)

      {:customer_id, customer_id}, query ->
        where(query, [charge, _customer], charge.customer_id == ^customer_id)

      {:recorded_from, value}, query ->
        start = DateTime.new!(Date.from_iso8601!(value), ~T[00:00:00.000000])
        where(query, [charge, _customer], charge.inserted_at >= ^start)

      {:recorded_through, value}, query ->
        finish = DateTime.new!(Date.from_iso8601!(value), ~T[23:59:59.999999])
        where(query, [charge, _customer], charge.inserted_at <= ^finish)

      {:fees_settled, true}, query ->
        where(query, [charge, _customer], not is_nil(charge.fees_settled_at))

      {:fees_settled, false}, query ->
        where(query, [charge, _customer], is_nil(charge.fees_settled_at))

      {_unknown, _value}, query ->
        query
    end)
  end

  defp filter_status(query, status) when is_binary(status) do
    values = String.split(status, ",", trim: true)

    case values do
      [single] ->
        where(query, [charge, _customer], charge.status == ^single)

      multiple ->
        where(query, [charge, _customer], charge.status in ^multiple)
    end
  end

  defp scope_query(query, nil), do: query
  defp scope_query(query, %OwnerScope{mode: :global}), do: query

  defp scope_query(query, %OwnerScope{mode: :organization, organization_id: organization_id}) do
    where(
      query,
      [_charge, customer],
      customer.owner_type == "Organization" and customer.owner_id == ^organization_id
    )
  end
end
