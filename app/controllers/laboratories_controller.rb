class LaboratoriesController < ApplicationController
  before_action :require_admin!, except: %i[index show]
  before_action :set_laboratory, only: %i[show edit update destroy]

  add_breadcrumb "Home", :root_path
  add_breadcrumb "Laboratories", :laboratories_path

  # GET /laboratories or /laboratories.json
  def index
    @laboratories =
      if current_user.student?
        current_user.student ? Laboratory.includes(:department).where(department_id: current_user.student.department_id) : Laboratory.none
      else
        Laboratory.includes(:department)
      end
  end

  # GET /laboratories/1 or /laboratories/1.json
  def show
    add_breadcrumb @laboratory.name, laboratory_path(@laboratory)
    @scheduled_sections = @laboratory.sections.includes(subject: :teacher).order(:name)
  end

  # GET /laboratories/new
  def new
    @laboratory = Laboratory.new
  end

  # GET /laboratories/1/edit
  def edit
  end

  # POST /laboratories or /laboratories.json
  def create
    @laboratory = Laboratory.new(laboratory_params)

    respond_to do |format|
      if @laboratory.save
        format.html { redirect_to @laboratory, notice: "Laboratory was successfully created." }
        format.json { render :show, status: :created, location: @laboratory }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @laboratory.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /laboratories/1 or /laboratories/1.json
  def update
    respond_to do |format|
      if @laboratory.update(laboratory_params)
        format.html { redirect_to @laboratory, notice: "Laboratory was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @laboratory }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @laboratory.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /laboratories/1 or /laboratories/1.json
  def destroy
    @laboratory.destroy!

    respond_to do |format|
      format.html { redirect_to laboratories_path, notice: "Laboratory was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private

  def set_laboratory
    if current_user.student?
      @laboratory = current_user.student&.department&.laboratories&.find_by(id: params[:id])
      raise ActiveRecord::RecordNotFound unless @laboratory
    else
      @laboratory = Laboratory.find(params.expect(:id))
    end
  end

  def laboratory_params
    params.expect(laboratory: [ :name, :location, :department_id ])
  end
end
