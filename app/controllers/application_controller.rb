class ApplicationController < ActionController::Base
  skip_before_action :verify_authenticity_token

  helper_method :current_user, :logged_in?

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end

  def logged_in?
    current_user.present?
  end

  def require_login
    unless logged_in?
      redirect_to login_path, alert: "Faça login para continuar."
    end
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path, alert: "Acesso negado."
    end
  end
end
