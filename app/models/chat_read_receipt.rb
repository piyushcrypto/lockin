# frozen_string_literal: true

class ChatReadReceipt < ApplicationRecord
  belongs_to :user
  belongs_to :trip

  validates :user_id, uniqueness: { scope: :trip_id }
  validates :last_read_at, presence: true

  # Update or create read receipt for a user viewing a trip chat
  def self.mark_as_read!(user, trip)
    receipt = find_or_initialize_by(user: user, trip: trip)
    receipt.update!(last_read_at: Time.current)
    receipt
  end

  # Get unread message count for a user in a trip
  def self.unread_count_for(user, trip)
    receipt = find_by(user: user, trip: trip)
    last_read = receipt&.last_read_at || Time.at(0)
    
    trip.messages.where("created_at > ? AND user_id != ?", last_read, user.id).count
  end
end

