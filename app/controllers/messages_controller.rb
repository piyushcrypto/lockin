class MessagesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_trip
  before_action :authorize_member!

  # GET /trips/:trip_id/chat
  def index
    @messages = @trip.messages.includes(:user).chronological
    @message = @trip.messages.build
    
    # Mark messages as read when viewing the chat
    ChatReadReceipt.mark_as_read!(current_user, @trip)
  end

  # POST /trips/:trip_id/messages
  def create
    @message = @trip.messages.build(message_params)
    @message.user = current_user

    respond_to do |format|
      if @message.save
        format.turbo_stream
        format.html { redirect_to trip_chat_path(@trip) }
      else
        format.turbo_stream { render turbo_stream: turbo_stream.replace("message_form", partial: "messages/form", locals: { trip: @trip, message: @message }) }
        format.html { redirect_to trip_chat_path(@trip), alert: @message.errors.full_messages.join(", ") }
      end
    end
  end

  private

  def set_trip
    @trip = Trip.find(params[:trip_id])
  end

  def authorize_member!
    unless @trip.user_is_member?(current_user)
      redirect_to trips_path, alert: "You must be a member of this trip to access the chat."
    end
  end

  def message_params
    params.require(:message).permit(:content)
  end
end

