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
    @job.career_type = @job.career&.career_type

    if @job.save
      redirect_to @job, notice: 'Job was successfully created.'
    else
      load_associations
      render :new, status: :unprocessable_entity
    end
  end

  def edit_skills
    load_skills
    @sfia_skills = SfiaSkill.order(:title)
    @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }
    @job.job_sfia_skills.build if @job.job_sfia_skills.empty?
  end

  def update
    deduplicate_skills! 
    @job.assign_attributes(job_params)
    @job.career_type = @job.career&.career_type
  
    if @job.save
      redirect_to @job, notice: 'Job was successfully updated.', status: :see_other
    else
      load_associations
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
    @careers = Career.order(:name)
    load_skills
    @job.job_sfia_skills.build if @job.job_sfia_skills.empty?
  end

  def load_skills
    @sfia_skills = SfiaSkill.order(:title)
    @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }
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
      :career_id,
      job_sfia_skills_attributes: %i[id sfia_skill_id sfia_level _destroy]
    )
  end

  def job_skills_params
    params.require(:job).permit(job_sfia_skills_attributes: %i[id sfia_skill_id sfia_level _destroy])
  end

  # fail safe when the dynamic removal of selected skills from the dropdown does not work
  def deduplicate_skills!
    return unless params[:job] && params[:job][:job_sfia_skills_attributes]
  
    job_skills_params = params[:job][:job_sfia_skills_attributes].to_unsafe_h
    seen = Set.new
    deduped = {}
  
    existing_skills_map = @job.job_sfia_skills.index_by(&:sfia_skill_id)
  
    job_skills_params.each do |key, attrs|
      next if attrs['_destroy'] == '1'
  
      sfia_id = attrs['sfia_skill_id'].to_i
      next if seen.include?(sfia_id)
  
      seen << sfia_id
  
      # Link to existing record if already saved
      if existing_skills_map[sfia_id]
        attrs['id'] = existing_skills_map[sfia_id].id
      end
  
      deduped[key] = attrs
    end
  
    params[:job][:job_sfia_skills_attributes] = deduped
  end   
end
