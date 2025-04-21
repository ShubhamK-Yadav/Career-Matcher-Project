# frozen_string_literal: true

# Profiles Controller
class ProfilesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user

  def show; end

  def edit; end

  def update
    if @user.update(profile_params)
      redirect_to profile_path, notice: 'Profile updated successfully!'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def edit_skills
    @sfia_skills = SfiaSkill.order(:title)
    @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }
    @user.user_sfia_skills.build if @user.user_sfia_skills.empty?
  end

  def update_skills
    if @user.update(user_skills_params)
      redirect_to profile_path, notice: 'Profile updated successfully!'
    else
      @sfia_skills = SfiaSkill.order(:title)
      @sfia_levels = (1..7).map { |level| ["Level #{level}", level] }
      render :edit, status: :unprocessable_entity
    end
  end

  def edit_password; end

  def update_password
    if @user.update_with_password(password_params)
      bypass_sign_in(@user) # stops user from being signed out
      redirect_to profile_path, notice: 'Profile updated successfully!'
    else
      render :edit_password, status: :unprocessable_entity
    end
  end

  private

  def set_user
    @user = current_user
  end

  def profile_params
    params.require(:user).permit(:name, :bio, :location)
  end

  def password_params
    params.require(:user).permit(:current_password, :password, :password_confirmation)
  end

  def user_skills_params
    params.require(:user).permit(user_sfia_skills_attributes: %i[id sfia_skill_id sfia_level _destroy])
  end
end
