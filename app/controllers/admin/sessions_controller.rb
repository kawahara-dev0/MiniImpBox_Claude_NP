class Admin::SessionsController < ApplicationController
  layout "application"

  def new
    redirect_to admin_suggestions_path if session[:admin_id]
  end

  def create
    admin = Admin.find_by(email: params[:email].to_s.downcase)
    if admin&.authenticate(params[:password])
      reset_session
      session[:admin_id]              = admin.id
      session[:admin_last_active_at]  = Time.current.to_i
      redirect_to admin_suggestions_path
    else
      flash.now[:alert] = "Invalid email or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to admin_login_path, notice: "You have been logged out."
  end
end
