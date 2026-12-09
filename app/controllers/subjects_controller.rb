class SubjectsController < ApplicationController
  before_action :require_admin!, except: %i[index show]
  before_action :set_subject, only: %i[show edit update destroy]

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Subjects", :subjects_path

  # GET /subjects or /subjects.json
  def index
    @subjects =
      if current_user.student?
        if current_user.student
          @enrolled_section_ids = current_user.student.section_ids.to_set
          Subject.includes(:teacher, :sections)
                 .joins(sections: :classlists)
                 .where(classlists: { student_id: current_user.student.id })
                 .distinct
        else
          @enrolled_section_ids = Set.new
          Subject.none
        end
      else
        Subject.includes(:teacher, :sections)
      end
  end

  # GET /subjects/1 or /subjects/1.json
  def show
    @sections =
      if current_user.student?
        @subject.sections.joins(:classlists)
                .where(classlists: { student_id: current_user.student.id })
                .distinct
      else
        @subject.sections
      end

    add_breadcrumb @subject.name, subject_path(@subject)
  end

  # GET /subjects/new
  def new
    @subject = Subject.new
  end

  # GET /subjects/1/edit
  def edit
  end

  # POST /subjects or /subjects.json
  def create
    @subject = Subject.new(subject_params)

    respond_to do |format|
      if @subject.save
        format.html do
          redirect_to @subject,
                      notice: "Subject was successfully created."
        end

        format.json do
          render :show,
                 status: :created,
                 location: @subject
        end
      else
        format.html do
          render :new,
                 status: :unprocessable_content
        end

        format.json do
          render json: @subject.errors,
                 status: :unprocessable_content
        end
      end
    end
  end

  # PATCH/PUT /subjects/1 or /subjects/1.json
  def update
    respond_to do |format|
      if @subject.update(subject_params)
        format.html do
          redirect_to @subject,
                      notice: "Subject was successfully updated.",
                      status: :see_other
        end

        format.json do
          render :show,
                 status: :ok,
                 location: @subject
        end
      else
        format.html do
          render :edit,
                 status: :unprocessable_content
        end

        format.json do
          render json: @subject.errors,
                 status: :unprocessable_content
        end
      end
    end
  end

  # DELETE /subjects/1 or /subjects/1.json
  def destroy
    @subject.destroy!

    respond_to do |format|
      format.html do
        redirect_to subjects_path,
                    notice: "Subject was successfully destroyed.",
                    status: :see_other
      end

      format.json do
        head :no_content
      end
    end
  end

  private

  # Load the subject for show, edit, update, and destroy.
  def set_subject
    if current_user.student?
      @subject =
        current_user.student&.classlists
                     &.joins(:section)
                     &.where(sections: { subject_id: params[:id] })
                     &.exists? ? Subject.find(params[:id]) : nil

      raise ActiveRecord::RecordNotFound unless @subject
    else
      @subject = Subject.find(params.expect(:id))
    end
  end

  # Only allow trusted parameters.
  def subject_params
    params.expect(
      subject: [
        :name,
        :teacher_id
      ]
    )
  end
end
