# frozen_string_literal: true

class ProfilesController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_normal_user
  before_action :set_user

  def show; end

  def edit
    @sfia_skills = SfiaSkill.order(:title)
  end

  def update
    if @user.update(user_params)
      redirect_to profile_path, notice: 'Profile updated successfully!'
    else
      @sfia_skills = SfiaSkill.order(:title)
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_user
    @user = current_user
  end

  def user_params
    params.require(:user).permit(:name, :bio, :location, sfia_skill_ids: [])
  end

  def ensure_normal_user
    redirect_to root_path, alert: 'Access denied!' unless current_user.normal?
  end
end
