# frozen_string_literal: true

# Jobs Controller
class JobsController < ApplicationController
  before_action :set_job, only: %i[show edit update destroy]
  authorize_resource

  def index
    @jobs = filtered_jobs.order(:title).paginate(page: params[:page], per_page: 15)
  end

  def show; end

  def new
    @job = Job.new
    load_associations
  end

  def edit
    load_associations
  end

  def create
    @job = Job.new(job_params)

    if @job.save
      redirect_to @job, notice: 'Job was successfully created.'
    else
      load_associations
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @job.update(job_params)
      redirect_to @job, notice: 'Job was successfully updated.', status: :see_other
    else
      load_associations
      render :edit, status: :unprocessable_entity
    end
  end

  def edit_skills
    @sfia_skills = SfiaSkill.order(:title)
    @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }
    @job.job_sfia_skills.build if @job.job_sfia_skills.empty?
  end

  def update_skills
    if @job.update(job_skills_params)
      redirect_to job_path, notice: 'Skills updated successfully!'
    else
      @sfia_skills = SfiaSkill.order(:title)
      @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @job.destroy
    redirect_to jobs_path, notice: 'Job was successfully deleted.', status: :see_other
  end

  private

  def set_job
    @job = Job.find(params[:id])
  end

  def load_associations
    @industries = Industry.order(:name)
    @career_types = CareerType.order(:title)
    @sfia_skills = SfiaSkill.order(:title)
    @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }

    @job.job_sfia_skills.build if @job.job_sfia_skills.empty?
  end

  def filtered_jobs
    jobs = Job.includes(:industry, :career_type).all
    jobs = filter_by_title(jobs)
    jobs = filter_by_industry(jobs)
    filter_by_career_type(jobs)
  end

  def filter_by_title(jobs)
    return jobs unless params.dig(:search, :title).present?

    title = Job.sanitize_sql_like(params[:search][:title])
    jobs.where('jobs.title ILIKE ?', "%#{title}%")
  end

  def filter_by_industry(jobs)
    return jobs unless params.dig(:search, :industry_id).present?

    jobs.where(industry_id: params[:search][:industry_id])
  end

  def filter_by_career_type(jobs)
    return jobs unless params.dig(:search, :career_type_id).present?

    jobs.where(career_type_id: params[:search][:career_type_id])
  end

  def job_params
    params.require(:job).permit(
      :title,
      :description,
      :industry_id,
      :career_type_id,
      job_sfia_skills_attributes: %i[id sfia_skill_id sfia_level _destroy]
    )
  end

  def job_skills_params
    params.require(:job).permit(job_sfia_skills_attributes: %i[id sfia_skill_id sfia_level _destroy])
>>>>>>> origin/user-skills
  end
end
