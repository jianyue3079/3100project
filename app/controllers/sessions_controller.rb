class SessionsController < ApplicationController
  rate_limit to: 15, within: 3.minutes, only: :create, with: -> {
    render "shared/error", locals: { message: "Too many sign-in attempts. Try again in a few minutes." }, status: :too_many_requests
  }

  def new
  end

  def create
    email, password = params.permit(:email, :password).values_at(:email, :password)
    user = User.authenticate_by(email: email.to_s, password: password.to_s)
    if user
      reset_session
      session[:user_id] = user.id
      redirect_to(user.staff? ? staff_items_path : root_path, status: :see_other)
    else
      flash.now[:alert] = "Email or password is incorrect."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, status: :see_other
  end
end
