# frozen_string_literal: true

require 'date'

# Reports
class ReportsController < ApplicationController
  authorize_resource class: false

  def index # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    authorize! :index, :report

    current_datetime = DateTime.now

    @interests_last_week = Interest.where('created_at >= ?', current_datetime - 1.weeks).size
    @interests_last_six_months = Interest.where('created_at >= ?', current_datetime - 6.months).size
    @interests_last_twelve_months = Interest.where('created_at >= ?', current_datetime - 12.months).size

    @interests_counts = Interest.group(:country).count

    @interests_plans = Interest.group(:plan).count.to_a.reverse.to_h

    @features = Feature.all_ordered

    @visits_last_week = GeolocationVisit.where('created_at >= ?', current_datetime - 1.weeks).size
    @visits_last_six_months = GeolocationVisit.where('created_at >= ?', current_datetime - 6.months).size
    @visits_last_twelve_months = GeolocationVisit.where('created_at >= ?', current_datetime - 12.months).size

    @geolocation_visit = GeolocationVisit.group(:country).size
  end
end
