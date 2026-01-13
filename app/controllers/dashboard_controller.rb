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
    # Get all chats with unread counts using the User model method
    @chats_with_unread = current_user.chats_with_unread_counts
    
    # Sort by unread first, then by last message time
    @chats_with_unread = @chats_with_unread.sort_by do |chat_data|
      trip = chat_data[:trip]
      unread = chat_data[:unread_count]
      last_msg_time = trip.messages.maximum(:created_at) || trip.created_at
      # Unread chats first (negative unread count for desc), then by time
      [-unread, -last_msg_time.to_i]
    end
  end
end

