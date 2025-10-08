class UpdateUsersForAuth0 < ActiveRecord::Migration[8.0]
  def change
    # Remove password-related fields (indexes are automatically removed with columns)
    remove_column :users, :encrypted_password, :string
    remove_column :users, :reset_password_token, :string
    remove_column :users, :reset_password_sent_at, :datetime
    remove_column :users, :remember_created_at, :datetime

    # Add Auth0 fields
    add_column :users, :auth0_id, :string
    add_column :users, :auth0_picture, :string

    # Add indexes
    add_index :users, :auth0_id, unique: true
  end
end
