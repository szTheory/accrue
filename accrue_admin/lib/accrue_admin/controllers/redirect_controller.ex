defmodule AccrueAdmin.RedirectController do
  @moduledoc false

  use Phoenix.Controller, formats: []

  @doc """
  Redirects GET /charges to /payments, preserving mount path and query string.

  The mount path is derived from the request path by stripping the /charges suffix,
  so this works regardless of which path the admin is mounted at.
  """
  def charges_index(conn, _params) do
    qs = if conn.query_string != "", do: "?" <> conn.query_string, else: ""
    mount_path = String.replace_suffix(conn.request_path, "/charges", "")
    redirect(conn, to: mount_path <> "/payments" <> qs)
  end

  @doc """
  Redirects GET /charges/:id to /payments/:id, preserving mount path and query string.

  An allowlist check rejects any id containing traversal characters (`/`, `\\`,
  `.`, `%`) before building the redirect target (T-175-03-02 defence-in-depth).
  `raw_id` re-encodes the (already-decoded) param before using it to strip the
  suffix from `conn.request_path`, which retains percent-encoding in the raw
  path.
  """
  def charges_show(conn, %{"id" => id}) do
    if String.contains?(id, [".", "/", "\\", "%"]) do
      send_resp(conn, 400, "Bad request")
    else
      qs = if conn.query_string != "", do: "?" <> conn.query_string, else: ""
      raw_id = URI.encode(id, &URI.char_unreserved?/1)
      mount_path = String.replace_suffix(conn.request_path, "/charges/#{raw_id}", "")
      redirect(conn, to: mount_path <> "/payments/" <> raw_id <> qs)
    end
  end

  @doc false
  def legacy_storybook_root(conn, _params), do: redirect_to_mounted_storybook(conn, [])

  @doc false
  def legacy_storybook(conn, %{"path" => path}) when is_list(path),
    do: redirect_to_mounted_storybook(conn, path)

  @doc false
  def legacy_payment_patterns(conn, _params) do
    conn = Plug.Conn.fetch_query_params(conn)
    base = String.replace_suffix(conn.request_path, "/components/payment_overview", "")
    {story, tab} = payment_pattern_destination(conn.query_params["tab"])
    redirect(conn, to: base <> "/groups/payments/" <> story <> "?tab=" <> tab)
  end

  @doc false
  def legacy_subscription_detail_pattern(conn, _params) do
    base = String.replace_suffix(conn.request_path, "/components/subscription_detail", "")
    query = if conn.query_string == "", do: "", else: "?" <> conn.query_string
    redirect(conn, to: base <> "/groups/subscription_detail" <> query)
  end

  @doc false
  def legacy_refund_review_pattern(conn, _params) do
    path = String.replace_suffix(conn.request_path, "/refund_review", "/refund_request")
    redirect(conn, to: path <> "?tab=partial_refund")
  end

  defp payment_pattern_destination(tab) when tab in ~w(fees fees_pending platform_fee),
    do: {"fee_breakdown", tab}

  defp payment_pattern_destination("activity_error"), do: {"payment_activity", "activity_error"}

  defp payment_pattern_destination(tab)
       when tab in ~w(diagnostics missing_evidence long_evidence),
       do: {"payment_diagnostics", tab}

  defp payment_pattern_destination("long_content"), do: {"payment_overview", "escaped_text"}

  defp payment_pattern_destination(tab) when tab in ~w(overview failed zero_amount),
    do: {"payment_overview", tab}

  defp payment_pattern_destination(_tab), do: {"payment_overview", "overview"}

  defp redirect_to_mounted_storybook(conn, path) do
    mount_path = conn.private[:accrue_admin_mount_path] || "/"
    storybook_path = String.trim_trailing(mount_path, "/") <> "/dev/storybook"

    suffix =
      Enum.map_join(path, "/", fn segment -> URI.encode(segment, &URI.char_unreserved?/1) end)

    suffix = if suffix == "", do: "", else: "/" <> suffix
    query = if conn.query_string == "", do: "", else: "?" <> conn.query_string

    redirect(conn, to: storybook_path <> suffix <> query)
  end
end
