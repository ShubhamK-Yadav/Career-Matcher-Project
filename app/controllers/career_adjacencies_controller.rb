# frozen_string_literal: true

# Careers Controller
class CareerAdjacenciesController < ApplicationController
  before_action :set_career, only: %i[create destroy]

  authorize_resource

  # POST /careers/id/career_adjacency/adjacent_id
  def create
    career_adjacency = CareerAdjacency.new(career_id: params[:career_id],
                                           adjacent_id: params[:career_adjacency][:adjacent_id])

    if career_adjacency.save
      redirect_to @career, notice: 'Career adjacent was successfully added.'
    else
      redirect_to edit_career_path(@career), notice: 'Career adjacent failed to be added.'
    end
  end

  # DELETE /careers/id/career_adjacency/adjacent_id
  def destroy
    adjacent = @career.career_adjacencies.find_by(adjacent_id: params[:id])
    adjacent.destroy
    redirect_to edit_career_path(@career), notice: 'Career adjacent was successfully destroyed.', status: :see_other
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_career
    @career = Career.find(params[:career_id])
  end

  # Only allow a list of trusted parameters through.
  def career_adjacencies_params
    params.require(:career_adjacencies).permit(:id, :adjacent_id)
  end
end
