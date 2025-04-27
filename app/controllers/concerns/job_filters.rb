# frozen_string_literal: true

# Filtering logic extracted from job controller
module JobFilters
  extend ActiveSupport::Concern

  def filtered_jobs
    Job.includes(:industry, :career_type)
       .then { |jobs| filter_by_title(jobs) }
       .then { |jobs| filter_by_industry(jobs) }
       .then { |jobs| filter_by_career_type(jobs) }
  end

  private

  def filter_by_title(jobs)
    return jobs unless params.dig(:search, :title).present?

    title = Job.sanitize_sql_like(params[:search][:title])
    jobs.where('jobs.title ILIKE ?', "%#{title}%")
  end

  def filter_by_industry(jobs)
    return jobs unless params.dig(:search, :industry_id).present?

    jobs.where(industry_id: params[:search][:industry_id])
  end

  def filter_by_career_type(jobs)
    return jobs unless params.dig(:search, :career_type_id).present?

    jobs.joins(:career).where(careers: { career_type_id: params[:search][:career_type_id] })
  end
end
