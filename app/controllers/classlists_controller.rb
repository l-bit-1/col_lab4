class ClasslistsController < ApplicationController
  before_action :require_staff_or_admin!, except: %i[index show]
  before_action :set_classlist, only: %i[show edit update destroy]

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Classlists", :classlists_path

  # GET /classlists or /classlists.json
  def index
    @classlists =
      if current_user.student?
        current_user.student ? current_user.student.classlists.includes(:student, section: { subject: :teacher }).joins(:section).order("sections.name") : Classlist.none
      else
        Classlist.includes(:student, section: { subject: :teacher }).joins(:section).order("sections.name")
      end
  end

  # GET /classlists/1 or /classlists/1.json
  def show
    add_breadcrumb "Classlist ##{@classlist.id}", classlist_path(@classlist)
  end

  # GET /classlists/new
  def new
    @classlist = Classlist.new(section_id: params[:section_id])
  end

  # GET /classlists/1/edit
  def edit
  end

  # POST /classlists or /classlists.json
  def create
    @classlist = Classlist.new(classlist_params)
    student = Student.find_by(id: params[:from_student])

    respond_to do |format|
      if @classlist.save
        format.html { redirect_to student || @classlist, notice: "Classlist was successfully created." }
        format.json { render :show, status: :created, location: @classlist }
      else
        format.html do
          if student
            redirect_to student, alert: @classlist.errors.full_messages.to_sentence, status: :see_other
          else
            render :new, status: :unprocessable_content
          end
        end
        format.json { render json: @classlist.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /classlists/1 or /classlists/1.json
  def update
    respond_to do |format|
      if @classlist.update(classlist_params)
        format.html { redirect_to @classlist, notice: "Classlist was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @classlist }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @classlist.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /classlists/1 or /classlists/1.json
  def destroy
    student = Student.find_by(id: params[:from_student])
    section = Section.find_by(id: params[:from_section])

    @classlist.destroy!

    respond_to do |format|
      format.html { redirect_to student || section || classlists_path, notice: "Classlist was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private

  def set_classlist
    if current_user.student?
      @classlist = current_user.student&.classlists&.find_by(id: params[:id])
      raise ActiveRecord::RecordNotFound unless @classlist
    else
      @classlist = Classlist.find(params.expect(:id))
    end
  end

  def classlist_params
    params.expect(classlist: [ :section_id, :student_id ])
  end
end
