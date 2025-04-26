# frozen_string_literal: true

require 'date'

# Reports
class ReportsController < ApplicationController
  authorize_resource class: false

  def index
    authorize! :index, :report

    report_service = ReportService.new

    interest_reports_values(report_service)
    geolocation_reports_values(report_service)
    @conversion_rate = User.conversion_rate
    @visitor_to_user_conversion_rate = User.visitor_to_user_conversion_rate

    @features = report_service.features
  end

  private

  def interest_reports_values(report_service)
    @interests_report = report_service.interests_report
    @interests_plans = @interests_report[:by_plan]
    @interests_counts = @interests_report[:by_country]
    @interests_last_week = @interests_report[:last_week]
    @interests_last_six_months = @interests_report[:last_six_months]
    @interests_last_twelve_months = @interests_report[:last_twelve_months]
  end

  def geolocation_reports_values(report_service)
    geolocation_report = report_service.geolocation_report
    @visits_last_week = geolocation_report[:last_week]
    @visits_last_six_months = geolocation_report[:last_six_months]
    @visits_last_twelve_months = geolocation_report[:last_twelve_months]
    @geolocation_visit = geolocation_report[:by_country]
  end
end
