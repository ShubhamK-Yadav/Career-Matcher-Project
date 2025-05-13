# frozen_string_literal: true

# Job to update hop distances when career adjacencies change
class CareerAdjacencyUpdateJob < ApplicationJob
  queue_as :default

  def perform(career_type_id) # rubocop:disable Metrics/MethodLength
    begin
      career_type = CareerType.find(career_type_id)
    rescue ActiveRecord::RecordNotFound => e
      Rails.logger.warn "Career type not found for adjacency update: #{e.message}"
      return
    end
    service = CareerHopDistanceService.new
    service.recalculate_for_career_type(career_type)
  rescue StandardError => e
    Rails.logger.error "Error updating career adjacencies: #{e.message}"
    raise e
  end
end
