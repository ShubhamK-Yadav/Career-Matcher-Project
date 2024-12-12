# frozen_string_literal: true

# Service class for reports
class ReportService
  def initialize(current_datetime = DateTime.now)
    @current_datetime = current_datetime
  end

  def interests_report
    {
      last_week: count_interests_since(1.week),
      last_six_months: count_interests_since(6.months),
      last_twelve_months: count_interests_since(12.months),
      by_country: group_interests_by(:country),
      by_plan: group_interests_by(:plan).to_a.reverse.to_h
    }
  end

  def features
    Feature.all_ordered
  end

  def geolocation_report
    {
      last_week: count_geolocation_visits_since(1.week),
      last_six_months: count_geolocation_visits_since(6.months),
      last_twelve_months: count_geolocation_visits_since(12.months),
      by_country: GeolocationVisit.group(:country).size
    }
  end

  private

  def count_interests_since(duration)
    Interest.where('created_at >= ?', @current_datetime - duration).size
  end

  def group_interests_by(attribute)
    Interest.group(attribute).count
  end

  def count_geolocation_visits_since(duration)
    GeolocationVisit.where('created_at >= ?', @current_datetime - duration).size
  end
end
