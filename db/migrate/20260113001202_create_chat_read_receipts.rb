class CreateChatReadReceipts < ActiveRecord::Migration[8.1]
  def change
    create_table :chat_read_receipts do |t|
      t.references :user, null: false, foreign_key: true
      t.references :trip, null: false, foreign_key: true
      t.datetime :last_read_at, null: false, default: -> { 'CURRENT_TIMESTAMP' }

      t.timestamps
    end

    add_index :chat_read_receipts, [:user_id, :trip_id], unique: true
  end
end
