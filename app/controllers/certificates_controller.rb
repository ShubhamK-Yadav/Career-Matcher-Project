# frozen_string_literal: true

class CertificatesController < ApplicationController # rubocop:disable Style/Documentation
  def index
    @certificates = Certificate.all
  end

  def search # rubocop:disable Metrics/AbcSize,Metrics/MethodLength
    @certificates = Certificate.all
    if params[:search][:search_field].present?
      @by_name = @certificates.where('name ILIKE ?',
                                     "%#{Certificate.sanitize_sql_like(params[:search][:search_field])}%")
      @by_area = @certificates.where('related_areas ILIKE ?',
                                     "%#{Certificate.sanitize_sql_like(params[:search][:search_field])}%")
      @by_category = @certificates.where('category ILIKE ?',
                                         "%#{Certificate.sanitize_sql_like(params[:search][:search_field])}%")
    end
    @certificates = @by_name.or(@by_area).or(@by_category)
    render :index
  end

  def show
    @certificate = Certificate.find(params[:id])
  end
end
