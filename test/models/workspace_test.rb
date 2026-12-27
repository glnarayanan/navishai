require "test_helper"

class WorkspaceTest < ActiveSupport::TestCase
  test "scopes slug uniqueness to the organization" do
    workspace = Workspace.new(organization: organizations(:acme), name: "Other", slug: workspaces(:acme_success).slug)

    assert_not workspace.valid?
    assert_includes workspace.errors[:slug], "has already been taken"

    workspace.organization = organizations(:beta)
    assert_predicate workspace, :valid?
  end

  test "accessible_to returns only joined workspaces" do
    assert_equal [ workspaces(:acme_support) ], Workspace.accessible_to(users(:owner)).to_a
  end
end
