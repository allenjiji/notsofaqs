class AddUserIdToTenants < ActiveRecord::Migration[8.0]
  def change
    # add_reference automatically creates an index, so we don't need to add it again
    add_reference :tenants, :user, null: false, foreign_key: true, index: true
  end
end
