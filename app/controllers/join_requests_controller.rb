class JoinRequestsController < ApplicationController
  include RequireCompleteProfile
  
  before_action :authenticate_user!
  before_action :set_trip, only: [:create]
  before_action :set_join_request, only: [:accept, :reject, :destroy]
  before_action :authorize_host!, only: [:accept, :reject]
  before_action :require_complete_profile, only: [:create]

  # POST /trips/:trip_id/join_requests
  def create
    @join_request = @trip.join_requests.build(join_request_params)
    @join_request.user = current_user

    if @join_request.save
      redirect_to @trip
    else
      redirect_to @trip, alert: @join_request.errors.full_messages.join(", ")
    end
  end

  # PATCH /join_requests/:id/accept
  def accept
    @join_request.status_accepted!
    
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace("join_request_#{@join_request.id}", partial: "join_requests/join_request", locals: { join_request: @join_request }) }
      format.html { redirect_to manage_trip_path(@join_request.trip), notice: "Request accepted!" }
    end
  end

  # PATCH /join_requests/:id/reject
  def reject
    @join_request.status_rejected!
    
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace("join_request_#{@join_request.id}", partial: "join_requests/join_request", locals: { join_request: @join_request }) }
      format.html { redirect_to manage_trip_path(@join_request.trip), notice: "Request rejected." }
    end
  end

  # DELETE /join_requests/:id
  def destroy
    trip = @join_request.trip
    
    # Only the applicant can cancel their own request
    if @join_request.user == current_user
      @join_request.destroy
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("join_button_#{trip.id}", partial: "trips/join_button", locals: { trip: trip }) }
        format.html { redirect_to trip, notice: "Request cancelled." }
      end
    else
      redirect_to trip, alert: "You cannot cancel this request."
    end
  end

  private

  def set_trip
    @trip = Trip.find(params[:trip_id])
  end

  def set_join_request
    @join_request = JoinRequest.find(params[:id])
  end

  def authorize_host!
    unless @join_request.trip.host?(current_user)
      redirect_to root_path, alert: "You are not authorized to perform this action."
    end
  end

  def join_request_params
    params.require(:join_request).permit(:message)
  end
end

