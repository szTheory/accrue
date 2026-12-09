# Dialyzer + Ecto fixture seeds: `Subscription.changeset/2` and `insert!/1` chains
# produce spurious no_return / unused_fun / call warnings in MIX_ENV=test only.
# This file is the default Dialyxir ignore list when :ignore_warnings is omitted.
[
  ~r{^test/support/e2e_fixtures\.ex},
  # Phase 252 whole-page scenario support (dev/test Storybook only): dialyzer attributes the
  # compiler-generated boolean checks of the attribution `cond` to line 1 and reports a
  # statically constant branch. The cond is the fail-closed input validation and is covered by
  # the Phase 253 page-slice lane; it is not production code.
  {"storybook/_support/subscription_page_scenarios.ex", :pattern_match, 1},
  # PhoenixStorybook.Story.PageBehaviour declares render/1 as a %Rendered{}; the whole-page
  # story deliberately returns the production renderer's already-rendered static markup as
  # Phoenix.HTML.raw/1 ({:safe, iodata}), which Storybook embeds unchanged. The Phase 253
  # page-slice lane asserts that exact return shape.
  ~r{storybook/pages/subscription\.story\.exs.*callback_type_mismatch},
  # The same Storybook behaviour-typing mismatch applies to every other dev/test-only story
  # module (container/navigation/render callbacks return values Storybook accepts at runtime but
  # its callback specs type more narrowly). Story modules are not shipped production code.
  ~r{storybook/(components|groups|pages)/[a-z_0-9]+\.story\.exs.*callback_type_mismatch},
  # Story-support scenario builders keep the production `||` fallbacks (nil org name, nil refunds,
  # nil customer name) so the stories mirror the real renderer's inputs. Dialyzer infers non-nil
  # from the fixed fixture structs and reports the fallbacks as unreachable; they are not
  # production code (dev/test Storybook only).
  {"storybook/_support/payment_page_scenarios.ex", :guard_fail}
]
