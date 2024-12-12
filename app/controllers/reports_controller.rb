# frozen_string_literal: true

require 'date'

# Reports
class ReportsController < ApplicationController
  authorize_resource class: false

  def index # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    authorize! :index, :report

    report_service = ReportService.new

    @interests_report = report_service.interests_report
    @interests_plans = @interests_report[:by_plan]
    @interests_counts = @interests_report[:by_country]
    @features = report_service.features
    @geolocation_report = report_service.geolocation_report
    @geolocation_visit = @geolocation_report[:by_country]
  end
end
