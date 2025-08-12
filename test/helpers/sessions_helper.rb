module SessionsHelper
  def sign_in(user)
    user_session = user.sessions.create!
    Current.session = user_session
    
    # For integration tests - just set Current.session
    # The authentication module will handle the rest
    user_session
  end

  def sign_out
    if Current.session
      Current.session.destroy
      Current.session = nil
    end
  end

  def signed_in?
    Current.session.present?
  end
end