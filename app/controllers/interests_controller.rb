# frozen_string_literal: true

# Interest Controller
class InterestsController < ApplicationController
  before_action :authenticate_user!, only: %i[index]
  skip_before_action :authenticate_user!, only: %i[new create]
  before_action :set_page_title
  authorize_resource

  def index
    @interests = Interest.includes(:plan).order(created_at: :desc)
  end

  def new
    @plan = Plan.find(params[:plan_id]) if params[:plan_id]
    @interest = Interest.new
  end

  def create
    @interest = Interest.new(interest_params)
    @interest.journey = session.to_h.key?('journey') ? session[:journey] : []
    if @interest.save
      redirect_to root_path, notice: 'Thank you for registering your interest! We will contact you soon.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_page_title
    @page_title = 'Interests'
  end

  def interest_params
    params.require(:interest).permit(:plan_id, :name, :email, :country)
  end
end
