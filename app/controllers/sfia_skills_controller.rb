# frozen_string_literal: true

# SFIA Skills Controller
class SfiaSkillsController < ApplicationController
  before_action :set_sfia_skill, only: %i[show edit update destroy]
  authorize_resource

  def index
    @sfia_skills = filtered_skills
                   .includes(:user_sfia_skills, :job_sfia_skills)
                   .order(:title)
    @q = @sfia_skills.ransack(params[:q])
    @sfia_skills = @q.result.page(params[:page]).per_page(20)

    skill_ids = @sfia_skills.map(&:id)

    @user_sfia_skills_hash = if user_signed_in?
                               UserSfiaSkill
                                 .where(user_id: current_user.id, sfia_skill_id: skill_ids)
                                 .index_by(&:sfia_skill_id)
                             else
                               {}
                             end

    # Batch load counts for user_sfia_skills and job_sfia_skills, it's apparently more efficent to use a group for this purpose rather than a join
    @user_sfia_skills_count = UserSfiaSkill.where(sfia_skill_id: skill_ids)
                                           .group(:sfia_skill_id).count
    @job_sfia_skills_count = JobSfiaSkill.where(sfia_skill_id: skill_ids)
                                         .group(:sfia_skill_id).count
  end

  # GET /sfia_skills/1
  def show
    @sfia_skill = SfiaSkill.includes(
      user_sfia_skills: :user,
      job_sfia_skills: { job: :industry }
    ).find(params[:id])
  end

  # GET /sfia_skills/new
  def new
    @sfia_skill = SfiaSkill.new
  end

  # GET /sfia_skills/1/edit
  def edit; end

  # POST /sfia_skills
  def create
    @sfia_skill = SfiaSkill.new(sfia_skill_params)

    if @sfia_skill.save
      redirect_to @sfia_skill, notice: 'SFIA skill was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /sfia_skills/1
  def update
    if @sfia_skill.update(sfia_skill_params)
      redirect_to @sfia_skill, notice: 'SFIA skill was successfully updated.', status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /sfia_skills/1
  def destroy
    @sfia_skill.destroy
    redirect_to sfia_skills_url, notice: 'SFIA skill was successfully destroyed.', status: :see_other
  end

  private

  def set_sfia_skill
    @sfia_skill = SfiaSkill.find(params[:id])
  end

  def filtered_skills
    skills = SfiaSkill.all
    return skills unless params[:search].present?

    skills = filter_by_title(skills)
    filter_by_acronym(skills)
  end

  def filter_by_title(skills)
    title = params.dig(:search, :title)
    return skills unless title.present?

    sanitized = SfiaSkill.sanitize_sql_like(title)
    skills.where('title ILIKE ?', "%#{sanitized}%")
  end

  def filter_by_acronym(skills)
    acronym = params.dig(:search, :acronym)
    return skills unless acronym.present?

    sanitized = SfiaSkill.sanitize_sql_like(acronym)
    skills.where('acronym ILIKE ?', "%#{sanitized}%")
  end

  def sfia_skill_params
    params.require(:sfia_skill).permit(:title, :acronym, :description, :link, :time_estimation_in_weeks)
  end
end
