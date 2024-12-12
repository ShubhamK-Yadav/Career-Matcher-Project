# frozen_string_literal: true

class ReportService
  def initialize(current_datetime = DateTime.now)
    @current_datetime = current_datetime
  end

  def interests_report
    {
      last_week: Interest.where('created_at >= ?', @current_datetime - 1.week).size,
      last_six_months: Interest.where('created_at >= ?', @current_datetime - 6.months).size,
      last_twelve_months: Interest.where('created_at >= ?', @current_datetime - 12.months).size,
      by_country: Interest.group(:country).count,
      by_plan: Interest.group(:plan).count.to_a.reverse.to_h
    }
  end

  def features
    Feature.all_ordered
  end

  def geolocation_report
    {
      last_week: GeolocationVisit.where('created_at >= ?', @current_datetime - 1.week).size,
      last_six_months: GeolocationVisit.where('created_at >= ?', @current_datetime - 6.months).size,
      last_twelve_months: GeolocationVisit.where('created_at >= ?', @current_datetime - 12.months).size,
      by_country: GeolocationVisit.group(:country).size
    }
  end
end