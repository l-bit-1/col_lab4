class SectionsController < ApplicationController
  before_action :require_admin!, except: %i[index show bulk_enroll batch_grades export attendance]
  before_action :require_staff_or_admin!, only: %i[bulk_enroll batch_grades export attendance]
  before_action :set_section, only: %i[show edit update destroy bulk_enroll batch_grades export attendance]

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Sections", :sections_path

  # GET /sections or /sections.json
  def index
    @sections =
      if current_user.student?
        current_user.student ? current_user.student.sections.includes(:classlists, :laboratory, subject: :teacher).distinct : Section.none
      else
        Section.includes(:classlists, :laboratory, subject: :teacher)
      end
  end

  # GET /sections/1 or /sections/1.json
  def show
    add_breadcrumb @section.name, section_path(@section)
    @enrollments = @section.classlists.includes(:student).joins(:student).order("students.name")

    unless current_user.student?
      @available_students = Student.includes(:department).where.not(id: @section.student_ids).order(:name)
      @sibling_sections = Section.where(subject_id: @section.subject_id).where.not(id: @section.id).order(:name)
    end
  end

  # GET /sections/1/attendance
  def attendance
    add_breadcrumb @section.name, section_path(@section)
    add_breadcrumb "Attendance Sheet", attendance_section_path(@section)
    @enrollments = @section.classlists.includes(:student).joins(:student).order("students.name")
  end

  # PATCH /sections/1/batch_grades
  def batch_grades
    grades_param = params[:grades]
    if grades_param.blank?
      redirect_to @section, alert: "No grades were submitted.", status: :see_other
      return
    end

    updated_count = 0
    errors = []

    @section.classlists.includes(:student).each do |cl|
      next unless grades_param.key?(cl.id.to_s)

      new_grade = grades_param[cl.id.to_s].to_s.strip.presence
      next if cl.grade == new_grade

      if cl.update(grade: new_grade)
        updated_count += 1
      else
        errors << "#{cl.student&.name}: #{cl.errors.full_messages.to_sentence}"
      end
    end

    if updated_count > 0
      ActivityLog.record!(
        user: current_user,
        action: "graded",
        summary: "Saved #{updated_count} #{'grade'.pluralize(updated_count)} in #{@section.display_name}",
        target: @section
      )
    end

    if errors.any?
      redirect_to @section, alert: "Saved #{updated_count}. Errors: #{errors.first(2).join(' | ')}", status: :see_other
    elsif updated_count > 0
      redirect_to @section, notice: "Saved #{updated_count} #{'grade'.pluralize(updated_count)} for #{@section.name}.", status: :see_other
    else
      redirect_to @section, notice: "No grade changes to save.", status: :see_other
    end
  end

  # POST /sections/1/bulk_enroll
  def bulk_enroll
    student_ids = Array(params[:student_ids]).reject(&:blank?).uniq
    if student_ids.empty?
      redirect_to @section, alert: "Select at least one student to enroll.", status: :see_other
      return
    end

    enrolled = []
    errors = []

    Student.where(id: student_ids).order(:name).each do |student|
      cl = Classlist.new(section: @section, student: student)
      if cl.save
        enrolled << student.name
      else
        errors << "#{student.name}: #{cl.errors.full_messages.to_sentence}"
      end
    end

    if enrolled.any?
      ActivityLog.record!(
        user: current_user,
        action: "enrolled",
        summary: "Bulk-enrolled #{enrolled.size} #{'student'.pluralize(enrolled.size)} into #{@section.display_name}",
        target: @section
      )
    end

    if errors.any?
      msg = "Enrolled #{enrolled.size} #{'student'.pluralize(enrolled.size)}. Skipped #{errors.size}: #{errors.first(2).join(' | ')}"
      redirect_to @section, alert: msg, status: :see_other
    else
      redirect_to @section, notice: "Enrolled #{enrolled.size} #{'student'.pluralize(enrolled.size)} into #{@section.name}.", status: :see_other
    end
  end

  # GET /sections/1/export.csv
  def export
    send_data CsvExporter.section_roster(@section),
              filename: "section-#{@section.name.to_s.parameterize}-roster-#{Date.current}.csv",
              type: "text/csv; charset=utf-8"
  end

  # GET /sections/new
  def new
    @section = Section.new
  end

  # GET /sections/1/edit
  def edit
  end

  # POST /sections or /sections.json
  def create
    @section = Section.new(section_params)

    respond_to do |format|
      if @section.save
        ActivityLog.record!(
          user: current_user,
          action: "created",
          summary: "Created section #{@section.display_name}",
          target: @section
        )
        format.html { redirect_to @section, notice: "Section was successfully created." }
        format.json { render :show, status: :created, location: @section }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @section.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /sections/1 or /sections/1.json
  def update
    respond_to do |format|
      if @section.update(section_params)
        ActivityLog.record!(
          user: current_user,
          action: "updated",
          summary: "Updated section #{@section.display_name}",
          target: @section
        )
        format.html { redirect_to @section, notice: "Section was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @section }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @section.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /sections/1 or /sections/1.json
  def destroy
    label = @section.display_name
    @section.destroy!

    ActivityLog.record!(
      user: current_user,
      action: "deleted",
      summary: "Deleted section #{label}"
    )

    respond_to do |format|
      format.html { redirect_to sections_path, notice: "Section was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private

  def set_section
    if current_user.student?
      @section = current_user.student&.sections&.find_by(id: params[:id])
      raise ActiveRecord::RecordNotFound unless @section
    else
      @section = Section.find(params.expect(:id))
    end
  end

  def section_params
    params.expect(
      section: [
        :name,
        :room,
        :timeslot,
        :subject_id,
        :max_capacity,
        :laboratory_id
      ]
    )
  end
end
