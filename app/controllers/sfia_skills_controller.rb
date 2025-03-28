# frozen_string_literal: true

# SFIA Skills Controller
class SfiaSkillsController < ApplicationController
  before_action :set_sfia_skill, only: %i[show edit update destroy]
  authorize_resource

  def index
    @sfia_skills = SfiaSkill.all

    if params[:search].present?
      if params[:search][:title].present?
        @sfia_skills = @sfia_skills.where(
          'title ILIKE ?',
          "%#{SfiaSkill.sanitize_sql_like(params[:search][:title])}%"
        )
      end

      if params[:search][:acronym].present?
        @sfia_skills = @sfia_skills.where(
          'acronym ILIKE ?',
          "%#{SfiaSkill.sanitize_sql_like(params[:search][:acronym])}%"
        )
      end
    end

    @q = @sfia_skills.ransack(params[:q])
    @sfia_skills = @q.result.page(params[:page]).per_page(20)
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

  def sfia_skill_params
    params.require(:sfia_skill).permit(:title, :acronym, :description, :link)
  end
end
