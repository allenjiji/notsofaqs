# frozen_string_literal: true

class CreateWaitlist < ActiveRecord::Migration[8.0]
  def change
    create_table :waitlist do |t|
      t.string :email, null: false
      t.string :user_agent
      t.string :ip_address
      t.text :browser_details

      t.timestamps
    end

    add_index :waitlist, :email
    add_index :waitlist, :created_at
  end
end
