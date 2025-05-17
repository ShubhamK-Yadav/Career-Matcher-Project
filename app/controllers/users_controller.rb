# frozen_string_literal: true

# User Controller
class UsersController < ApplicationController
  before_action :set_user, only: %i[show edit update destroy]

  authorize_resource

  # GET /users
  def index
    @users = User.order(:email).paginate(page: params[:page], per_page: 10)
  end

  # GET /users/1
  def show; end

  # GET /users/new_user
  def new_user
    @new_user = User.new
  end

  # GET /users/1/edit
  def edit; end

  # POST /users/new_user
  def create_new_user
    @new_user = User.new(user_params)

    if @new_user.save
      redirect_to users_path, notice: 'User was successfully created.'
    else
      render :new_user, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /users/1
  def update
    if @user.update(user_params)
      redirect_to users_path, notice: 'User was successfully updated.', status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /users/1
  def destroy
    @user.destroy
    redirect_to users_url, notice: 'User was successfully destroyed.', status: :see_other
  end

  # POST /users/search
  def search
    @users = User.all
    if params[:search][:email].present?
      @users = @users.where('email LIKE ?',
                            "%#{User.sanitize_sql_like(params[:search][:email])}%")
    end
    @users = @users.paginate(page: params[:page], per_page: 10)
    render :index
  end

  def career_skills # rubocop:disable Metrics/AbcSize
    matcher = CareerMatcherService.new(current_user)

    current_career = if current_user.career
                       Career.includes(career_sfia_skills: :sfia_skill).find(current_user.career&.id)
                     end

    career_goal = if current_user.career_goal
                    Career.includes(career_sfia_skills: :sfia_skill).find(current_user.career_goal&.id)
                  end

    @career_match = matcher.calculate_match(current_career)
    @career_goal_match = matcher.calculate_match(career_goal)

    render :career_skills
  end

  def career_histories
    @q = CareerHistory.accessible_by(current_ability).order(changed_at: :desc).ransack(params[:q])
    @career_histories = @q.result
    @career_histories = @career_histories.page(params[:page]).per_page(10).decorate
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_user
    @user = User.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :role)
  end
end
