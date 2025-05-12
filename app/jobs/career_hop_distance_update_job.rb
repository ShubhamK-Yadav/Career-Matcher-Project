# frozen_string_literal: true

# Job to update hop distances for a career
class CareerHopDistanceUpdateJob < ApplicationJob
  queue_as :low_priority

  # Retry up to 3 times with exponential backoff
  retry_on StandardError, wait: :exponentially_longer, attempts: 3

  # Discard job if deserialization fails
  discard_on ActiveJob::DeserializationError

  # Add callbacks for monitoring
  before_enqueue do |job|
    career_or_id = job.arguments.first
    career_id = career_or_id.is_a?(Career) ? career_or_id.id : career_or_id
    Rails.logger.info "Enqueuing hop distance update job for career #{career_id}"
  end

  after_enqueue do |job|
    career_or_id = job.arguments.first
    career_id = career_or_id.is_a?(Career) ? career_or_id.id : career_or_id
    Rails.logger.info "Hop distance update job enqueued for career #{career_id}"
  end

  before_perform do |job|
    career_or_id = job.arguments.first
    career_id = career_or_id.is_a?(Career) ? career_or_id.id : career_or_id
    Rails.logger.info "Starting hop distance update for career #{career_id}"
  end

  after_perform do |job|
    career_or_id = job.arguments.first
    career_id = career_or_id.is_a?(Career) ? career_or_id.id : career_or_id
    Rails.logger.info "Completed hop distance update for career #{career_id}"
  end

  def self.already_running?
    # Check if there are any running jobs in the queue
    Delayed::Job.where(queue: 'low_priority')
                .where('handler LIKE ?', "%#{name}%")
                .where('locked_at IS NOT NULL')
                .exists?
  end

  def perform(career_or_id = nil) # rubocop:disable Metrics/MethodLength,Metrics/AbcSize
    # Use job.arguments.first if no argument provided
    career_or_id ||= arguments.first
    # Handle both Career objects and IDs
    begin
      career = career_or_id.is_a?(Career) ? career_or_id : Career.find(career_or_id)
    rescue ActiveRecord::RecordNotFound => e
      Rails.logger.warn "Career not found for hop distance update: #{e.message}"
      return
    end

    service = CareerHopDistanceService.new

    # Set initial status
    update_status(
      status: 'running',
      started_at: Time.current,
      completed_at: nil,
      error: nil,
      progress: 0,
      total: 1
    )

    # Update hop distances for this career
    service.recalculate_for_career(career)
    update_progress(1)

    # Update status to completed
    update_status(
      status: 'completed',
      started_at: current_status[:started_at],
      completed_at: Time.current,
      error: nil,
      progress: 1,
      total: 1
    )

    # Log success
    Rails.logger.info "Successfully updated hop distances for career #{career.id}"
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
    Rails.logger.error "Error updating hop distances: #{e.message}"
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
