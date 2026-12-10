class AccountsController < ApplicationController
  add_breadcrumb "Home", :root_path
  add_breadcrumb "Account", :account_path

  def show
  end

  def update_password
    unless current_user.authenticate(params[:current_password].to_s)
      redirect_to account_path, alert: "Current password is incorrect.", status: :see_other
      return
    end

    if params[:password].to_s != params[:password_confirmation].to_s
      redirect_to account_path, alert: "New password and confirmation do not match.", status: :see_other
      return
    end

    if current_user.update(password: params[:password], password_confirmation: params[:password_confirmation])
      ActivityLog.record!(
        user: current_user,
        action: "changed_password",
        summary: "#{current_user.email} updated their password",
        target: current_user
      )
      redirect_to account_path, notice: "Your password has been updated.", status: :see_other
    else
      redirect_to account_path, alert: current_user.errors.full_messages.to_sentence, status: :see_other
    end
  end
end
