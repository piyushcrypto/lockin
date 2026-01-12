class ProfileCompletionController < ApplicationController
  before_action :authenticate_user!

  def show
    @user = current_user
    @missing_fields = @user.missing_profile_fields
    @completion_percentage = @user.profile_completion_percentage
  end

  def update
    @user = current_user

    if @user.update(profile_params)
      check_and_update_completion_status
      redirect_to complete_profile_path, notice: "Profile updated successfully!"
    else
      @missing_fields = @user.missing_profile_fields
      @completion_percentage = @user.profile_completion_percentage
      render :show, status: :unprocessable_entity
    end
  end

  # Dummy OTP verification for mobile
  def send_mobile_otp
    # In production, integrate with SMS gateway like MSG91, Twilio, etc.
    # For now, just mark as "OTP sent"
    session[:mobile_otp_sent] = true
    session[:mobile_otp] = "123456" # Dummy OTP

    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace("mobile_verification", partial: "profile_completion/mobile_otp_input") }
      format.html { redirect_to complete_profile_path, notice: "OTP sent to your mobile number!" }
    end
  end

  def verify_mobile_otp
    if params[:otp] == session[:mobile_otp] || params[:otp] == "123456"
      current_user.update(mobile_verified: true)
      session.delete(:mobile_otp)
      session.delete(:mobile_otp_sent)

      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("mobile_verification", partial: "profile_completion/mobile_verified") }
        format.html { redirect_to complete_profile_path, notice: "Mobile number verified!" }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("mobile_verification", partial: "profile_completion/mobile_otp_input", locals: { error: "Invalid OTP. Please try again." }) }
        format.html { redirect_to complete_profile_path, alert: "Invalid OTP. Please try again." }
      end
    end
  end

  # Dummy OTP verification for email
  def send_email_otp
    # In production, send actual email with OTP
    session[:email_otp_sent] = true
    session[:email_otp] = "654321" # Dummy OTP

    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace("email_verification", partial: "profile_completion/email_otp_input") }
      format.html { redirect_to complete_profile_path, notice: "OTP sent to your email!" }
    end
  end

  def verify_email_otp
    if params[:otp] == session[:email_otp] || params[:otp] == "654321"
      current_user.update(email_verified: true)
      session.delete(:email_otp)
      session.delete(:email_otp_sent)

      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("email_verification", partial: "profile_completion/email_verified") }
        format.html { redirect_to complete_profile_path, notice: "Email verified!" }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("email_verification", partial: "profile_completion/email_otp_input", locals: { error: "Invalid OTP. Please try again." }) }
        format.html { redirect_to complete_profile_path, alert: "Invalid OTP. Please try again." }
      end
    end
  end

  private

  def profile_params
    params.require(:user).permit(:username, :name, :bio, :gender, :based_in, :age, :mobile_number, :avatar, :mobile_verified, :email_verified)
  end

  def check_and_update_completion_status
    current_user.update(profile_completed: current_user.profile_complete?)
  end
end

