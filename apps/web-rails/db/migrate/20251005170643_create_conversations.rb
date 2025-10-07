class CreateConversations < ActiveRecord::Migration[8.0]
  def change
    create_table :conversations do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :source
      t.string :user_session_id
      t.string :pubkey_used

      t.timestamps
    end
  end
end
