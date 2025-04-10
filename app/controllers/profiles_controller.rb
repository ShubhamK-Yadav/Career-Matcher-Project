# frozen_string_literal: true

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
  end

  def update_skills
    if @user.update(skills_params)
      redirect_to profile_path, notice: 'Profile updated successfully!'
    else
      @sfia_skills = SfiaSkill.order(:title)
      render :edit, status: :unprocessable_entity
    end
  end

  def edit_password; end

  def update_password
    if @user.update_with_password(password_params)
      bypass_sign_in(@user) #stops user from being signed out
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

  def skills_params
    params.require(:user).permit(sfia_skill_ids: [])
  end
end
