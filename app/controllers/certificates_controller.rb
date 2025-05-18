# frozen_string_literal: true

class CertificatesController < ApplicationController # rubocop:disable Style/Documentation
  before_action :authenticate_user!, only: %i[new create edit]
  before_action :set_certificate, only: %i[show edit update destroy]
  before_action :set_page_title
  authorize_resource
  def index
    @certificates = Certificate.all
    @certificates = @certificates.page(params[:page]).per_page(10)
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
      @certificates = @by_name.or(@by_area).or(@by_category)
    end
    @certificates = @certificates.page(params[:page]).per_page(10)
    render :index
  end

  def show
    @certificate = Certificate.find(params[:id])
  end

  def new
    @certificate = Certificate.new
  end

  # GET /certificate/1/edit
  def edit
    @certificate = Certificate.find(params[:id])
  end

  # PATCH/PUT /certificate/1
  def update
    if @certificate.update(certificate_params)
      redirect_to @certificate, notice: 'Certificate was successfully updated.', status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # POST /certificate
  def create
    @certificate = Certificate.new(certificate_params)

    if @certificate.save
      redirect_to @certificate, notice: 'Certificate was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  # DELETE /certificate/:id
  def destroy
    Certificate.find(params[:id]).destroy
    redirect_to certificates_path, notice: 'Certificate was successfully destroyed.', status: :see_other
  end

  private

  def set_page_title
    @page_title = 'Certificates'
  end

  def set_certificate
    @certificate = Certificate.find(params[:id])
  end

  def certificate_params
    params.require(:certificate).permit(:name, :category, :description, :external_link, :guide, :related_areas)
  end
end
