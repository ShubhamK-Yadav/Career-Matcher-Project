# frozen_string_literal: true

class PracticeProjectsController < ApplicationController # rubocop:disable Style/Documentation
  before_action :authenticate_user!, only: %i[new create edit]
  def index
    @projects = PracticeProject.includes(:sfia_skills).all
    @projects = @projects.page(params[:page]).per_page(10)
  end

  def search # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    @projects = PracticeProject.includes(:sfia_skills).all
    @skills = SfiaSkill.all
    if params[:search][:search_field].present?
      @by_name = @projects.where('name ILIKE ?',
                                 "%#{PracticeProject.sanitize_sql_like(params[:search][:search_field])}%")
      @skills_by_name = @skills.where('name ILIKE ?',
                                      "%#{PracticeProjectSfiaSkill.sanitize_sql_like(params[:search][:search_field])}%")
      @skills_by_acronym = @skills.where('acronym ILIKE ?',
                                         "%#{PracticeProjectSfiaSkill.sanitize_sql_like
                                             params[:search][:search_field]}%")
      @skills = @skills_by_name.or(@skills_by_acronym)
      @by_skill = PracticeProject.joins(:sfia_skills).where(sfia_skills: { id: @skills.pluck(:id) }).distinct
    end
    @projects = @by_name.or(@by_skill)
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

  def project_params
    params.require(:practice_project).permit(:description, :name, :practice_project_sfia_skills, sfia_skill_ids: [])
  end
end
