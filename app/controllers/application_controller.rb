class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :find_session_user
  before_action :load_layout_data

  private

  def find_session_user
    @session_user = User.find_by(id: session[:user]) if session[:user]
  end

  def load_layout_data
    @site_info = SiteInfo.default
    @cart_count = @session_user ? @session_user.cart_items.sum(:quantity) : 0
  end

  def require_login
    return if @session_user.present?

    flash[:alert] = "A művelet elvégzéséhez bejelentkezés szükséges!"
    redirect_to login_path
  end

  def require_admin
    return if @session_user&.admin?

    flash[:alert] = "Ez a funkció csak adminisztrátorok számára érhető el!"
    redirect_to(@session_user ? root_path : login_path)
  end
end
