class ProfilesController < ApplicationController
  before_action :set_user, only: [:show]
  before_action :authenticate_user!, only: [:edit, :update, :settings]
  before_action :set_current_user_profile, only: [:edit, :update, :settings]

  def show
    @trips = @user.trips.upcoming
  end

  def edit
  end

  def update
    if @user.update(profile_params)
      redirect_to profile_path(@user.username || @user.id), notice: "Profile updated!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def settings
    # Private settings page
  end

  private

  def set_user
    @user = User.find_by(username: params[:username]) || User.find(params[:username])
  end

  def set_current_user_profile
    @user = current_user
  end

  def profile_params
    params.require(:user).permit(:name, :username, :bio, :avatar, :based_in, :age, :gender, :mobile_number)
  end
end

