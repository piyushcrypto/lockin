class DashboardController < ApplicationController
  before_action :authenticate_user!

  # My Trips (trips I created)
  def my_trips
    @trips = current_user.trips.order(created_at: :desc)
  end

  # My Applications (trips I've applied to)
  def applications
    @pending_requests = current_user.join_requests.pending.includes(trip: :user)
    @accepted_requests = current_user.join_requests.accepted.includes(trip: :user)
    @rejected_requests = current_user.join_requests.rejected.includes(trip: :user)
  end

  # Inbox (chats for my accepted trips)
  def inbox
    # Trips I created
    my_created_trips = current_user.trips.joins(:messages).distinct

    # Trips I'm accepted into
    accepted_trip_ids = current_user.join_requests.accepted.pluck(:trip_id)
    accepted_trips = Trip.where(id: accepted_trip_ids)

    # Combine and order by last message
    @chats = (my_created_trips + accepted_trips).uniq.sort_by do |trip|
      trip.messages.maximum(:created_at) || trip.created_at
    end.reverse
  end
end

