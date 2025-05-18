# frozen_string_literal: true

class PracticeProjectsController < ApplicationController # rubocop:disable Style/Documentation
  before_action :authenticate_user!, only: %i[new create edit]
  before_action :set_page_title
  authorize_resource

  def index
    @projects = PracticeProject.includes(:sfia_skills).all
    @projects = @projects.page(params[:page]).per_page(10)
  end

  def search # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    @projects = PracticeProject.includes(:sfia_skills).all
    @skills = SfiaSkill.all
    @practice_project_skills = PracticeProject.joins(:sfia_skills)
    if params[:search][:search_field].present?
      joined = PracticeProject.joins(:sfia_skills)

      @by_name = joined.where('practice_projects.name ILIKE ?',
                              "%#{PracticeProject.sanitize_sql_like(params[:search][:search_field])}%")
      term = PracticeProjectSfiaSkill.sanitize_sql_like(params[:search][:search_field])
      skill_ids = @skills.where('title ILIKE ? OR acronym ILIKE ?', "%#{term}%", "%#{term}%")
      @by_skill = joined.where(sfia_skills: { id: skill_ids })
      @projects = @by_name.or(@by_skill).distinct
    end

    @projects = @projects.page(params[:page]).per_page(10)
    render :index
  end

  def show
    @project = PracticeProject.find(params[:id])
  end

  def new
    @project = PracticeProject.new
  end

  # GET /practice_project/1/edit
  def edit
    @project = PracticeProject.find(params[:id])
  end

  # PATCH/PUT /certificate/1
  def update
    @project = PracticeProject.find(params[:id])
    if @project.update(project_params)
      redirect_to @project, notice: 'Practice project  was successfully updated.', status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /practice_project/1
  def destroy
    PracticeProject.find(params[:id]).destroy
    redirect_to practice_projects_path, notice: 'Practice project  was successfully destroyed.', status: :see_other
  end

  # POST /practice_project
  def create
    @project = PracticeProject.new(project_params)

    if @project.save
      (params[:sfia_skill_ids] || []).each do |id|
        PracticeProjectSfiaSkill.create(practice_project_id: @project.id, sfia_skill_id: id)
      end

      redirect_to @project, notice: 'Practice project was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_page_title
    @page_title = 'Practice Projects'
  end

  def project_params
    params.require(:practice_project).permit(:description, :name, :practice_project_sfia_skills, sfia_skill_ids: [])
  end
end
