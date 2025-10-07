class CreateApiKeys < ActiveRecord::Migration[8.0]
  def change
    create_table :api_keys do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :public_key
      t.string :secret_digest
      t.string :status
      t.datetime :last_used_at

      t.timestamps
    end
    add_index :api_keys, :public_key
  end
end
