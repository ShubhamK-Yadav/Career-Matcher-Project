# frozen_string_literal: true

require 'date'

# Reports
class ReportsController < ApplicationController
  authorize_resource class: false

  def index # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    authorize! :index, :report

    current_datetime = DateTime.now
    last_week = current_datetime - 1.weeks
    last_six_months = current_datetime - 6.months
    last_twelve_months = current_datetime - 12.months

    @interests_last_week = Interest.where('created_at >= ?', last_week).size
    @interests_last_six_months = Interest.where('created_at >= ?', last_six_months).size
    @interests_last_twelve_months = Interest.where('created_at >= ?', last_twelve_months).size

    @interests_counts = Interest.group(:country).count

    @interests_plans = Interest.group(:plan).count.to_a.reverse.to_h

    @features = Feature.all_ordered
  end
end
