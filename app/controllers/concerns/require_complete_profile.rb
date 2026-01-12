module RequireCompleteProfile
  extend ActiveSupport::Concern

  private

  def require_complete_profile
    return unless user_signed_in?
    
    unless current_user.profile_complete?
      redirect_to complete_profile_path and return
    end
  end
end

