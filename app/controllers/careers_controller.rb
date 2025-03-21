# frozen_string_literal: true

# Careers Controller
class CareersController < ApplicationController
  before_action :set_career, only: %i[show edit update destroy]

  authorize_resource

  # GET /careers
  def index
    @careers = Career.all
  end

  def search # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
    @careers = Career.all
    if params[:search][:name].present?
      @careers = @careers.where('name ILIKE ?',
                                "#{Career.sanitize_sql_like(params[:search][:name])}%")
    end
    if params[:search][:industry_id].present?
      industry_id = params[:search][:industry_id].to_i
      @careers = @careers.where(industry_id: industry_id)
    end
    if params[:search][:salary].present?
      @careers = @careers.where('? BETWEEN salary_lower AND salary_upper',
                                params[:search][:salary].to_i)
    end
    if params[:search][:min_salary].present? && params[:search][:max_salary].present?
      min_salary = params[:search][:min_salary].to_i
      max_salary = params[:search][:max_salary].to_i
      @careers = @careers.where('salary_lower <= ? AND salary_upper >= ?', max_salary, min_salary)

    elsif params[:search][:min_salary].present?
      min_salary = params[:search][:min_salary].to_i
      @careers = @careers.where('salary_upper >= ?', min_salary)

    elsif params[:search][:max_salary].present?
      max_salary = params[:search][:max_salary].to_i
      @careers = @careers.where('salary_lower <= ?', max_salary)
    end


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

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_career
    @career = Career.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def career_params
    params.require(:career).permit(:name, :description, :industry_id, :salary_upper, :salary_lower)
  end
end
