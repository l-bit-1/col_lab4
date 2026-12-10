class StudentsController < ApplicationController
  before_action :require_admin!, except: %i[index show search cor export grades calendar]
  before_action :require_staff_or_admin!, only: %i[export]
  before_action :set_student, only: %i[show edit update destroy create_account reset_password cor grades calendar]

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Students", :students_path

  # GET /students or /students.json
  def index
    if current_user.student?
      return redirect_to(root_path, alert: "No student profile is linked to your account.") unless current_user.student
      return redirect_to student_path(current_user.student)
    end

    @departments = Department.order(:name)
    @programs = Student.where.not(program: [ nil, "" ]).distinct.order(:program).pluck(:program)
    @sort = params[:sort].presence || "name_asc"
    @q = Student.ransack(params[:q])

    scope = @q.result(distinct: true)
              .includes(:department, :sections, :user)
              .order(student_order_clause(@sort))

    @pagy, @students = pagy(:offset, scope, limit: 10)
  end

  # GET /students/export.csv
  def export
    @q = Student.ransack(params[:q])
    records = @q.result(distinct: true)
                .includes(:department, :user, classlists: { section: :subject })
                .order(student_order_clause(params[:sort]))

    send_data CsvExporter.students(records, include_tuition: admin?),
              filename: "students-#{Date.current}.csv",
              type: "text/csv; charset=utf-8"
  end

  # POST /students/import
  def import
    file = params[:file]
    if file.blank?
      redirect_to students_path, alert: "Please choose a CSV file to import.", status: :see_other
      return
    end

    result = StudentCsvImporter.import(file, default_department_id: params[:default_department_id])
    created_count = result[:created].size

    if created_count > 0
      ActivityLog.record!(
        user: current_user,
        action: "imported",
        summary: "Imported #{created_count} #{'student'.pluralize(created_count)} from CSV"
      )
    end

    if result[:errors].any?
      summary = "Imported #{created_count} #{'student'.pluralize(created_count)}. #{result[:errors].size} #{'row'.pluralize(result[:errors].size)} skipped: #{result[:errors].first(3).join(' ')}"
      redirect_to students_path, alert: summary, status: :see_other
    else
      redirect_to students_path, notice: "Successfully imported #{created_count} #{'student'.pluralize(created_count)} with auto-generated logins.", status: :see_other
    end
  end

  # GET /students/1 or /students/1.json
  def show
    add_breadcrumb @student.name, student_path(@student)

    @enrollments = @student.classlists.includes(section: [ :laboratory, { subject: { teacher: :department } } ])
    @timetable_sections = @enrollments.map(&:section).compact
    @my_instructors = @timetable_sections.map { |s| s.subject&.teacher }.compact.uniq.sort_by(&:name)
    @standing = @student.academic_standing

    unless current_user.student?
      @classlist = Classlist.new(student: @student)
      @available_sections = Section
        .includes(:subject, :laboratory)
        .where.not(id: @student.section_ids)
        .order(:name)
    end
  end

  # GET /students/1/cor
  def cor
    add_breadcrumb @student.name, student_path(@student)
    add_breadcrumb "Certificate of Registration", cor_student_path(@student)
    @enrollments = @student.classlists.includes(section: [ :laboratory, { subject: :teacher } ])
  end

  # GET /students/1/grades
  def grades
    add_breadcrumb @student.name, student_path(@student)
    add_breadcrumb "Grade Report", grades_student_path(@student)
    @enrollments = @student.classlists.includes(section: { subject: :teacher })
    @gpa = @student.gpa
    @standing = @student.academic_standing
  end

  # GET /students/1/calendar.ics
  def calendar
    sections = @student.sections.includes(:laboratory, subject: :teacher).distinct
    send_data TimetableIcsExporter.generate(sections, calendar_name: "#{@student.name} · myADNU Schedule"),
              filename: "schedule-#{@student.name.to_s.parameterize}.ics",
              type: "text/calendar; charset=utf-8"
  end

  # GET /students/search?q=a
  def search
    return render(json: []) if current_user.student?

    q = params[:q].to_s.strip
    return render(json: []) if q.blank?

    starts   = Student.ransack(name_start: q).result.order(:name).limit(10).to_a
    contains = Student.ransack(name_cont: q).result
                      .where.not(id: starts.map(&:id))
                      .order(:name).limit(5).to_a

    render json: starts.map   { |s| student_item(s, "starts") } +
                 contains.map { |s| student_item(s, "contains") }
  end

  # GET /students/new
  def new
    @student = Student.new
  end

  # GET /students/1/edit
  def edit
  end

  # POST /students or /students.json
  def create
    @student = Student.new(student_params)

    respond_to do |format|
      if @student.save
        ActivityLog.record!(
          user: current_user,
          action: "created",
          summary: "Added student #{@student.name} (#{@student.program.presence || 'Unassigned program'})",
          target: @student
        )

        notice =
          if @student.user.present?
            "Student was successfully created. Login: #{@student.user.email} (Password: #{StudentAccountGenerator::DEFAULT_PASSWORD})"
          else
            "Student was successfully created."
          end

        format.html { redirect_to @student, notice: notice }
        format.json { render :show, status: :created, location: @student }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @student.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /students/1 or /students/1.json
  def update
    respond_to do |format|
      if @student.update(student_params)
        ActivityLog.record!(
          user: current_user,
          action: "updated",
          summary: "Updated student profile for #{@student.name}",
          target: @student
        )
        format.html { redirect_to @student, notice: "Student was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @student }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @student.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /students/1 or /students/1.json
  def destroy
    student_name = @student.name
    @student.destroy!

    ActivityLog.record!(
      user: current_user,
      action: "deleted",
      summary: "Deleted student #{student_name}"
    )

    respond_to do |format|
      format.html { redirect_to students_path, notice: "Student was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  def create_account
    if @student.user.present?
      redirect_to @student, alert: "This student already has an account."
      return
    end

    user = User.new(user_account_params.merge(role: "student"))

    User.transaction do
      user.save!
      @student.update!(user: user)
    end

    ActivityLog.record!(
      user: current_user,
      action: "created",
      summary: "Created login account #{user.email} for #{@student.name}",
      target: @student
    )

    redirect_to @student, notice: "Student account created successfully."
  rescue ActiveRecord::RecordInvalid => e
    redirect_to @student, alert: e.record.errors.full_messages.to_sentence
  end

  def reset_password
    unless @student.user.present?
      redirect_to @student, alert: "This student does not have a linked login account yet.", status: :see_other
      return
    end

    @student.user.update!(
      password: StudentAccountGenerator::DEFAULT_PASSWORD,
      password_confirmation: StudentAccountGenerator::DEFAULT_PASSWORD
    )

    ActivityLog.record!(
      user: current_user,
      action: "reset_password",
      summary: "Reset password for #{@student.name} (#{@student.user.email})",
      target: @student
    )

    redirect_to @student,
                notice: "Password reset to #{StudentAccountGenerator::DEFAULT_PASSWORD} for #{@student.user.email}.",
                status: :see_other
  end

  private

  def student_order_clause(sort)
    case sort.to_s
    when "name_desc"    then { name: :desc }
    when "units_desc"   then { number_of_units: :desc, name: :asc }
    when "tuition_desc" then admin? ? { tuition_fee: :desc, name: :asc } : { name: :asc }
    when "year_asc"     then { year_level: :asc, name: :asc }
    else                     { name: :asc }
    end
  end

  def set_student
    if current_user.student?
      @student = current_user.student
      raise ActiveRecord::RecordNotFound unless @student && @student.id.to_s == params[:id].to_s
    else
      @student = Student.find(params.expect(:id))
    end
  end

  def student_params
    params.expect(
      student: [
        :first_name,
        :middle_name,
        :last_name,
        :year_level,
        :program,
        :department_id
      ]
    )
  end

  def user_account_params
    params.expect(user: [ :email, :password ])
  end

  def student_item(student, group)
    {
      name: student.name,
      subtitle: "#{student.program} · Year #{student.year_level}",
      url: student_path(student),
      group: group
    }
  end
end
