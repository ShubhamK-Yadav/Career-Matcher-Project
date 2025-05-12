# frozen_string_literal: true

class PracticeProjectsController < ApplicationController # rubocop:disable Style/Documentation
  before_action :authenticate_user!, only: %i[new create edit]
  def index
    @projects = PracticeProject.includes(:sfia_skills).all
  end

  def search # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    @projects = PracticeProject.includes(:sfia_skills).all
    @skills = SfiaSkill.all
    @by_name = PracticeProject.none
    @by_skill = PracticeProject.none

    if params.dig(:search, :search_field).present?
      search_term = "%#{PracticeProject.sanitize_sql_like(params[:search][:search_field])}%"

      @by_name = @projects.where('practice_projects.name ILIKE ?', search_term)

      skill_search_term = "%#{PracticeProjectSfiaSkill.sanitize_sql_like(params[:search][:search_field])}%"

      @skills_by_name = @skills.where('sfia_skills.title ILIKE ?', skill_search_term)
      @skills_by_acronym = @skills.where('sfia_skills.acronym ILIKE ?', skill_search_term)

      matched_skills = @skills_by_name.or(@skills_by_acronym)
      @by_skill = PracticeProject.joins(:sfia_skills).where(sfia_skills: { id: matched_skills.pluck(:id) }).distinct
    end

    @projects = @by_name.or(@by_skill)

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
