class Message < ApplicationRecord
  belongs_to :user
  belongs_to :trip

  # Validations
  validates :content, presence: true, length: { maximum: 1000 }
  validate :user_is_trip_member

  # Scopes
  scope :recent, -> { order(created_at: :desc) }
  scope :chronological, -> { order(created_at: :asc) }

  # Callbacks
  after_create_commit :broadcast_message
  after_create_commit :notify_members

  private

  def user_is_trip_member
    unless trip&.user_is_member?(user)
      errors.add(:base, "You are not a member of this trip")
    end
  end

  def broadcast_message
    broadcast_append_to "trip_#{trip_id}_messages",
                        target: "messages",
                        partial: "messages/message",
                        locals: { message: self }
  end

  def notify_members
    NotificationBroadcaster.notify_new_message(self)
  end
end
