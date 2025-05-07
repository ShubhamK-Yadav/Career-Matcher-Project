# frozen_string_literal: true

# Profiles Controller
class ProfilesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user

  def show; end

  def edit; end

  def update
    if profile_params[:current_career_id].present? && @user.current_career_id != profile_params[:current_career_id]
      CareerHistory.create!(user: @user, career_id: profile_params[:current_career_id], changed_at: Time.current)
    end

    if @user.update(profile_params)
      redirect_to profile_path, notice: 'Profile updated successfully!'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def edit_skills
    load_skills
    @user.user_sfia_skills.build if @user.user_sfia_skills.empty?
  end

  def update_skills
    deduplicate_skills

    if @user.update(user_skills_params)
      redirect_to profile_path, notice: 'Skills updated successfully!'
    else
      load_skills
      render :edit, status: :unprocessable_entity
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

  def career_histories
    @q = CareerHistory.where(user: @user).order(changed_at: :desc).ransack(params[:q])
    @career_histories = @q.result
    @career_histories = @career_histories.page(params[:page]).per_page(10).includes(:career).decorate
  end

  private

  def set_user
    @user = current_user
  end

  def load_skills
    @sfia_skills = SfiaSkill.order(:title)
    @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }
  end

  def profile_params
    params.require(:user).permit(:name, :bio, :location, :current_career_id, :career_goal_id)
  end

  def password_params
    params.require(:user).permit(:current_password, :password, :password_confirmation)
  end

  def user_skills_params
    params.require(:user).permit(user_sfia_skills_attributes: %i[id sfia_skill_id sfia_level _destroy])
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
end
