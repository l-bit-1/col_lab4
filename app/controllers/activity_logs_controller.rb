class ActivityLogsController < ApplicationController
  before_action :require_admin!

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Activity", :activity_logs_path

  def index
    @action_filter = params[:act].presence
    scope = ActivityLog.includes(:user).order(created_at: :desc)
    scope = scope.where(action: @action_filter) if @action_filter

    @pagy, @activity_logs = pagy(:offset, scope, limit: 25)
    @available_actions = ActivityLog.distinct.order(:action).pluck(:action)
  end
end
