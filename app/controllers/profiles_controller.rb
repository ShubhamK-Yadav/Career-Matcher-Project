# frozen_string_literal: true

# Profiles Controller
class ProfilesController < ApplicationController # rubocop:disable Metrics/ClassLength
  before_action :authenticate_user!
  before_action :set_user
  before_action :set_page_title

  def show
    @user = User.includes(user_sfia_skills: :sfia_skill, user_qualifications: :qualification).find(current_user.id)
  end

  def edit; end

  def update # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
    if profile_params[:career_id].present? && @user.career_id != profile_params[:career_id]
      if Career.exists?(profile_params[:career_id])
        CareerHistory.create!(user: @user, career_id: profile_params[:career_id], changed_at: Time.current)
      else
        flash.now[:alert] = 'Selected career does not exist.'
        return render :edit, status: :unprocessable_entity
      end
    end

    if @user.update(profile_params)
      redirect_to profile_path, notice: 'Profile updated successfully!'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def edit_skills
    @user = current_user
    @user = User.find(@user.id)
    load_skills
    @user.user_sfia_skills.build if @user.user_sfia_skills.blank?
  end

  def update_skills
    deduplicate_skills

    if @user.update(user_skills_params)
      redirect_to profile_path, notice: 'Skills updated successfully!'
    else
      load_skills
      render :edit_skills, status: :unprocessable_entity
    end
  end

  def edit_qualifications # rubocop:disable Metrics/AbcSize
    @user = current_user
    @user = User.find(@user.id)

    load_qualifications
    @user.user_qualifications.build if @user.user_qualifications.blank?

    @qualifications = Qualification.order(:prefix, :title)
    @qualification_grades_map = Qualification.pluck(:id, :grade_format).to_h
    @qualifications_data = @qualifications.map { |q| { id: q.id, prefix: q.prefix, title: q.title } }.to_json
  end

  def update_qualifications
    deduplicate_qualifications

    if @user.update(user_qualifications_params)
      redirect_to profile_path, notice: 'Qualifications updated successfully!'
    else
      load_qualifications
      render :edit_qualifications, status: :unprocessable_entity
    end
  end

  def edit_password; end

  def update_password
    if @user.update_with_password(password_params)
      bypass_sign_in(@user) # stops user from being signed out
      redirect_to profile_path, notice: 'Password updated successfully!'
    else
      render :edit_password, status: :unprocessable_entity
    end
  end

  def become_paid
    if @user.update(user_type: :paid)
      redirect_to profile_path, notice: 'You are now a paid user!'
    else
      redirect_to profile_path, alert: 'Failed to upgrade to paid user.'
    end
  end

  def become_free
    if @user.update(user_type: :free)
      redirect_to profile_path, notice: 'You are now a free user!'
    else
      redirect_to profile_path, alert: 'Failed to downgrade to free user.'
    end
  end

  private

  def set_page_title
    @page_title = 'Profile'
  end

  def set_user
    @user = current_user
  end

  def load_skills
    @sfia_skills = SfiaSkill.order(:title)
    @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }
  end

  def load_qualifications
    # Eager loads associations to prevent N+1 queries
    @qualifications = Qualification.order(:prefix, :title)

    # Prepares the qualification grade mapping for the view
    @qualification_grades_map = {}
    @qualifications.each do |qual|
      @qualification_grades_map[qual.id] = qual.grade_format
    end

    # Passes the grade formats to the view
    @grade_formats = Qualification::GRADE_FORMATS

    @education_levels = (1..8).map { |grade| ["Grade #{grade}", grade] }
  end

  def profile_params
    params.require(:user).permit(:name, :email, :bio, :location, :career_id, :career_goal_id)
  end

  def password_params
    params.require(:user).permit(:current_password, :password, :password_confirmation)
  end

  def user_skills_params
    params.require(:user).permit(user_sfia_skills_attributes: %i[id sfia_skill_id sfia_level _destroy])
  end

  def user_qualifications_params
    params.require(:user).permit(user_qualifications_attributes: %i[id qualification_id grade selected_prefix _destroy])
  end

  # fail safe when the dynamic removal of selected skills from the dropdown does not work
  def deduplicate_skills
    return unless params[:user] && params[:user][:user_sfia_skills_attributes]

    seen = Set.new
    params[:user][:user_sfia_skills_attributes].reject! do |_, skill_attrs|
      key = skill_attrs[:sfia_skill_id]
      dup = seen.include?(key)
      seen << key
      dup
    end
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
