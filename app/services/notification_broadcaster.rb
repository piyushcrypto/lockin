# frozen_string_literal: true

class NotificationBroadcaster
  # Broadcast updated request count to trip owner
  def self.broadcast_requests_count(user)
    count = user.pending_requests_count
    ActionCable.server.broadcast(
      "notifications_#{user.id}",
      { type: "requests_count", count: count }
    )
  end

  # Broadcast updated messages count to a user
  def self.broadcast_messages_count(user)
    count = user.total_unread_messages_count
    ActionCable.server.broadcast(
      "notifications_#{user.id}",
      { type: "messages_count", count: count }
    )
  end

  # Broadcast all notification counts to a user
  def self.broadcast_all_counts(user)
    ActionCable.server.broadcast(
      "notifications_#{user.id}",
      {
        type: "all_counts",
        requests_count: user.pending_requests_count,
        messages_count: user.total_unread_messages_count
      }
    )
  end

  # Call this when a new message is sent to notify all trip members except sender
  def self.notify_new_message(message)
    trip = message.trip
    sender = message.user

    # Notify the host (if not the sender)
    if trip.user != sender
      broadcast_messages_count(trip.user)
    end

    # Notify all accepted members (except sender)
    trip.accepted_members.where.not(id: sender.id).find_each do |member|
      broadcast_messages_count(member)
    end
  end

  # Call this when a join request is created/updated
  def self.notify_join_request_change(join_request)
    # Notify the trip owner about pending requests change
    broadcast_requests_count(join_request.trip.user)
  end
end

