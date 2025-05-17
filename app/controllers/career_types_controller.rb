# frozen_string_literal: true

# Career Types Controller
class CareerTypesController < ApplicationController
  before_action :set_career_type, only: %i[show edit update destroy]
  before_action :set_page_title
  authorize_resource

  def index
    @career_types = CareerType.includes(:industries).page(params[:page]).per_page(10).decorate
  end

  def show; end

  def new
    @career_type = CareerType.new
  end

  def edit; end

  def create
    @career_type = CareerType.new(career_type_params.except(:adjacent_career_type_ids))

    if @career_type.save
      handle_adjacent_career_types
      redirect_to career_types_path, notice: 'Career type was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @career_type.update(career_type_params.except(:adjacent_career_type_ids))
      update_career_adjacencies
      redirect_to edit_career_type_path(@career_type), notice: 'Career type was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @career_type.destroy
    redirect_to career_types_url, notice: 'Career type was successfully destroyed.'
  rescue ActiveRecord::RecordNotFound
    redirect_to career_types_url, alert: 'Career type not found.', status: :see_other
  end

  private

  def set_page_title
    @page_title = 'Career Types'
  end

  def set_career_type
    @career_type = CareerType.includes(:career_adjacencies, career_adjacencies: :adjacent).find(params[:id])
  end

  def career_type_params
    params.require(:career_type).permit(:title, :description, industry_ids: [], adjacent_career_type_ids: [])
  end

  def update_career_adjacencies
    return unless params[:career_type][:adjacent_career_type_ids]

    # Get the new adjacency ID from the dropdown
    new_adjacency_id = params[:career_type][:adjacent_career_type_ids].reject(&:blank?).first

    # Only create new adjacency if it doesn't already exist
    return unless new_adjacency_id && !@career_type.career_adjacencies.exists?(adjacent_id: new_adjacency_id)

    return unless @career_type.career_adjacencies.create(adjacent_id: new_adjacency_id)

    CareerAdjacencyUpdateJob.perform_later(@career_type.id)
  end

  def handle_adjacent_career_types
    return unless params[:career_type][:adjacent_career_type_ids].present?

    adjacent_id = params[:career_type][:adjacent_career_type_ids].reject(&:blank?).first
    return unless adjacent_id && @career_type.career_adjacencies.create(adjacent_id: adjacent_id)

    CareerAdjacencyUpdateJob.perform_later(@career_type.id)
  end
end
