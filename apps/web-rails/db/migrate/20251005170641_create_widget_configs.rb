class CreateWidgetConfigs < ActiveRecord::Migration[8.0]
  def change
    create_table :widget_configs do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :bubble_text
      t.string :position
      t.string :primary_color
      t.string :secondary_color
      t.jsonb :theme

      t.timestamps
    end
  end
end
