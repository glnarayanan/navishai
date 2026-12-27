require "test_helper"

class LabBaselineTest < ActionDispatch::IntegrationTest
  test "organization membership elsewhere grants no workspace access" do
    sign_in_as users(:owner)
    get workspace_path(workspaces(:acme_success))
    assert_response :not_found
  end

  test "foreign keys and role checks reject bypassing model validation" do
    assert_raises(ActiveRecord::InvalidForeignKey) do
      Membership.transaction(requires_new: true) { Membership.where(id: memberships(:teammate_success).id).update_all(workspace_id: -1) }
    end
    assert_raises(ActiveRecord::StatementInvalid) do
      Membership.transaction(requires_new: true) { Membership.where(id: memberships(:teammate_success).id).update_all(role: "superuser") }
    end
  end
end
