class CreateTrips < ActiveRecord::Migration[8.1]
  def change
    create_table :trips do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.string :location, null: false
      t.date :start_date, null: false
      t.string :mode_of_travel, default: "Any"
      t.integer :people_joined, default: 1
      t.integer :max_people, default: 4
      t.boolean :private_car, default: false
      t.integer :preferred_gender, default: 0
      t.integer :trip_duration, default: 1
      t.integer :budget_per_person
      t.integer :budget_tier, default: 0
      t.boolean :sponsoring, default: false
      t.string :image_url

      t.timestamps
    end

    add_index :trips, :location
    add_index :trips, :start_date
    add_index :trips, :budget_tier
  end
end
