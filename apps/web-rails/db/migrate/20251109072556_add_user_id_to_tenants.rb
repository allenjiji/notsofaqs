class AddUserIdToTenants < ActiveRecord::Migration[8.0]
  def change
    add_reference :tenants, :user, null: false, foreign_key: true
    add_index :tenants, :user_id
  end
end
