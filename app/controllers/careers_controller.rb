# frozen_string_literal: true

# Careers Controller
class CareersController < ApplicationController # rubocop:disable Metrics/ClassLength
  before_action :set_career, only: %i[show edit update destroy]
  before_action :load_associations, only: %i[new edit create update]
  before_action :load_qualifications, only: %i[new edit create update]

  authorize_resource

  # GET /careers
  def index
    @q = Career.with_industries.regroup_industries.ransack(params[:q])
    @careers = @q.result
    @careers = @careers.page(params[:page]).per_page(10).decorate
  end

  def search # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
    @careers = Career.all
    if params[:search][:name].present?
      @careers = @careers.where('careers.name ILIKE ?',
                                "%#{Career.sanitize_sql_like(params[:search][:name])}%")
    end
    if params[:search][:industry_id].present?
      industry_id = params[:search][:industry_id].to_i
      @careers = @careers.matching_industry(industry_id)
    end

    min_salary = params[:search][:min_salary]
    max_salary = params[:search][:max_salary]

    if min_salary.present? && max_salary.present?
      @careers = @careers.where('salary_lower <= ? AND salary_upper >= ?', max_salary.to_i, min_salary.to_i)
    elsif min_salary.present?
      @careers = @careers.where('salary_upper >= ? AND salary_lower <= ?', min_salary.to_i, min_salary.to_i)
    elsif max_salary.present?
      @careers = @careers.where('salary_lower <= ?', max_salary.to_i)
    end

    @careers = @careers.with_industries
    @careers = @careers.regroup_industries
    @q = @careers.ransack(params[:q])
    @careers = @q.result
    @careers = @careers.page(params[:page]).per_page(10).decorate
    render :index
  end

  # GET /careers/1
  def show
    @career = @career.decorate
  end

  # GET /careers/new
  def new
    @career = Career.new
    load_associations
  end

  # GET /careers/1/edit
  def edit
    load_associations
  end

  # POST /careers
  def create
    @career = Career.new(career_params)
    
    if @career.save
      redirect_to @career, notice: 'Career was successfully created.'
    else
      load_associations
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /careers/1
  def update
    deduplicate_skills
    @career.assign_attributes(career_params)
    if @career.save
      redirect_to @career, notice: 'Career was successfully updated.'
    else
      load_associations
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /careers/1
  def destroy
    @career.destroy
    redirect_to careers_url, notice: 'Career was successfully destroyed.', status: :see_other
  end

  def match
    matcher = CareerMatcher.new(current_user)
    @matches = matcher.ranked_matches(min_percent: 40)
  end

  def what_if_match
    @level_increase = 2
    current_skills = current_user.user_sfia_skills
    better_skills = current_skills.dup
    better_skills.map do |skill|
      skill.sfia_level = [skill.sfia_level + @level_increase, 7].min
    end
    better_skills = better_skills.index_by(&:sfia_skill_id)
    matcher = CareerMatcher.new(current_user, better_skills)
    @matches = matcher.at_least_one_matches
  end

  private

  def set_career
    @career = Career.with_industries
                   .regroup_industries
                   .includes(career_qualifications: :qualification)
                   .find(params[:id])
  end

  def load_associations
    @career_promotion = CareerPromotion.new
    @career_adjacent = CareerAdjacency.new
    @successor_careers = Career.where.not(id: @career&.id)
    @adjacent_careers = Career.where.not(id: @career&.id)
    @sfia_skills = SfiaSkill.order(:title)
    @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }
    @career.career_sfia_skills.build if @career&.career_sfia_skills&.empty?
  end

  def load_qualifications
    @qualifications = Qualification.order(:title)
    @qualification_grades_map = {}
    @qualifications.each do |qual|
      @qualification_grades_map[qual.id] = qual.grade_format
    end
  end

  # Only allow a list of trusted parameters through.
  def career_params
    params.require(:career).permit(
      :name, :description, :career_type_id, :level, :salary_upper, :salary_lower,
      career_qualifications_attributes: %i[id qualification_id min_grade optional _destroy],
      career_sfia_skills_attributes: %i[id sfia_skill_id sfia_level _destroy]
    ).tap do |whitelisted|
      if whitelisted[:career_qualifications_attributes]
        # Removes any duplicate qualification entries, with a set of ids
        # Also keeps track of which qualifications are set to be removed with '1' identifier 
        seen_qualifications = Set.new
        whitelisted[:career_qualifications_attributes].reject! do |_, attrs|
          next false if attrs[:_destroy] == '1' 

          qual_id = attrs[:qualification_id]
          duplicate = seen_qualifications.include?(qual_id)
          seen_qualifications.add(qual_id)
          duplicate
        end
      end
    end
  end

  # fail safe when the dynamic removal of selected skills from the dropdown does not work
  def deduplicate_skills
    return unless params[:career] && params[:career][:career_sfia_skills_attributes]

    seen = Set.new
    params[:career][:career_sfia_skills_attributes].reject! do |_, skill_attrs|
      key = skill_attrs[:sfia_skill_id]
      dup = seen.include?(key)
      seen << key
      dup
    end
  end
end
