class CreateKbSources < ActiveRecord::Migration[8.0]
  def change
    create_table :kb_sources do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :kind
      t.text :url
      t.string :filename
      t.string :status
      t.datetime :last_ingested_at
      t.text :error
      t.jsonb :metadata

      t.timestamps
    end
  end
end
