if Mix.env() != :prod do
  defmodule AccrueAdmin.Storybook.AdminCatalogStory do
    @moduledoc """
    Renders source-linked catalog records and production-backed Storybook previews.

    Catalog prose is rendered as escaped HEEx text. The page body comes from its named
    production renderer, and its markers identify the selected catalog record and state.
    """

    use Phoenix.Component

    alias AccrueAdmin.Dev.AdminCatalog

    @customer_subscription_flow_id "flow.customer-subscription-investigation"
    @customer_subscription_flow_entries [
      "screen.customer.collection",
      "screen.customer.detail",
      "screen.subscription.collection",
      "screen.subscription.detail"
    ]
    @payment_investigation_flow_id "flow.payment-investigation"
    @payment_investigation_flow_entries [
      "screen.payment.collection",
      "screen.payment.detail"
    ]
    @invoice_investigation_flow_id "flow.invoice-investigation"
    @invoice_investigation_flow_entries [
      "screen.invoice.collection",
      "screen.invoice.detail"
    ]

    @doc "Returns the catalog metadata for an ID or `{id, state}` map."
    def metadata(input), do: input |> resolve_entry() |> elem(0)

    @doc "Adds the walkthrough title and explanation to a catalog step or alternative."
    def describe_flow_step(step, descriptions) do
      {title, description} = Map.fetch!(descriptions, step.id)
      Map.merge(step, %{title: title, description: description})
    end

    attr(:entry_id, :string, required: true)
    attr(:id, :string, default: nil)
    attr(:intro, :string, required: true)
    attr(:groups, :list, required: true)
    slot(:reference)

    def area_index(assigns) do
      area = AdminCatalog.entry!(assigns.entry_id)
      assigns = assign(assigns, :sections, Map.get(area, :section_records, []))

      ~H"""
      <section id={@id || @entry_id} class="psb psb:space-y-6 psb:text-slate-700 psb:dark:text-slate-300" data-catalog-entry={@entry_id} data-catalog-state="catalog" data-catalog-tier="Area">
        <p class="psb psb:max-w-xl psb:text-sm psb:leading-6">{@intro}</p>

        <section :for={{heading, links} <- @groups} class="psb psb:space-y-2" aria-label={heading}>
          <h2 class="psb psb:text-base psb:font-semibold">{heading}</h2>
          <ul role="list" class="psb psb:space-y-1 psb:text-sm psb:leading-6">
            <li :for={link <- links}>
              <a
                class="psb psb:font-medium psb:text-indigo-600 psb:dark:text-sky-400 psb:hover:underline"
                href={link.href}
                data-catalog-child={link.entry_id}
                data-catalog-reference={link.reference}
                data-catalog-state={link.state}
                data-area-screen={link.tier == "Screen" && link.entry_id}
                data-area-flow={link.tier == "Flow" && link.entry_id}
              >{link.title}</a>
            </li>
          </ul>
        </section>

        <details :if={@reference != [] || @sections != []} class="psb psb:space-y-2 psb:text-sm" data-area-section-reference>
          <summary class="psb psb:cursor-pointer psb:font-medium">Catalog reference</summary>
          <ul :if={@reference == []} role="list" class="psb psb:space-y-1 psb:pl-4">
            <li :for={section <- @sections} id={section.anchor} data-catalog-section={section.id} data-catalog-parent={section.parent_id} data-source-path={section.source_ref.path} data-source-anchor={Map.get(section, :source_anchor)}>
              {section.label}
            </li>
          </ul>
          {render_slot(@reference)}
        </details>
      </section>
      """
    end

    def area_link(entry_id, title, tab \\ nil, opts \\ []) do
      entry = AdminCatalog.entry!(entry_id)
      reference = Keyword.get(opts, :reference)

      %{
        entry_id: if(is_nil(reference), do: entry_id),
        tier: entry.tier,
        title: title,
        href: area_child_href(entry, if(tab, do: %{"tab" => tab}, else: %{})),
        reference: reference,
        state: Keyword.get(opts, :state)
      }
    end

    @doc "Links an Area to a dedicated Screen example."
    def area_screen(entry_id, title, screen_path) do
      %{area_link(entry_id, title) | href: "../pages/" <> screen_path}
    end

    attr(:entry_id, :string, required: true)
    attr(:id, :string, default: nil)
    attr(:title, :string, required: true)
    attr(:intro, :string, required: true)
    attr(:steps, :list, required: true)
    attr(:steps_label, :string, default: "Walkthrough steps")
    attr(:return_context, :map, required: true)
    attr(:show_return_link?, :boolean, default: true)
    attr(:return_id, :string, default: nil)
    attr(:return_label, :string, default: nil)
    attr(:return_href, :string, default: nil)
    attr(:return_source_href, :string, default: nil)
    attr(:recovery, :string, default: nil)

    def flow_walkthrough(assigns) do
      ~H"""
      <section id={@id || @entry_id} class="psb psb:space-y-6 psb:text-slate-700 psb:dark:text-slate-300" data-flow-entry={@entry_id} data-flow-state="journey">
        <.flow_intro title={@title} text={@intro} />
        <.flow_step_list steps={@steps} label={@steps_label} />

        <ol role="list" class="psb psb:space-y-6">
          <li :for={step <- @steps} id={step.id} class="psb psb:space-y-2 psb:min-w-0" aria-label={step.title} data-flow-step={step.id} data-flow-order={step.order} data-catalog-child={step.entry_id}>
            <h2 class="psb psb:text-base psb:font-semibold">{step.title}</h2>
            <.flow_step_description text={step.description} />
            <.flow_preview title={step.title} html={step.html} />
            <section :if={Map.get(step, :alternatives, []) != []} class="psb psb:space-y-4" aria-label="Other examples for this step">
              <article :for={alternative <- step.alternatives} id={alternative.id} class="psb psb:space-y-2" data-flow-alternative={alternative.entry_id} data-flow-state={alternative.state}>
                <h3 class="psb psb:text-base psb:font-semibold">{alternative.title}</h3>
                <.flow_step_description text={alternative.description} />
                <.flow_preview title={alternative.title} html={alternative.html} />
              </article>
            </section>
          </li>
        </ol>

        <section :if={@recovery || @show_return_link?} id={@return_id} class="psb psb:space-y-2 psb:text-sm" aria-label="Recovery and return">
          <p :if={@recovery}>{@recovery}</p>
          <a :if={@show_return_link?} class="psb psb:font-medium psb:text-indigo-600 psb:dark:text-sky-400" href={@return_href || return_story_href(@return_context)} data-catalog-return={@return_context.entry_id} data-source-href={@return_source_href}>
            {@return_label || @return_context.label}
          </a>
        </section>

      </section>
      """
    end

    attr(:title, :string, required: true)
    attr(:html, :string, required: true)

    defp flow_preview(assigns) do
      ~H"""
      <div class="ax-storybook-flow-preview" role="region" aria-label={@title <> " preview"} tabindex="0">
        {Phoenix.HTML.raw(@html)}
      </div>
      """
    end

    attr(:title, :string, required: true)
    attr(:text, :string, required: true)

    def flow_intro(assigns) do
      ~H"""
      <header class="psb psb:space-y-2">
        <h1 class="psb psb:text-xl psb:font-bold">{@title}</h1>
        <p class="psb psb:max-w-xl psb:text-sm psb:leading-6">{@text}</p>
      </header>
      """
    end

    attr(:steps, :list, required: true)
    attr(:label, :string, default: "Walkthrough steps")

    def flow_step_list(assigns) do
      ~H"""
      <nav aria-label={@label} data-flow-step-list class="psb psb:text-sm psb:leading-6">
        <ol role="list" class="psb psb:space-y-1">
          <li :for={step <- @steps}>
            <.flow_step_link step={step} />
            <ul :if={Map.get(step, :alternatives, []) != []} role="list" class="psb psb:pl-5">
              <li :for={alternative <- step.alternatives}>
                <.flow_step_link step={alternative} />
              </li>
            </ul>
          </li>
        </ol>
      </nav>
      """
    end

    attr(:step, :map, required: true)

    defp flow_step_link(assigns) do
      ~H"""
      <a class="psb psb:font-medium psb:text-indigo-600 psb:dark:text-sky-400" href={"##{@step.id}"}>
        {@step.title}
      </a>
      """
    end

    attr(:text, :string, required: true)

    def flow_step_description(assigns) do
      ~H"""
      <p
        class="psb psb:max-w-xl psb:text-sm psb:leading-6 psb:text-slate-700 psb:dark:text-slate-300"
        data-flow-step-description
      >
        {@text}
      </p>
      """
    end

    @doc "Renders the production-backed story with stable catalog and state markers."
    def render(input) do
      {entry, requested_state} = resolve_entry(input)
      state = requested_state || default_state(entry)
      state_row = state_row!(entry, state)

      flow_entry_id = if is_map(input), do: Map.get(input, :flow_entry_id), else: nil

      flow_entries =
        case flow_entry_id do
          @customer_subscription_flow_id -> @customer_subscription_flow_entries
          @payment_investigation_flow_id -> @payment_investigation_flow_entries
          @invoice_investigation_flow_id -> @invoice_investigation_flow_entries
          _ -> []
        end

      static_flow_step? =
        is_map(input) and Map.get(input, :static_flow_step) == true and
          (Map.get(input, :entry_id) in flow_entries or
             (is_nil(flow_entry_id) and
                Map.get(input, :entry_id) in @payment_investigation_flow_entries))

      compact_preview? =
        is_map(input) and
          (Map.get(input, :static_flow_step) == true or Map.get(input, :compact_preview) == true)

      static_flow_context =
        cond do
          is_map(input) and Map.get(input, :flow_entry_id) == @invoice_investigation_flow_id ->
            invoice_flow_context(input, state)

          is_map(input) and is_binary(Map.get(input, :preview_step_id)) ->
            %{preview_step_id: input.preview_step_id}

          not static_flow_step? ->
            nil

          Map.get(input, :entry_id) in @payment_investigation_flow_entries ->
            flow_step =
              AdminCatalog.entry!(@payment_investigation_flow_id).flow_contract.steps
              |> Enum.find(fn step ->
                step.id == Map.get(input, :flow_step_id) and
                  step.entry_id == Map.get(input, :entry_id) and step.state == state
              end)

            step_id =
              if flow_step, do: flow_step.id, else: "#{Map.get(input, :entry_id)}-#{state}"

            %{global_search_id: "storybook-flow-#{step_id}-search", step_id: step_id}

          true ->
            Map.get(input, :static_flow_context)
        end

      story_output =
        if state_row.applicable do
          case Map.get(input, :queue_projection) do
            projection when is_map(projection) ->
              Phoenix.HTML.raw(
                render_investigation_subscription_collection(entry, state, projection)
              )

            _ ->
              Phoenix.HTML.raw(render_story(entry, state, static_flow_step?, static_flow_context))
          end
        else
          Phoenix.HTML.raw("")
        end

      render_entry(entry, state, state_row, story_output, compact_preview?)
    end

    @doc "Wraps a native page story body in the same source-linked catalog markers."
    def render_page(entry_id, state, body, opts \\ [])
        when is_binary(entry_id) and is_binary(body) do
      entry = AdminCatalog.entry!(entry_id)
      state = to_string(state)
      state_row = state_row!(entry, state)

      render_entry(
        entry,
        state,
        state_row,
        Phoenix.HTML.raw(body),
        Keyword.get(opts, :compact?, false)
      )
      |> Phoenix.HTML.Safe.to_iodata()
      |> IO.iodata_to_binary()
      |> Phoenix.HTML.raw()
    end

    defp render_entry(entry, state, state_row, story_output, compact?) do
      assigns = %{
        entry: entry,
        state: state,
        state_row: state_row,
        story_output: story_output,
        compact?: compact?
      }

      ~H"""
      <article
        class={if @compact?, do: "ax-storybook-preview", else: "ax-stack-lg"}
        data-catalog-entry={@entry.id}
        data-catalog-state={@state}
        data-catalog-tier={@entry.tier}
      >
        <p :if={@compact?} class="psb psb:px-4 psb:py-2 psb:text-sm psb:bg-slate-50 psb:dark:bg-slate-800 psb:text-slate-700 psb:dark:text-slate-300">
          <strong>Admin preview</strong>
        </p>

        <p :if={!@state_row.applicable} class="psb psb:text-sm">
          Choose another example to see this screen.
        </p>
        <section aria-label="Production screen preview" data-catalog-production-renderer={@entry.production_renderer}>
          {@story_output}
        </section>

      </article>
      """
    end

    @doc "Returns state coverage rows for one catalog entry or all discovered entries."
    def coverage_rows(:all) do
      AdminCatalog.entries()
      |> Enum.flat_map(&coverage_rows/1)
    end

    def coverage_rows(id) when is_binary(id) do
      id
      |> AdminCatalog.entry!()
      |> coverage_rows()
    end

    def coverage_rows(entry) when is_map(entry) do
      Enum.map(entry.state_matrix, fn state ->
        %{
          entry_id: entry.id,
          tier: entry.tier,
          state: state.name,
          applicable: state.applicable,
          reason: state.reason,
          source: state.source,
          story: state.story,
          story_refs: entry.story_refs,
          renderer: entry.production_renderer
        }
      end)
    end

    @doc "Builds a mount-safe relative link from a Storybook story to a catalog Screen or Flow."
    def catalog_story_href(entry_or_id, query_params \\ %{})

    def catalog_story_href(entry_id, query_params)
        when is_binary(entry_id) and is_map(query_params) do
      entry_id
      |> AdminCatalog.entry!()
      |> catalog_story_href(query_params)
    end

    def catalog_story_href(%{id: id, tier: "Flow"}, query_params) do
      id
      |> AccrueAdmin.Storybook.FlowStory.path()
      |> String.replace_prefix("/", "../")
      |> with_query(Map.delete(query_params, "tab"))
    end

    def catalog_story_href(%{story_refs: [story_ref | _]}, query_params)
        when is_binary(story_ref) and is_map(query_params) do
      unless String.starts_with?(story_ref, "storybook/pages/") or
               String.starts_with?(story_ref, "storybook/flows/") do
        raise ArgumentError,
              "catalog story reference must target a Screen or Flow: #{inspect(story_ref)}"
      end

      unless String.ends_with?(story_ref, ".story.exs") do
        raise ArgumentError,
              "catalog story reference must name a Phoenix Storybook story: #{inspect(story_ref)}"
      end

      href =
        story_ref
        |> String.replace_prefix("storybook/", "../")
        |> String.replace_suffix(".story.exs", "")

      with_query(href, query_params)
    end

    def catalog_story_href(%{id: entry_id}, _query_params) do
      raise ArgumentError, "catalog entry #{entry_id} does not declare a Storybook story"
    end

    defp with_query(href, query_params) when map_size(query_params) == 0, do: href
    defp with_query(href, query_params), do: href <> "?" <> URI.encode_query(query_params)

    @doc "Scopes IDs and their references within a composed static preview."
    def scope_preview_ids(document, step_id) do
      ids = Map.new(Floki.attribute(document, "[id]", "id"), &{&1, &1 <> "-" <> step_id})

      Floki.traverse_and_update(document, fn {tag, attrs, children} ->
        {tag, Enum.map(attrs, &scope_preview_attribute(&1, ids)), children}
      end)
    end

    defp scope_preview_attribute({key, value}, ids)
         when key in ~w(id for list form headers aria-controls aria-labelledby aria-describedby aria-details aria-owns aria-activedescendant data-overlay-panel-id) do
      {key, value |> String.split() |> Enum.map_join(" ", &Map.get(ids, &1, &1))}
    end

    defp scope_preview_attribute({key, "#" <> target}, ids)
         when key in ~w(href phx-target data-focus-trap-fallback data-focus-trap-initial data-focus-trap-return-to),
         do: {key, "#" <> Map.get(ids, target, target)}

    defp scope_preview_attribute({"name", "admin-time-preference" = name}, ids),
      do: {"name", Map.get(ids, name, name)}

    defp scope_preview_attribute(attribute, _ids), do: attribute

    @doc "Preserves preview links when a story renders one level deeper than its source page."
    def nested_preview(rendered) do
      rendered
      |> Phoenix.HTML.Safe.to_iodata()
      |> IO.iodata_to_binary()
      |> Floki.parse_fragment!()
      |> Floki.traverse_and_update(fn
        {"a", attrs, children} ->
          {"a",
           Enum.map(attrs, fn
             {"href", "../" <> _ = href} -> {"href", "../" <> href}
             attr -> attr
           end), children}

        node ->
          node
      end)
      |> Floki.raw_html()
      |> Phoenix.HTML.raw()
    end

    @doc "Builds a mount-safe Storybook return link from a flow contract."
    def return_story_href(%{entry_id: entry_id, href: href} = context)
        when is_binary(entry_id) and is_binary(href) do
      params =
        case URI.parse(href).query do
          nil -> %{}
          query -> URI.decode_query(query)
        end

      params =
        case {Map.get(params, "tab"), Map.get(context, :state), entry_id} do
          {tab, _, _} when is_binary(tab) -> %{"tab" => tab}
          {_, "all", "screen.subscription.collection"} -> %{"tab" => "subscriptions_all"}
          {_, state, _} when is_binary(state) -> %{"tab" => state}
          _ -> %{}
        end

      catalog_story_href(entry_id, params)
    end

    @doc "Builds a mount-safe relative link from an Area story to a catalog Screen or Flow."
    def area_child_href(entry, query_params \\ %{})

    def area_child_href(%{story_refs: [story_ref | _]} = entry, query_params)
        when is_binary(story_ref) and is_map(query_params) do
      catalog_story_href(entry, query_params)
    end

    def area_child_href(%{id: entry_id}, _query_params) do
      raise ArgumentError, "catalog entry #{entry_id} does not declare a child Storybook story"
    end

    defp resolve_entry(%{catalog_entry: %{id: _id} = entry, state: state}),
      do: {entry, to_string(state)}

    defp resolve_entry(%{id: _id} = entry), do: {entry, nil}

    defp resolve_entry(%{entry_id: id} = input),
      do: {AdminCatalog.entry!(id), Map.get(input, :state)}

    defp resolve_entry({id, state}) when is_binary(id),
      do: {AdminCatalog.entry!(id), to_string(state)}

    defp resolve_entry(id) when is_binary(id), do: {AdminCatalog.entry!(id), nil}

    defp default_state(entry) do
      case Enum.find(entry.state_matrix, & &1.applicable) do
        %{name: state} -> state
        nil -> raise ArgumentError, "catalog entry #{entry.id} has no applicable story state"
      end
    end

    defp state_row!(entry, state) do
      case Enum.find(entry.state_matrix, &(&1.name == state)) do
        nil ->
          available = Enum.map_join(entry.state_matrix, ", ", & &1.name)

          raise ArgumentError,
                "unsupported state #{inspect(state)} for #{entry.id}; available states: #{available}"

        row ->
          row
      end
    end

    defp render_story(%{tier: "Screen", id: "screen.customer.detail"}, _state, true, context) do
      assigns = AccrueAdmin.Storybook.CustomerPageScenarios.investigation_assigns!(context)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.CustomerLive.customer_page/1,
        assigns,
        []
      )
    end

    defp render_story(
           %{tier: "Screen", id: "screen.invoice.collection"} = entry,
           state,
           true,
           %{global_search_id: global_search_id, dom_id_suffix: dom_id_suffix}
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.assigns!(entry.id, state)
        |> Map.put(:storybook_static_preview?, true)
        |> Map.put(:storybook_global_search_id, global_search_id)
        |> Map.put(:storybook_dom_id_suffix, dom_id_suffix)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.InvoicesLive.render/1,
        assigns,
        []
      )
    end

    defp render_story(
           %{tier: "Screen", id: "screen.invoice.detail"} = entry,
           state,
           true,
           %{global_search_id: global_search_id, dom_id_suffix: dom_id_suffix}
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.assigns!(entry.id, state)
        |> Map.put(:storybook_static_preview?, true)
        |> Map.put(:storybook_global_search_id, global_search_id)
        |> Map.put(:storybook_dom_id_suffix, dom_id_suffix)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.InvoiceLive.render/1,
        assigns,
        []
      )
    end

    defp render_story(
           %{tier: "Screen", id: "screen.subscription.collection"} = entry,
           state,
           true,
           context
         ) do
      projection = Map.fetch!(context, :queue_projection)
      render_investigation_subscription_collection(entry, state, projection)
    end

    defp render_story(%{tier: "Screen", id: "screen.subscription.detail"}, state, true, context) do
      AccrueAdmin.Storybook.Pages.Subscription.render_content(%{
        tab: state,
        storybook_static_preview?: true,
        investigation_context: context
      })
      |> Phoenix.HTML.safe_to_string()
    end

    defp render_story(
           %{tier: "Screen", id: "screen.payment.collection"} = entry,
           state,
           true,
           context
         ) do
      scenarios = AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios

      assigns =
        if context.step_id in ["payment-browse", "payment-entry"] do
          scenarios.payment_investigation_collection!(state)
        else
          scenarios.assigns!(entry.id, state)
        end

      assigns =
        assigns
        |> Map.put(:storybook_global_search_id, Map.fetch!(context, :global_search_id))
        |> Map.put(:payment_dom_suffix, "-#{context.step_id}")

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.ChargesLive.render/1,
        assigns,
        []
      )
    end

    defp render_story(
           %{tier: "Screen", id: "screen.payment.detail"} = entry,
           state,
           true,
           context
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.assigns!(entry.id, state)
        |> Map.put(:storybook_global_search_id, Map.fetch!(context, :global_search_id))
        |> Map.put(:payment_dom_suffix, "-#{context.step_id}")

      assigns =
        assigns
        |> Map.put(:storybook_payment_list_href, "#payment-entry")
        |> Map.put(:return_path, "#payment-entry")

      assigns =
        case context.step_id do
          "payment-review" ->
            Map.put(assigns, :storybook_refund_action_href, "#refund-request")

          "refund-request" ->
            scenarios = AccrueAdmin.Storybook.PaymentPageScenarios
            refund = scenarios.assigns!(:review_refund).pending_refund

            assigns
            |> Map.put(:storybook_refund_action_href, nil)
            |> Map.put(:storybook_refund_return_fragment, "#payment-review")
            |> Map.put(
              :storybook_refund_request,
              scenarios.refund_request_preview(refund, :partial_refund, "#refund-result")
            )

          _ ->
            assigns
        end

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.ChargeLive.payment_page/1,
        assigns,
        []
      )
    end

    defp render_story(
           %{tier: "Screen", id: "screen.invoice.collection"} = entry,
           state,
           false,
           %{global_search_id: global_search_id, dom_id_suffix: dom_id_suffix}
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.assigns!(entry.id, state)
        |> Map.put(:storybook_static_preview?, true)
        |> Map.put(:storybook_global_search_id, global_search_id)
        |> Map.put(:storybook_dom_id_suffix, dom_id_suffix)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.InvoicesLive.render/1,
        assigns,
        []
      )
    end

    defp render_story(
           %{tier: "Screen", id: "screen.invoice.detail"} = entry,
           state,
           false,
           %{global_search_id: global_search_id, dom_id_suffix: dom_id_suffix}
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.assigns!(entry.id, state)
        |> Map.put(:storybook_static_preview?, true)
        |> Map.put(:storybook_global_search_id, global_search_id)
        |> Map.put(:storybook_dom_id_suffix, dom_id_suffix)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.InvoiceLive.render/1,
        assigns,
        []
      )
    end

    defp render_story(%{id: entry_id}, state, _static_flow_step?, %{preview_step_id: _step_id})
         when entry_id in ["screen.coupon.collection", "screen.promotion-code.collection"],
         do: render_commercial_collection(entry_id, state, true)

    defp render_story(%{id: entry_id}, state, _static_flow_step?, %{preview_step_id: step_id})
         when entry_id in ["screen.event.collection", "screen.event.detail"],
         do: render_audit_event(entry_id, state, step_id)

    defp render_story(entry, state, static_flow_step?, _context)
         when is_boolean(static_flow_step?),
         do: render_story(entry, state)

    defp render_story(%{tier: "Screen"} = entry, state) do
      render_screen(entry, state)
    end

    defp render_story(%{tier: "Area", id: "area.subscription-investigation"}, _state) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Areas.Investigation, :render, [assigns]) end,
        %{},
        []
      )
    end

    defp render_story(
           %{
             tier: "Area",
             id: "area.customer-billing",
             story_refs: ["storybook/areas/customer_billing.story.exs"]
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Areas.CustomerBilling, :render, [assigns]) end,
        %{},
        []
      )
    end

    defp render_story(
           %{
             tier: "Area",
             id: "area.billing-records",
             story_refs: ["storybook/areas/billing_records.story.exs"]
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Areas.BillingRecords, :render, [assigns]) end,
        %{},
        []
      )
    end

    defp render_story(
           %{
             tier: "Area",
             id: "area.commercial",
             story_refs: ["storybook/areas/commercial.story.exs"]
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Areas.Commercial, :render, [assigns]) end,
        %{},
        []
      )
    end

    defp render_story(
           %{
             tier: "Area",
             id: "area.connected-accounts",
             story_refs: ["storybook/areas/connected_accounts.story.exs"]
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns ->
          apply(AccrueAdmin.Storybook.Areas.ConnectedAccounts, :render, [assigns])
        end,
        %{},
        []
      )
    end

    defp render_story(
           %{tier: "Area", id: "area.audit-delivery"},
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Areas.AuditDelivery, :render, [assigns]) end,
        %{},
        []
      )
    end

    defp render_story(
           %{
             tier: "Area",
             id: "area.recovery-analytics",
             story_refs: ["storybook/areas/recovery.story.exs"]
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Areas.Recovery, :render, [assigns]) end,
        %{},
        []
      )
    end

    defp render_story(%{tier: "Area", id: "area.activity-development"}, _state) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns ->
          apply(AccrueAdmin.Storybook.Areas.ActivityDevelopment, :render, [assigns])
        end,
        %{},
        []
      )
    end

    defp render_story(
           %{
             tier: "Flow",
             id: "flow.customer-subscription-investigation",
             story_refs: ["storybook/flows/customer_billing.story.exs"]
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Flows.CustomerBilling, :render, [assigns]) end,
        %{},
        []
      )
    end

    defp render_story(
           %{
             tier: "Flow",
             id: "flow.invoice-investigation",
             story_refs: ["storybook/flows/billing_records.story.exs"]
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Flows.BillingRecords, :render, [assigns]) end,
        %{entry_id: "flow.invoice-investigation"},
        []
      )
    end

    defp render_story(
           %{
             tier: "Flow",
             id: "flow.payment-investigation",
             story_refs: ["storybook/flows/billing_records.story.exs"]
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Flows.BillingRecords, :render, [assigns]) end,
        %{entry_id: "flow.payment-investigation"},
        []
      )
    end

    defp render_story(
           %{
             tier: "Flow",
             id: "flow.connected-account-investigation",
             story_refs: ["storybook/flows/connected_accounts.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios"
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns ->
          apply(AccrueAdmin.Storybook.Flows.ConnectedAccounts, :render, [assigns])
        end,
        %{entry_id: "flow.connected-account-investigation"},
        []
      )
    end

    defp render_story(
           %{
             tier: "Flow",
             id: "flow.event-investigation",
             story_refs: ["storybook/flows/audit_delivery.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios"
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns ->
          apply(AccrueAdmin.Storybook.Flows.AuditDelivery, :render, [assigns])
        end,
        %{entry_id: "flow.event-investigation"},
        []
      )
    end

    defp render_story(%{tier: "Flow", id: "flow.webhook-recovery"}, _state) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns ->
          apply(AccrueAdmin.Storybook.Flows.AuditDelivery, :render, [assigns])
        end,
        %{entry_id: "flow.webhook-recovery"},
        []
      )
    end

    defp render_story(
           %{
             tier: "Flow",
             id: "flow.recovery-campaign-investigation",
             story_refs: ["storybook/flows/recovery.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios"
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Flows.Recovery, :render, [assigns]) end,
        %{entry_id: "flow.recovery-campaign-investigation"},
        []
      )
    end

    defp render_story(%{tier: "Flow", id: "flow.activity-development-review"}, _state) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns ->
          apply(AccrueAdmin.Storybook.Flows.ActivityDevelopment, :render, [assigns])
        end,
        %{},
        []
      )
    end

    defp render_story(
           %{
             tier: "Flow",
             id: "flow.coupon-review",
             story_refs: ["storybook/flows/commercial.story.exs"]
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Flows.Commercial, :render, [assigns]) end,
        %{entry_id: "flow.coupon-review"},
        []
      )
    end

    defp render_story(
           %{
             tier: "Flow",
             id: "flow.promotion-code-review",
             story_refs: ["storybook/flows/commercial.story.exs"]
           },
           _state
         ) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Flows.Commercial, :render, [assigns]) end,
        %{entry_id: "flow.promotion-code-review"},
        []
      )
    end

    defp render_story(%{tier: "Primitive"}, _state) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns ->
          apply(AccrueAdmin.Storybook.Components.ComponentRegistry, :render, [assigns])
        end,
        %{},
        []
      )
    end

    defp render_story(%{tier: "Pattern"}, _state) do
      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        fn assigns -> apply(AccrueAdmin.Storybook.Groups.ComponentGroups, :render, [assigns]) end,
        %{},
        []
      )
    end

    defp render_story(entry, _state) do
      raise ArgumentError,
            "catalog entry #{inspect(entry.id)} has no safe production story dispatch for tier #{inspect(entry.tier)}"
    end

    defp invoice_flow_context(input, state) do
      step =
        AdminCatalog.entry!(@invoice_investigation_flow_id).flow_contract.steps
        |> Enum.find(fn step ->
          step.id == Map.get(input, :flow_step_id) and
            step.entry_id == Map.get(input, :entry_id) and step.state == state and
            step.entry_id in @invoice_investigation_flow_entries
        end)

      case step do
        %{id: step_id} ->
          %{
            global_search_id: "storybook-flow-#{step_id}-search",
            dom_id_suffix: "-#{step_id}",
            step_id: step_id
          }

        nil ->
          nil
      end
    end

    defp render_screen(
           %{
             id: "screen.subscription.detail",
             story_refs: ["storybook/pages/subscription.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.SubscriptionPageScenarios"
           },
           state
         ) do
      AccrueAdmin.Storybook.Pages.Subscription.render_content(%{tab: state})
      |> Phoenix.HTML.safe_to_string()
    end

    defp render_screen(
           %{
             id: "screen.customer.detail",
             story_refs: ["storybook/pages/customer.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.CustomerPageScenarios"
           },
           state
         ) do
      AccrueAdmin.Storybook.Pages.Customer.render_content(%{tab: state})
      |> Phoenix.HTML.safe_to_string()
    end

    defp render_screen(
           %{
             id: "screen.customer.collection",
             story_refs: ["storybook/pages/customer_billing.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.CustomersLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.subscription.collection",
             story_refs: ["storybook/pages/customer_billing.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.SubscriptionsLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.invoice.collection",
             story_refs: ["storybook/pages/billing_records.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.assigns!(entry.id, state)
        |> Map.put(:storybook_static_preview?, true)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.InvoicesLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.invoice.detail",
             story_refs: ["storybook/pages/billing_records.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.assigns!(entry.id, state)
        |> Map.put(:storybook_static_preview?, true)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.InvoiceLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.payment.collection",
             story_refs: ["storybook/pages/billing_records.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.ChargesLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.payment.detail",
             story_refs: [
               "storybook/pages/payment.story.exs",
               "storybook/pages/billing_records.story.exs"
             ],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogBillingRecordsScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.ChargeLive.payment_page/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.coupon.collection",
             story_refs: ["storybook/pages/commercial.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCommercialScenarios"
           } = entry,
           state
         ),
         do: render_commercial_collection(entry.id, state, true)

    defp render_screen(
           %{
             id: "screen.coupon.detail",
             story_refs: ["storybook/pages/commercial.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCommercialScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogCommercialScenarios.assigns!(entry.id, state)
        |> Map.put(:storybook_static_sample?, true)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.CouponLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.promotion-code.collection",
             story_refs: ["storybook/pages/commercial.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCommercialScenarios"
           } = entry,
           state
         ),
         do: render_commercial_collection(entry.id, state, state == "browse")

    defp render_screen(
           %{
             id: "screen.promotion-code.detail",
             story_refs: ["storybook/pages/commercial.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogCommercialScenarios"
           } = entry,
           state
         ) do
      assigns = AccrueAdmin.Storybook.AdminCatalogCommercialScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.PromotionCodeLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.connected-account.collection",
             story_refs: ["storybook/pages/connected_accounts.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.ConnectAccountsLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.connected-account.detail",
             story_refs: ["storybook/pages/connected_accounts.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogConnectedAccountsScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.ConnectAccountLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(%{id: entry_id}, state)
         when entry_id in ["screen.event.collection", "screen.event.detail"],
         do: render_audit_event(entry_id, state, nil)

    defp render_screen(
           %{
             id: "screen.webhook.collection",
             story_refs: ["storybook/pages/audit_delivery.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios"
           } = entry,
           state
         ) do
      assigns = AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.WebhooksLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.webhook.detail",
             story_refs: ["storybook/pages/audit_delivery.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios"
           } = entry,
           state
         ) do
      assigns = AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.WebhookLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.recovery.overview",
             story_refs: ["storybook/pages/recovery.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios"
           } = entry,
           state
         ) do
      assigns = AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.Analytics.RecoveryLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.recovery.campaign",
             story_refs: ["storybook/pages/recovery.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios"
           } = entry,
           state
         ) do
      assigns = AccrueAdmin.Storybook.AdminCatalogRecoveryScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.Analytics.CampaignLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.activity-development.dashboard",
             story_refs: ["storybook/pages/activity_development.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.DashboardLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.development.clock",
             story_refs: ["storybook/pages/activity_development.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Dev.ClockLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.development.email-preview",
             story_refs: ["storybook/pages/activity_development.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Dev.EmailPreviewLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.development.webhook-fixtures",
             story_refs: ["storybook/pages/activity_development.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Dev.WebhookFixtureLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.development.component-kitchen",
             story_refs: ["storybook/pages/activity_development.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Dev.ComponentKitchenLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(
           %{
             id: "screen.development.fake-inspect",
             story_refs: ["storybook/pages/activity_development.story.exs"],
             scenario_provider: "AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios"
           } = entry,
           state
         ) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogActivityDevelopmentScenarios.assigns!(entry.id, state)

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Dev.FakeInspectLive.render/1,
        assigns,
        []
      )
    end

    defp render_screen(entry, _state) do
      raise ArgumentError,
            "catalog screen #{inspect(entry.id)} does not match a known story reference and scenario provider"
    end

    defp render_commercial_collection(entry_id, state, static_preview?) do
      coupon? = entry_id == "screen.coupon.collection"

      assigns =
        AccrueAdmin.Storybook.AdminCatalogCommercialScenarios.assigns!(entry_id, state)
        |> Map.put(:storybook_header_preview?, static_preview?)

      renderer =
        if coupon?,
          do: &AccrueAdmin.Live.CouponsLive.render/1,
          else: &AccrueAdmin.Live.PromotionCodesLive.render/1

      Phoenix.LiveViewTest.__render_component__(AccrueAdmin.Endpoint, renderer, assigns, [])
    end

    @doc "Applies the composed specimen's scope to renderer-owned control IDs."
    def scope_preview_assigns(assigns, step_id) do
      Map.merge(assigns, %{
        storybook_dom_id_suffix: "-#{step_id}",
        storybook_global_search_id: "storybook-flow-#{step_id}-search",
        storybook_static_preview?: true
      })
    end

    defp render_audit_event(entry_id, state, step_id) do
      assigns = AccrueAdmin.Storybook.AdminCatalogAuditDeliveryScenarios.assigns!(entry_id, state)
      assigns = if step_id, do: scope_preview_assigns(assigns, step_id), else: assigns

      renderer =
        case entry_id do
          "screen.event.collection" -> &AccrueAdmin.Live.EventsLive.render/1
          "screen.event.detail" -> &AccrueAdmin.Live.EventLive.render/1
        end

      Phoenix.LiveViewTest.__render_component__(AccrueAdmin.Endpoint, renderer, assigns, [])
    end

    defp render_investigation_subscription_collection(entry, state, projection) do
      assigns =
        AccrueAdmin.Storybook.AdminCatalogCustomerBillingScenarios.assigns!(
          entry.id,
          state,
          projection
        )

      Phoenix.LiveViewTest.__render_component__(
        AccrueAdmin.Endpoint,
        &AccrueAdmin.Live.SubscriptionsLive.render/1,
        assigns,
        []
      )
    end
  end
end
