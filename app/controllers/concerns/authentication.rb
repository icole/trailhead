module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :require_authentication
    helper_method :authenticated?
  end

  class_methods do
    def allow_unauthenticated_access(**options)
      skip_before_action :require_authentication, **options
    end
  end

  private
    def authenticated?
      resume_session
    end

    def require_authentication
      resume_session || request_authentication
    end

    def resume_session
      return Current.user if Current.user
      user = find_user_by_session
      Current.user = user if user
      user
    end

    def find_user_by_session
      User.find_by(id: session[:user_id]) if session[:user_id]
    end

    def request_authentication
      session[:return_to_after_authenticating] = request.url
      redirect_to new_session_path
    end

    def after_authentication_url
      session.delete(:return_to_after_authenticating) || root_path
    end

    def start_new_session_for(user)
      # For simplified app, we'll just set the user in session
      session[:user_id] = user.id
      # Current.user will be set automatically when resume_session is called
    end

    def terminate_session
      session.delete(:user_id)
      Current.reset
      cookies.delete(:session_id)
    end
end
