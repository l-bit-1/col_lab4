class UsersController < ApplicationController
  before_action :require_admin!

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Users", :users_path

  def index
    @role_filter = params[:role].presence
    @users = User.includes(:student).order(:role, :email)
    @users = @users.where(role: @role_filter) if @role_filter && User.roles.key?(@role_filter)

    @role_counts = User.group(:role).count
    @students_without_account = Student.where(user_id: nil).count
  end

  def new
    @user = User.new(role: "staff")
  end

  def create
    @user = User.new(user_params)

    if @user.save
      ActivityLog.record!(
        user: current_user,
        action: "created",
        summary: "Created #{@user.role} account #{@user.email}",
        target: @user
      )
      redirect_to users_path, notice: "Account #{@user.email} (#{@user.role}) created."
    else
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    user = User.find(params.expect(:id))

    if user == current_user
      redirect_to users_path, alert: "You cannot delete your own active account.", status: :see_other
      return
    end

    email = user.email
    role = user.role
    user.destroy!

    ActivityLog.record!(
      user: current_user,
      action: "deleted",
      summary: "Deleted #{role} account #{email}"
    )
    redirect_to users_path, notice: "Account #{email} was deleted.", status: :see_other
  end

  def generate_missing_student_accounts
    missing = Student.where(user_id: nil).to_a
    created_count = 0

    missing.each do |student|
      StudentAccountGenerator.create_for!(student)
      created_count += 1
    end

    if created_count > 0
      ActivityLog.record!(
        user: current_user,
        action: "generated_accounts",
        summary: "Generated #{created_count} missing student login #{'account'.pluralize(created_count)}"
      )
      redirect_to users_path, notice: "Generated #{created_count} student login #{'account'.pluralize(created_count)} (default password: #{StudentAccountGenerator::DEFAULT_PASSWORD}).", status: :see_other
    else
      redirect_to users_path, notice: "All students already have linked login accounts.", status: :see_other
    end
  end

  private

  def user_params
    params.expect(user: [ :email, :password, :password_confirmation, :role ])
  end
end
