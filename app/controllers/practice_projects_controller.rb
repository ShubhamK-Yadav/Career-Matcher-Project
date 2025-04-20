# frozen_string_literal: true

class PracticeProjectsController < ApplicationController # rubocop:disable Style/Documentation
  def index
    @projects = PracticeProject.includes(:sfia_skills).all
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

    render :index
  end

  def show
    @project = PracticeProject.find(params[:id])
  end
end
