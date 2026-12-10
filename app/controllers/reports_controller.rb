class ReportsController < ApplicationController
  before_action :require_admin!

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Reports", :reports_path

  def index
    @departments = Department.includes(:students, :teachers, :laboratories).order(:name)
    @teachers = Teacher.includes(:department, :subjects).order(:name)
    @sections = Section.includes(:subject, :laboratory).order(:name)

    @total_students = Student.count
    @total_tuition = Student.sum(:tuition_fee).to_f
    @total_payroll = @teachers.sum(&:monthly_salary).to_f
    @total_enrollments = Classlist.count
    @total_units_enrolled = Student.sum(:number_of_units).to_i

    @program_counts = Student.where.not(program: [ nil, "" ]).group(:program).order("count_all DESC").count
    @year_level_counts = Student.where.not(year_level: nil).group(:year_level).order(:year_level).count
    @recent_logs = ActivityLog.recent(12)
  end

  def payroll
    teachers = Teacher.includes(:department, :subjects).order(:name)
    send_data CsvExporter.teacher_payroll(teachers),
              filename: "teacher-payroll-#{Date.current}.csv",
              type: "text/csv; charset=utf-8"
  end
end
