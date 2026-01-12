class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Active Storage
  has_one_attached :avatar

  # Associations
  has_many :trips, dependent: :destroy
  has_many :join_requests, dependent: :destroy
  has_many :requested_trips, through: :join_requests, source: :trip
  has_many :accepted_trips, -> { joins(:join_requests).where(join_requests: { status: :accepted }) }, through: :join_requests, source: :trip
  has_many :messages, dependent: :destroy

  # Enums
  enum :gender, { not_specified: 0, male: 1, female: 2, other: 3 }, prefix: true

  # Validations
  validates :username, uniqueness: true, allow_blank: true
  validates :mobile_number, format: { with: /\A[6-9]\d{9}\z/, message: "must be a valid 10-digit Indian mobile number" }, allow_blank: true

  # Profile completion check
  def profile_complete?
    avatar.attached? &&
      username.present? &&
      bio.present? &&
      gender.present? && !gender_not_specified? &&
      based_in.present? &&
      mobile_number.present? &&
      mobile_verified? &&
      email_verified?
  end

  # Weighted profile completion percentage:
  # Picture: 20%, Bio: 20%, Mobile OTP: 15%, Email OTP: 15%, Based In: 10%, Age: 10%, Gender: 10%
  def profile_completion_percentage
    total = 0
    total += 20 if avatar.attached?                          # Picture: 20%
    total += 20 if bio.present?                              # Bio: 20%
    total += 15 if mobile_verified?                          # Mobile OTP: 15%
    total += 15 if email_verified?                           # Email OTP: 15%
    total += 10 if based_in.present?                         # Based In: 10%
    total += 10 if age.present? && age > 0                   # Age: 10%
    total += 10 if gender.present? && !gender_not_specified? # Gender: 10%
    total
  end

  def missing_profile_fields
    missing = []
    missing << "Profile Picture" unless avatar.attached?
    missing << "Username" unless username.present?
    missing << "Bio" unless bio.present?
    missing << "Gender" if gender_not_specified? || gender.blank?
    missing << "Based in (Location)" unless based_in.present?
    missing << "Mobile Number" unless mobile_number.present?
    missing << "Mobile Verification" unless mobile_verified?
    missing << "Email Verification" unless email_verified?
    missing
  end

  # Methods
  def display_name
    name.presence || username.presence || email.split("@").first
  end

  def active_trips
    trips.active
  end

  def avatar_placeholder
    "https://api.dicebear.com/7.x/adventurer/svg?seed=#{id}"
  end

  def avatar_url_or_placeholder
    if avatar.attached?
      Rails.application.routes.url_helpers.rails_blob_url(avatar, only_path: true)
    else
      avatar_url.presence || avatar_placeholder
    end
  end

  # Placeholder for countries traveled (can be stored in DB later)
  def countries_traveled
    rand(5..50)
  end

  # Placeholder for rating (can be stored in DB later)
  def rating
    (4.0 + rand * 0.96).round(2)
  end

  # Placeholder for reviews count (can be stored in DB later)
  def reviews_count
    rand(5..150)
  end
end
