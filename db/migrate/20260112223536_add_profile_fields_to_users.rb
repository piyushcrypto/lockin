class AddProfileFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :mobile_number, :string
    add_column :users, :based_in, :string
    add_column :users, :mobile_verified, :boolean, default: false
    add_column :users, :email_verified, :boolean, default: false
    add_column :users, :profile_completed, :boolean, default: false

    add_index :users, :mobile_number, unique: true, where: "mobile_number IS NOT NULL"
  end
end
