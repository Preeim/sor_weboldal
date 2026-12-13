module ApplicationHelper
  def logged_in?
    session[:user].present? && @session_user.present?
  end

  def is_admin?
    logged_in? && @session_user.admin?
  end

  def is_registered?
    logged_in? && @session_user.registered?
  end
end
