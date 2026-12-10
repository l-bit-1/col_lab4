class SchedulesController < ApplicationController
  before_action :require_staff_or_admin!

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Schedules", :schedules_path

  def index
    @room_filter = params[:room].presence
    @lab_filter = params[:laboratory_id].presence
    @department_filter = params[:department_id].presence

    @rooms = Section.where.not(room: [ nil, "" ]).distinct.order(:room).pluck(:room)
    @laboratories = Laboratory.includes(:department).order(:name)
    @departments = Department.order(:name)

    scope = Section.includes(:laboratory, subject: { teacher: :department }).order(:name)
    scope = scope.where(room: @room_filter) if @room_filter
    scope = scope.where(laboratory_id: @lab_filter) if @lab_filter
    if @department_filter
      scope = scope.joins(subject: :teacher).where(teachers: { department_id: @department_filter })
    end

    @sections = scope.to_a
    @rooms_in_use = @sections.map(&:room).compact_blank.uniq.size
    @labs_in_use = @sections.map(&:laboratory_id).compact.uniq.size
    @bookings_by_location = @sections.group_by { |s| s.effective_location || "TBA" }.sort_by { |loc, _| loc }
  end
end
