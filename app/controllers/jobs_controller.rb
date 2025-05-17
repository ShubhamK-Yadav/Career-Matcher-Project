# frozen_string_literal: true

# Jobs Controller
class JobsController < ApplicationController # rubocop:disable Metrics/ClassLength
  include JobFilters
  include JobsHelper

  before_action :set_job, only: %i[show edit update destroy]
  before_action :set_page_title

  authorize_resource

  def index
    @q = filtered_jobs.ransack(params[:q])
    @jobs = @q.result.page(params[:page]).per_page(15)
  end

  def show
    increment_views_count unless viewing_own_job?(current_user, @job)
  end

  def new
    @job = Job.new
    load_associations
  end

  def edit
    load_associations
  end

  def create
    @job = Job.new(job_params)
    @job.career_type = @job.career&.career_type

    if @job.save
      redirect_to @job, notice: 'Vacancy was successfully created.'
    else
      load_associations
      render :new, status: :unprocessable_entity
    end
  end

  def edit_skills
    load_skills
    @job.job_sfia_skills.build if @job.job_sfia_skills.empty?
  end

  def update
    deduplicate_skills
    deduplicate_qualifications
    @job.assign_attributes(job_params)
    @job.career_type = @job.career&.career_type

    if @job.save
      redirect_to @job, notice: 'Vacancy was successfully updated.', status: :see_other
    else
      load_associations
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @job.destroy
    redirect_to jobs_path, notice: 'Vacancy was successfully deleted.', status: :see_other
  end

  private

  def set_page_title
    @page_title = 'Vacancies'
  end

  def set_job
    @job = Job.find(params[:id])
  end

  def load_associations # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    @industries = Industry.order(:name)
    @careers = Career.order(:name)
    load_skills
    @job.job_sfia_skills.build if @job.job_sfia_skills.empty?

    @qualifications = Qualification.order(:prefix, :title)
    @qualification_grades_map = {}
    @qualifications.each do |qual|
      @qualification_grades_map[qual.id] = qual.grade_format
    end
    @grade_formats = Qualification::GRADE_FORMATS
    @education_levels = (1..8).map { |grade| ["Grade #{grade}", grade] }
    @job.job_qualifications.build if @job.job_qualifications.empty?
  end

  def load_skills
    @sfia_skills = SfiaSkill.order(:title)
    @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }
  end

  def job_params
    params.require(:job).permit(
      :title,
      :description,
      :industry_id,
      :career_id,
      job_sfia_skills_attributes: %i[id sfia_skill_id sfia_level _destroy],
      job_qualifications_attributes: %i[id qualification_id min_grade _destroy]
    )
  end

  def deduplicate_skills
    return unless params[:job] && params[:job][:job_sfia_skills_attributes]

    seen = Set.new
    params[:job][:job_sfia_skills_attributes].reject! do |_, skill_attrs|
      key = skill_attrs[:sfia_skill_id]
      dup = seen.include?(key)
      seen << key
      dup
    end
  end

  def deduplicate_qualifications
    return unless params[:career] && params[:career][:career_qualifications_attributes]

    seen = Set.new
    params[:career][:career_qualifications_attributes].reject! do |_, skill_attrs|
      key = skill_attrs[:qualification_id]
      dup = seen.include?(key)
      seen << key
      dup
    end
  end

  def job_skills_params
    params.require(:job).permit(job_sfia_skills_attributes: %i[id sfia_skill_id sfia_level _destroy])
  end

  def increment_views_count
    @job.increment!(:views_count)
  end
end
