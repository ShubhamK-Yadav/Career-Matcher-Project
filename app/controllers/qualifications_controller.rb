# frozen_string_literal: true

# Qualifications Controller
class QualificationsController < ApplicationController
  before_action :set_qualification, only: %i[show edit update destroy]
  before_action :set_page_title
  authorize_resource

  def index
    @qualifications = filtered_qualifications
    @q = @qualifications.ransack(params[:q])
    @qualifications = @q.result.page(params[:page]).per_page(20)
  end

  def show; end

  def new
    @qualification = Qualification.new
  end

  def edit; end

  def create
    @qualification = Qualification.new(qualification_params)

    if @qualification.save
      redirect_to @qualification, notice: 'Qualification was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @qualification.update(qualification_params)
      redirect_to @qualification, notice: 'Qualification was successfully updated.', status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @qualification.destroy
    redirect_to qualifications_url, notice: 'Qualification was successfully destroyed.', status: :see_other
  end

  private

  def set_page_title
    @page_title = 'Qualifications'
  end

  def set_qualification
    @qualification = Qualification.find(params[:id])
  end

  def load_qualifications
    @qualifications = Qualification.order(:title)
    @education_levels = (1..8).map { |level| ["Level #{level}", level] }
  end

  def filtered_qualifications
    qualifications = Qualification.all
    return qualifications unless params[:search].present?

    qualifications = filter_by_title(qualifications)
    filter_by_prefix(qualifications)
  end

  def filter_by_title(qualifications)
    title = params.dig(:search, :title)
    return qualifications unless title.present?

    sanitized = Qualification.sanitize_sql_like(title)
    qualifications.where('title ILIKE ?', "%#{sanitized}%")
  end

  def filter_by_prefix(qualifications)
    prefix = params.dig(:search, :prefix)
    return qualifications unless prefix.present?

    sanitized = Qualification.sanitize_sql_like(prefix)
    qualifications.where('prefix ILIKE ?', "%#{sanitized}%")
  end

  def qualification_params
    params.require(:qualification).permit(:title, :prefix, :description, :education_level, :grade_format)
  end
end
