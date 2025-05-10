# frozen_string_literal: true

# Job to update hop distances for a career and its affected careers
class CareerHopDistanceUpdateJob < ApplicationJob
  queue_as :low_priority

  # Retry up to 3 times with exponential backoff
  retry_on StandardError, wait: :exponentially_longer, attempts: 3

  # Discard job if deserialization fails
  discard_on ActiveJob::DeserializationError

  # Add callbacks for monitoring
  before_enqueue do |job|
    Rails.logger.info "Enqueuing hop distance update job for career #{job.arguments.first}"
  end

  after_enqueue do |job|
    Rails.logger.info "Hop distance update job enqueued for career #{job.arguments.first}"
  end

  before_perform do |job|
    Rails.logger.info "Starting hop distance update for career #{job.arguments.first}"
  end

  after_perform do |job|
    Rails.logger.info "Completed hop distance update for career #{job.arguments.first}"
  end

  def perform(career) # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    service = CareerHopDistanceService.new

    # Get all careers that need their hop distances updated
    affected_careers = (career.successors + career.predecessors + career.adjacent_careers).uniq
    total_careers = affected_careers.size + 1 # +1 for the current career

    # Set initial status
    update_status(
      status: 'running',
      started_at: Time.current,
      completed_at: nil,
      error: nil,
      progress: 0,
      total: total_careers
    )

    # Update hop distances for this career
    service.recalculate_for_career(career)
    update_progress(1)

    # Update hop distances for affected careers
    affected_careers.each_with_index do |other_career, index|
      service.recalculate_for_career(other_career)
      update_progress(index + 2) # +2 because we've already processed the current career
    end

    # Update status to completed
    update_status(
      status: 'completed',
      started_at: current_status[:started_at],
      completed_at: Time.current,
      error: nil,
      progress: total_careers,
      total: total_careers
    )

    # Log success
    Rails.logger.info "Successfully updated hop distances for career #{career_id} " \
                      "and #{affected_careers.size} affected careers"
  rescue ActiveRecord::RecordNotFound => e
    # Update status to failed
    update_status(
      status: 'failed',
      started_at: current_status[:started_at],
      completed_at: Time.current,
      error: "Career #{career_id} not found",
      progress: 0,
      total: 0
    )
    Rails.logger.error "Career #{career_id} not found for hop distance update"
    raise e
  rescue StandardError => e
    # Update status to failed
    update_status(
      status: 'failed',
      started_at: current_status[:started_at],
      completed_at: Time.current,
      error: e.message,
      progress: 0,
      total: 0
    )
    Rails.logger.error "Error updating hop distances for career #{career_id}: #{e.message}"
    raise e
  end

  private

  def update_status(status_update)
    current = current_status
    new_status = current.merge(status_update)
    Rails.cache.write('career_hop_recalculation_status', new_status)
  end

  def update_progress(progress)
    update_status(
      status: 'running',
      started_at: current_status[:started_at],
      completed_at: nil,
      error: nil,
      progress: progress,
      total: current_status[:total]
    )
  end

  def current_status
    Rails.cache.read('career_hop_recalculation_status') || {
      status: 'pending',
      started_at: nil,
      completed_at: nil,
      error: nil,
      progress: 0,
      total: 0
    }
  end
end
