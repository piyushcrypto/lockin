class AddImageSourceToTrips < ActiveRecord::Migration[8.1]
  def change
    add_column :trips, :image_source, :integer, default: 0
    add_column :trips, :template_image, :string
  end
end
