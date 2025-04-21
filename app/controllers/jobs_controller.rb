# frozen_string_literal: true

# Jobs Controller
class JobsController < ApplicationController
  include JobFilters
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
  def deduplicate_skills! # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
    return unless params.dig(:job, :job_sfia_skills_attributes)

    skill_attrs = params[:job][:job_sfia_skills_attributes].to_unsafe_h
    existing_skills = @job.job_sfia_skills.index_by(&:sfia_skill_id)

    seen = Set.new
    deduped = skill_attrs.each_with_object({}) do |(key, attrs), result|
      next if attrs['_destroy'] == '1'

      sfia_id = attrs['sfia_skill_id'].to_i
      next if seen.include?(sfia_id)

      seen << sfia_id
      attrs['id'] ||= existing_skills[sfia_id]&.id
      result[key] = attrs
    end

    params[:job][:job_sfia_skills_attributes] = deduped
  end
end
