class CreateTenants < ActiveRecord::Migration[8.0]
  def change
    create_table :tenants do |t|
      t.string :slug
      t.string :name
      t.string :plan
      t.string :status
      t.string :primary_color
      t.string :logo_url
      t.jsonb :domain_whitelist
      t.string :authtoken

      t.timestamps
    end
    add_index :tenants, :slug, unique: true
  end
end
