# frozen_string_literal: true

# SFIA Skills Controller
class SfiaSkillsController < ApplicationController
  before_action :set_sfia_skill, only: %i[show edit update destroy]
  authorize_resource

  def index
    @sfia_skills = SfiaSkill.all
    @sfia_skills = apply_filters(@sfia_skills) if params[:search].present?
  end

  # GET /sfia_skills/1
  def show; end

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

  def apply_filters(scope)
    scope = filter_by_title(scope)
    filter_by_acronym(scope)
  end

  def filter_by_title(scope)
    title = params.dig(:search, :title)
    return scope unless title.present?

    sanitized = SfiaSkill.sanitize_sql_like(title)
    scope.where('title ILIKE ?', "%#{sanitized}%")
  end

  def filter_by_acronym(scope)
    acronym = params.dig(:search, :acronym)
    return scope unless acronym.present?

    sanitized = SfiaSkill.sanitize_sql_like(acronym)
    scope.where('acronym ILIKE ?', "%#{sanitized}%")
  end

  def sfia_skill_params
    params.require(:sfia_skill).permit(:title, :acronym, :description, :link)
  end
end
