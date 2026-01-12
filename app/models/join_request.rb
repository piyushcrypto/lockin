class JoinRequest < ApplicationRecord
  belongs_to :user
  belongs_to :trip

  # Enums
  enum :status, { pending: 0, accepted: 1, rejected: 2 }, prefix: true

  # Validations
  validates :user_id, uniqueness: { scope: :trip_id, message: "You have already requested to join this trip" }
  validates :message, presence: true, length: { minimum: 10, maximum: 500 }
  validate :cannot_join_own_trip
  validate :trip_has_available_slots, on: :create

  # Scopes
  scope :pending, -> { where(status: :pending) }
  scope :accepted, -> { where(status: :accepted) }
  scope :rejected, -> { where(status: :rejected) }

  # Callbacks
  after_save :update_trip_people_count, if: :saved_change_to_status?

  private

  def cannot_join_own_trip
    if user_id == trip&.user_id
      errors.add(:base, "You cannot request to join your own trip")
    end
  end

  def trip_has_available_slots
    if trip && !trip.has_slots?
      errors.add(:base, "This trip has no available slots")
    end
  end

  def update_trip_people_count
    return unless trip

    if status_accepted? && status_before_last_save != "accepted"
      # Increment when newly accepted
      trip.increment!(:people_joined)
    elsif status_before_last_save == "accepted" && !status_accepted?
      # Decrement when removed from accepted (rejected or pending)
      trip.decrement!(:people_joined) if trip.people_joined > 1
    end
  end
end
