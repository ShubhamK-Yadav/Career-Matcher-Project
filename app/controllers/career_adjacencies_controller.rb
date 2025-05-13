# frozen_string_literal: true

# Careers Controller
class CareerAdjacenciesController < ApplicationController
  before_action :set_career_type, only: %i[create destroy]

  authorize_resource

  # POST /career_types/id/career_adjacency/adjacent_id
  def create
    career_adjacency = CareerAdjacency.new(career_type_id: params[:career_type_id],
                                           adjacent_id: params[:career_adjacency][:adjacent_id])

    if career_adjacency.save
      CareerAdjacencyUpdateJob.perform_later(params[:career_type_id])
      redirect_to @career_type, notice: 'Career adjacent was successfully added.'
    else
      redirect_to edit_career_type_path(@career_type), notice: 'Career adjacent failed to be added.'
    end
  end

  # DELETE /career_types/id/career_adjacency/adjacent_id
  def destroy
    adjacent = @career_type.career_adjacencies.find(params[:id])
    if adjacent.destroy
      CareerAdjacencyUpdateJob.perform_later(params[:career_type_id])
      redirect_to edit_career_type_path(@career_type), notice: 'Career adjacent was successfully removed.',
                                                       status: :see_other
    else
      redirect_to edit_career_type_path(@career_type), alert: 'Failed to remove career adjacent.', status: :see_other
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to edit_career_type_path(@career_type), alert: 'Career adjacent not found.', status: :see_other
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_career_type
    @career_type = CareerType.find(params[:career_type_id])
  end

  # Only allow a list of trusted parameters through.
  def career_adjacencies_params
    params.require(:career_adjacencies).permit(:id, :adjacent_id)
  end
end
