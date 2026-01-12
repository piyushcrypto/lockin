class TripsController < ApplicationController
  include RequireCompleteProfile
  
  before_action :authenticate_user!
  before_action :set_trip, only: [:show, :edit, :update, :destroy, :manage]
  before_action :authorize_user!, only: [:edit, :update, :destroy, :manage]
  before_action :require_complete_profile, only: [:new, :create]

  def index
    @trips = Trip.includes(:user).upcoming.with_slots
    @trips = filter_trips(@trips)
  end

  def show
  end

  def new
    @trip = current_user.trips.build
  end

  def create
    @trip = current_user.trips.build(trip_params)
    @trip.people_joined = 1

    if @trip.save
      redirect_to @trip, notice: "Trip created successfully! 🎉"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @trip.update(trip_params)
      redirect_to @trip, notice: "Trip updated successfully!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @trip.destroy
    redirect_to trips_path, notice: "Trip deleted."
  end

  # Host dashboard to manage join requests
  def manage
    @pending_requests = @trip.join_requests.pending.includes(:user)
    @accepted_requests = @trip.join_requests.accepted.includes(:user)
    @rejected_requests = @trip.join_requests.rejected.includes(:user)
  end

  private

  def set_trip
    @trip = Trip.find(params[:id])
  end

  def authorize_user!
    redirect_to trips_path, alert: "Not authorized." unless @trip.user == current_user
  end

  def trip_params
    params.require(:trip).permit(
      :title, :description, :location, :start_date, :mode_of_travel,
      :max_people, :private_car, :preferred_gender, :trip_duration,
      :budget_per_person, :budget_tier, :sponsoring, :image_url,
      :image_source, :template_image, :cover_image
    )
  end

  def filter_trips(trips)
    # Location search (case-insensitive partial match)
    if params[:location].present?
      trips = trips.where("LOWER(location) LIKE ?", "%#{params[:location].downcase}%")
    end

    # Date range filter
    if params[:start_date].present?
      trips = trips.where("start_date >= ?", params[:start_date])
    end
    if params[:end_date].present?
      trips = trips.where("start_date <= ?", params[:end_date])
    end

    # Budget tier filter (supports multiple selections)
    if params[:budget_tier].present?
      budget_tiers = Array(params[:budget_tier]).reject(&:blank?)
      trips = trips.where(budget_tier: budget_tiers) if budget_tiers.any?
    end

    # Gender preference filter
    if params[:gender].present?
      trips = trips.where(preferred_gender: params[:gender])
    end

    # Sponsored trips only
    if params[:sponsored] == "true"
      trips = trips.where(sponsoring: true)
    end

    # Private car filter
    if params[:private_car] == "true"
      trips = trips.where(private_car: true)
    end

    # Sorting (use reorder to override any existing order from scopes)
    case params[:sort]
    when "starting_soon"
      trips.reorder(start_date: :asc)
    when "price_asc"
      trips.reorder(budget_per_person: :asc)
    when "price_desc"
      trips.reorder(budget_per_person: :desc)
    when "newest"
      trips.reorder(created_at: :desc)
    else
      trips.reorder(created_at: :desc) # Default: newest first
    end
  end
end

