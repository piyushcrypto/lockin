class Trip < ApplicationRecord
  belongs_to :user
  has_many :join_requests, dependent: :destroy
  has_one_attached :cover_image
  has_many :applicants, through: :join_requests, source: :user
  has_many :accepted_members, -> { joins(:join_requests).where(join_requests: { status: :accepted }) }, through: :join_requests, source: :user
  has_many :messages, dependent: :destroy
  has_many :chat_read_receipts, dependent: :destroy

  # Enums
  enum :preferred_gender, { any: 0, male: 1, female: 2 }, prefix: true
  enum :budget_tier, { budget: 0, economy: 1, comfortable: 2, lavish: 3 }, prefix: true
  enum :image_source, { use_profile: 0, upload: 1, template: 2 }, prefix: true

  # Template images available
  TEMPLATE_IMAGES = [
    { name: "Mountains", file: "mountains.svg", emoji: "🏔️" },
    { name: "Beach", file: "beach.svg", emoji: "🏖️" },
    { name: "Forest", file: "forest.svg", emoji: "🌲" }
  ].freeze

  # Validations
  validates :title, presence: true, length: { maximum: 100 }
  validates :location, presence: true
  validates :start_date, presence: true
  validates :trip_duration, numericality: { greater_than: 0 }
  validates :people_joined, numericality: { greater_than: 0 }
  validates :max_people, numericality: { greater_than: 0 }

  # Scopes
  scope :upcoming, -> { where("start_date >= ?", Date.current).order(start_date: :asc) }
  scope :active, -> { where("start_date >= ?", Date.current) }
  scope :with_slots, -> { where("max_people > people_joined") }

  # Methods
  def slots_left
    max_people - people_joined
  end

  def has_slots?
    slots_left > 0
  end

  def end_date
    start_date + trip_duration.days
  end

  def date_range
    if trip_duration == 1
      start_date.strftime("%b %d, %Y")
    else
      "#{start_date.strftime("%b %d")} - #{end_date.strftime("%b %d, %Y")}"
    end
  end

  # Travel mode options
  TRAVEL_MODES = ["Train", "Flight", "Roadtrip", "Bus", "Bike", "Any"].freeze

  # Join request helpers
  def pending_requests
    join_requests.pending
  end

  def pending_requests_count
    join_requests.pending.count
  end

  def user_request_status(user)
    return nil unless user
    join_requests.find_by(user: user)&.status
  end

  def user_has_requested?(user)
    return false unless user
    join_requests.exists?(user: user)
  end

  def user_is_member?(user)
    return false unless user
    user_id == user.id || join_requests.accepted.exists?(user: user)
  end

  def host?(user)
    user_id == user&.id
  end

  # Returns the image to display based on image_source
  def display_image_url
    case image_source
    when "use_profile"
      nil # Will fall back to user avatar in view
    when "upload"
      cover_image.attached? ? cover_image : nil
    when "template"
      template_image.present? ? ActionController::Base.helpers.asset_path("templates/#{template_image}") : nil
    else
      image_url.presence
    end
  end

  def uses_profile_image?
    image_source_use_profile?
  end

  def uses_uploaded_image?
    image_source_upload? && cover_image.attached?
  end

  def uses_template_image?
    image_source_template? && template_image.present?
  end
end
