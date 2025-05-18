# frozen_string_literal: true

# Industries Controller
class IndustriesController < ApplicationController
  before_action :set_industry, only: %i[show edit update destroy]
  before_action :set_page_title

  authorize_resource

  # GET /industries
  def index
    @industries = Industry.order(:name)
    @industries = @industries.page(params[:page]).per_page(10)
  end

  def search
    @industries = Industry.all
    if params[:search][:name].present?
      @industries = @industries.where('name ILIKE ?',
                                      "%#{Industry.sanitize_sql_like(params[:search][:name])}%")
    end
    @industries = @industries.page(params[:page]).per_page(10)
    render :index
  end

  # GET /industries/1
  def show; end

  # GET /industries/new
  def new
    @industry = Industry.new
  end

  # GET /industries/1/edit
  def edit; end

  # POST /industries
  def create
    @industry = Industry.new(industry_params)

    if @industry.save
      redirect_to @industry, notice: 'Industry was successfully created.'
    else
      flash.now[:alert] = 'Industry already exists.' if @industry.errors[:name].any?
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /industries/1
  def update
    if @industry.update(industry_params)
      redirect_to @industry, notice: 'Industry was successfully updated.', status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /industries/1
  def destroy
    if @industry.destroy
      redirect_to industries_url, notice: 'Industry was successfully destroyed.', status: :see_other
    else
      redirect_to @industry, alert: 'Cannot delete industry with associated careers.', status: :see_other
    end
  end

  private

  def set_page_title
    @page_title = 'Industries'
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_industry
    @industry = Industry.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def industry_params
    params.require(:industry).permit(:name)
  end
end
