class CreateJoinRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :join_requests do |t|
      t.references :user, null: false, foreign_key: true
      t.references :trip, null: false, foreign_key: true
      t.integer :status, default: 0, null: false
      t.text :message

      t.timestamps
    end

    # Ensure a user can only send one request per trip
    add_index :join_requests, [:user_id, :trip_id], unique: true
    add_index :join_requests, :status
  end
end
