# frozen_string_literal: true

# Careers Controller
class CareersController < ApplicationController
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
    if params[:search][:salary].present?
      @careers = @careers.where('? BETWEEN salary_lower AND salary_upper',
                                params[:search][:salary].to_i)
    end
    @careers = @careers.with_industries
    @careers = @careers.regroup_industries
    @q = @careers.ransack(params[:q])
    @careers = @q.result
    @careers = @careers.page(params[:page]).per_page(10).decorate
    render :index
  end

  # GET /careers/1
  def show; end

  # GET /careers/new
  def new
    @career = Career.new
  end

  # GET /careers/1/edit
  def edit; end

  # POST /careers
  def create
    @career = Career.new(career_params)
    
    if @career.save
      redirect_to @career, notice: 'Career was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /careers/1
  def update
    if @career.update(career_params)
      redirect_to @career, notice: 'Career was successfully updated.', status: :see_other
    else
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

  private

  def set_career
    @career = Career.with_industries
                   .regroup_industries
                   .includes(career_qualifications: :qualification)
                   .find(params[:id])
  end

  def career_params
    params.require(:career).permit(
      :name, :description, :career_type_id, :level, :salary_upper, :salary_lower,
      career_qualifications_attributes: %i[id qualification_id min_grade optional _destroy]
    ).tap do |whitelisted|
      if whitelisted[:career_qualifications_attributes]
        # Remove any duplicate qualification entries, but keep ones marked for destruction
        seen_qualifications = Set.new
        whitelisted[:career_qualifications_attributes].reject! do |_, attrs|
          next false if attrs[:_destroy] == '1' # Keep entries marked for destruction
          qual_id = attrs[:qualification_id]
          duplicate = seen_qualifications.include?(qual_id)
          seen_qualifications.add(qual_id)
          duplicate
        end
      end
    end
  end

  def load_associations
    @career_promotion = CareerPromotion.new
    @career_adjacent = CareerAdjacency.new
    @successor_careers = Career.where.not(id: @career&.id)
    @adjacent_careers = Career.where.not(id: @career&.id)
  end

  def load_qualifications
    @qualifications = Qualification.order(:title)
    @qualification_grades_map = {}
    @qualifications.each do |qual|
      @qualification_grades_map[qual.id] = qual.grade_format
    end
  end
end
