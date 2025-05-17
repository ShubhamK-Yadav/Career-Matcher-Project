# frozen_string_literal: true

# Careers Controller
class CareersController < ApplicationController # rubocop:disable Metrics/ClassLength
  before_action :set_career, only: %i[show edit update destroy]
  before_action :set_request_store_user_id

  authorize_resource

  # GET /careers
  def index
    @q = build_career_query(params[:q])
    @careers = @q.result.page(params[:page]).per_page(12).decorate
    @industries = Industry.all
  end

  def search # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
    @careers = Career.with_industries.with_hop_distances_for_sort(current_user&.career_id).regroup_industries
    if params[:search][:name].present?
      @careers = @careers.where('careers.name ILIKE ?',
                                "%#{Career.sanitize_sql_like(params[:search][:name])}%")
    end
    if params[:search][:industry_id].present?
      industry_id = params[:search][:industry_id].to_i
      @careers = @careers.matching_industry(industry_id)
    end

    filter_by_salary(params[:search][:min_salary], params[:search][:max_salary])

    @q = @careers.ransack(params[:q], auth_object: current_user&.id)
    @careers = @q.result
    @careers = @careers.page(params[:page]).per_page(12).decorate
    @industries = Industry.all
    render :index
  end

  # GET /careers/1
  def show
    @career = @career.decorate
    return unless current_user

    matcher = CareerMatcherService.new(current_user)
    @career_match = matcher.calculate_match(@career)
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
    deduplicate_qualifications

    @career.assign_attributes(career_params)
    if @career.save
      redirect_to @career, notice: 'Career was successfully updated.', status: :see_other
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
    matcher = CareerMatcherService.new(current_user)
    @matches = matcher.ranked_matches(min_percent: 40)
  end

  def potential_career_match
    @level_increase = 2
    current_skills = current_user.user_sfia_skills
    better_skills = current_skills.dup
    better_skills.map do |skill|
      skill.sfia_level = [skill.sfia_level + @level_increase, 7].min
    end
    better_skills = better_skills.index_by(&:sfia_skill_id)
    matcher = CareerMatcherService.new(current_user, better_skills)
    @matches = matcher.at_least_one_matches
  end

  # GET /careers/graph
  def graph
    # Check if hop recalculation is in progress
    return render :maintenance if hop_recalculation_in_progress?

    @graph_data = CareerGraphService.new(Career.all).generate_graph(current_user&.career_id)
    @user_skills = load_user_skills
    @user_qualifications = []

    # This renders the graph.html.haml view and the json through the @graph_data variable
    respond_to do |format|
      format.html
      format.json { render json: @graph_data }
    end
  end

  private

  def set_request_store_user_id
    RequestStore.store[:current_user_id] = current_user&.career_id
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_career
    # First load the career with all its associations
    @career = Career.where(id: params[:id]).with_industries.includes(
      :career_type,
      career_sfia_skills: :sfia_skill,
      career_qualifications: :qualification,
      successors: [],
      predecessors: [],
      adjacent_careers: []
    ).regroup_industries.first

    # Load user qualifications if user is logged in
    return unless current_user

    @user_qualifications = current_user.user_qualifications.index_by(&:qualification_id)
  end

  def load_associations # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
    @career_promotion = CareerPromotion.new
    @career_adjacent = CareerAdjacency.new
    @successor_careers = Career.where.not(id: [@career.id] + @career.successors.pluck(:id))
    @adjacent_careers = Career.where.not(id: @career.id)
    @sfia_skills = SfiaSkill.order(:title)
    @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }
    @career.career_sfia_skills.build if @career.career_sfia_skills.empty?

    @qualifications = Qualification.order(:prefix, :title)
    @qualification_grades_map = {}
    @qualifications.each do |qual|
      @qualification_grades_map[qual.id] = qual.grade_format
    end
    @grade_formats = Qualification::GRADE_FORMATS
    @education_levels = (1..8).map { |grade| ["Grade #{grade}", grade] }
    @career.career_qualifications.build if @career.career_qualifications.empty?
  end

  # Only allow a list of trusted parameters through.
  def career_params
    params.require(:career).permit(
      :name, :description, :career_type_id, :level, :salary_upper, :salary_lower,
      career_sfia_skills_attributes: %i[id sfia_skill_id sfia_level _destroy],
      career_qualifications_attributes: %i[
        id qualification_id min_grade highly_recommended _destroy
      ]
    )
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

  # Check if hop recalculation is running
  def hop_recalculation_in_progress?
    status = Rails.cache.read('career_hop_recalculation_status')
    status && status[:status] == 'running'
  end

  # Load skills for the current user
  def load_user_skills
    return [] unless current_user

    current_user.user_sfia_skills.includes(:sfia_skill).map do |skill|
      {
        id: skill.sfia_skill_id,
        title: skill.sfia_skill.title,
        level: skill.sfia_level
      }
    end
  end

  def build_career_query(query_params)
    Career
      .with_industries
      .with_hop_distances_for_sort(current_user&.career_id)
      .regroup_industries
      .with_job_counts
      .ransack(query_params, auth_object: current_user&.id)
  end

  # def build_career_query(query_params)
  #   base_query = Career
  #     .with_industries
  #     .with_hop_distances_for_sort(current_user&.career_id)
  #     .regroup_industries
  #     .with_job_counts

  #   # wrap base query as a subquery to avoid column errors
  #   derived = Career.from(base_query, :careers)

  #   derived.ransack(query_params, auth_object: current_user&.id)
  # end

  def filter_by_salary(min_salary, max_salary)
    if min_salary.present? && max_salary.present?
      @careers = @careers.where('salary_lower <= ? AND salary_upper >= ?', max_salary.to_i, min_salary.to_i)
    elsif min_salary.present?
      @careers = @careers.where('salary_upper >= ? AND salary_lower <= ?', min_salary.to_i, min_salary.to_i)
    elsif max_salary.present?
      @careers = @careers.where('salary_lower <= ?', max_salary.to_i)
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
end
