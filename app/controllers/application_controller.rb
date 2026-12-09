class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception
  before_action :prevent_caching
  helper_method :current_user
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActionController::ParameterMissing, with: :invalid_form

  private

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def require_member
    require_role(:member?)
  end

  def require_role(role)
    return if current_user&.public_send(role)

    if current_user
      render "shared/error", locals: { message: "Access denied for your account." }, status: :forbidden
    else
      redirect_to login_path, alert: "Please sign in to continue.", status: :see_other
    end
  end

  def record_not_found
    render "shared/error", locals: { message: "This record is unavailable." }, status: :not_found
  end

  def invalid_form
    render "shared/error", locals: { message: "The form is incomplete." }, status: :bad_request
  end

  def prevent_caching
    response.headers["Cache-Control"] = "no-store"
  end
end
