# frozen_string_literal: true

# Review Controller
class ReviewsController < ApplicationController
  before_action :landing_page_journey
  before_action :set_review, only: %i[show edit update destroy]
  before_action :set_review_like_dislike, only: %i[like dislike archive]
  skip_before_action :authenticate_user!, only: %i[index show new create like dislike]
  before_action :set_page_title
  authorize_resource

  # GET /reviews
  def index
    @reviews = Review.accessible_by(current_ability)
  end

  # GET /reviews/1
  def show; end

  # GET /reviews/new
  def new
    @review = Review.new
  end

  # GET /reviews/1/edit
  def edit; end

  # POST /reviews
  def create
    @review = Review.new(review_params)
    @review.likes = 0
    @review.dislikes = 0
    @review.archived = false

    if @review.save
      redirect_to reviews_path, notice: 'Review was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /reviews/1
  def update
    if @review.update(review_params)
      redirect_to @review, notice: 'Review was successfully updated.', status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def like
    @review.likes += 1
    if @review.save
      redirect_to reviews_path, notice: 'Review was successfully liked.'
    else
      redirect_to reviews_path, notice: 'Error occurred. Try later.'
    end
  end

  def dislike
    @review.dislikes += 1
    if @review.save
      redirect_to reviews_path, notice: 'Review was successfully disliked.'
    else
      redirect_to reviews_path, notice: 'Error occurred. Try later.'
    end
  end

  def archive
    @review.archived = !@review.archived
    if @review.save
      redirect_to reviews_path, notice: 'Review was successfully archived toggled.'
    else
      redirect_to reviews_path, notice: 'Error occurred. Try later.'
    end
  end

  # DELETE /reviews/1
  def destroy
    @review.destroy
    redirect_to reviews_url, notice: 'Review was successfully destroyed.', status: :see_other
  end

  def sort # rubocop:disable Metrics/MethodLength
    @reviews = Review.accessible_by(current_ability)

    case params[:sort][:type]
    when 'Stars'
      @reviews = @reviews.order(stars: :desc)
    when 'Likes'
      @reviews = @reviews.order(likes: :desc)
    when 'Dislikes'
      @reviews = @reviews.order(dislikes: :desc)
    end

    @reviews = @reviews.reverse if params[:sort][:order] == 'Asc'

    render :index
  end

  private

  def set_page_title
    @page_title = 'Reviews'
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_review
    @review = Review.find(params[:id])
  end

  def set_review_like_dislike
    @review = Review.find(params[:review_id])
  end

  # Only allow a list of trusted parameters through.
  def review_params
    params.require(:review).permit(:content, :name, :stars, :likes, :dislikes, :archived)
  end
end
