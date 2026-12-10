defmodule AccrueAdmin.OwnerScopeDisplayTest do
  use ExUnit.Case, async: true

  alias AccrueAdmin.OwnerScope

  test "a billed organization name requires a nonblank name and the same authorized owner" do
    customer = %{owner_type: "Organization", owner_id: "northstar"}

    scope = %OwnerScope{
      mode: :organization,
      current_admin: %{id: "support"},
      platform_admin?: true,
      admin_org_ids: ["northstar"],
      organization_id: "northstar",
      organization_display_name: " Northstar Research "
    }

    assert OwnerScope.billed_organization_name(customer, scope) == "Northstar Research"

    for {record, context} <- [
          {%{customer | owner_type: "User"}, scope},
          {%{customer | owner_id: "another-business"}, scope},
          {customer, %{scope | mode: :global}},
          {customer, %{scope | organization_display_name: "  "}},
          {customer, %{scope | organization_display_name: nil}},
          {%{customer | owner_id: nil}, %{scope | organization_id: nil}},
          {customer, nil}
        ] do
      assert OwnerScope.billed_organization_name(record, context) == nil
    end
  end
end
