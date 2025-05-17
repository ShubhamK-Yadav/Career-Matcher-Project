# frozen_string_literal: true

# Careers Controller
class CareerPromotionsController < ApplicationController
  before_action :set_career, only: %i[create destroy]

  authorize_resource

  # POST /careers/id/carer_promotion/successor_id
  def create
    career_promotion = CareerPromotion.new(career_id: params[:career_id],
                                           successor_id: params[:career_promotion][:successor_id])

    if career_promotion.save
      redirect_to @career,
                  notice: 'Career successor was successfully added. It may take some time to update the Career Graph'
    else
      redirect_to edit_career_path(@career), alert: 'Career successor failed to be added.'
    end
  end

  # DELETE /careers/id/carer_promotion/successor_id
  def destroy
    promotion = @career.career_promotions.find_by(successor_id: params[:id])
    promotion.destroy
    redirect_to edit_career_path(@career), notice: 'Career successor was successfully destroyed.', status: :see_other
  rescue ActiveRecord::RecordNotFound
    redirect_to edit_career_path(@career), alert: 'Career successor not found.', status: :see_other
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_career
    @career = Career.find(params[:career_id])
  end

  # Only allow a list of trusted parameters through.
  def career_promotions_params
    params.require(:career_promotions).permit(:id, :successor_id)
  end
end
