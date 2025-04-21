# frozen_string_literal: true

# Qualifications Controller
class QualificationsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_qualification, only: %i[show edit update destroy]
  authorize_resource

  def index
    @qualifications = filtered_qualifications
    @q = @qualifications.ransack(params[:q])
    @qualifications = @q.result.page(params[:page]).per_page(20)
  end

  def show; end

  def new
    @qualification = Qualification.new
  end

  def edit; end

  def create
    @qualification = Qualification.new(qualification_params)

    if @qualification.save
      redirect_to @qualification, notice: 'Qualification was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @qualification.update(qualification_params)
      redirect_to @qualification, notice: 'Qualification was successfully updated.', status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @qualification.destroy
    redirect_to qualifications_url, notice: 'Qualification was successfully destroyed.', status: :see_other
  end

  def edit_user_qualifications
    @user = current_user
    load_qualifications
    @user.user_qualifications.build if @user.user_qualifications.empty?
  end

  def update_user_qualifications
    @user = current_user
    deduplicate_qualifications

    if @user.update(user_qualifications_params)
      redirect_to profile_path, notice: 'Qualifications updated successfully!'
    else
      load_qualifications
      render :edit_user_qualifications, status: :unprocessable_entity
    end
  end

  private

  def set_qualification
    @qualification = Qualification.find(params[:id])
  end

  def load_qualifications
    @qualifications = Qualification.order(:title)
    @education_levels = (1..8).map { |level| ["Level #{level}", level] }
  end

  def filtered_qualifications
    qualifications = Qualification.all
    return qualifications unless params[:search].present?

    qualifications = filter_by_title(qualifications)
    filter_by_prefix(qualifications)
  end

  def filter_by_title(qualifications)
    title = params.dig(:search, :title)
    return qualifications unless title.present?

    sanitized = Qualification.sanitize_sql_like(title)
    qualifications.where('title ILIKE ?', "%#{sanitized}%")
  end

  def filter_by_prefix(qualifications)
    prefix = params.dig(:search, :prefix)
    return qualifications unless prefix.present?

    sanitized = Qualification.sanitize_sql_like(prefix)
    qualifications.where('prefix ILIKE ?', "%#{sanitized}%")
  end

  def qualification_params
    params.require(:qualification).permit(:title, :prefix, :description, :education_level, :grade_format)
  end

  def user_qualifications_params
    params.require(:user).permit(user_qualifications_attributes: %i[id qualification_id grade _destroy])
  end

  def deduplicate_qualifications
    return unless params[:user] && params[:user][:user_qualifications_attributes]

    seen = Set.new
    params[:user][:user_qualifications_attributes].reject! do |_, qualification_attrs|
      key = qualification_attrs[:qualification_id]
      dup = seen.include?(key)
      seen << key
      dup
    end
  end
end
