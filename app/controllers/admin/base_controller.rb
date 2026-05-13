class Admin::BaseController < ApplicationController
  layout "admin"
  before_action :require_admin

  SESSION_TIMEOUT = 8.hours

  private

  def require_admin
    unless session[:admin_id]
      redirect_to admin_login_path and return
    end

    last_active = session[:admin_last_active_at]
    if last_active.nil? || Time.at(last_active) < SESSION_TIMEOUT.ago
      reset_session
      redirect_to admin_login_path, alert: "Your session has expired. Please log in again."
      return
    end

    session[:admin_last_active_at] = Time.current.to_i
  end

  def current_admin
    @current_admin ||= Admin.find_by(id: session[:admin_id])
  end
  helper_method :current_admin
end
