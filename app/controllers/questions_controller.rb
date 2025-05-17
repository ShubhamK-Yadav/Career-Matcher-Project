# frozen_string_literal: true

# Questions Controller
class QuestionsController < ApplicationController
  before_action :landing_page_journey
  before_action :set_question, only: %i[like dislike star archive]
  skip_before_action :authenticate_user!, only: %i[index new create like dislike star]
  before_action :set_page_title
  authorize_resource

  def index
    @questions = Question.accessible_by(current_ability)
  end

  def new
    @question = Question.new
  end

  def create
    @question = Question.new(question_params)
    @question.likes = 0
    @question.dislikes = 0
    @question.stars = 0
    @question.archived = false

    if @question.save
      redirect_to questions_path, notice: 'Your question has been submitted!'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def like
    @question = Question.find(params[:id])
    @question.increment!(:likes)
    if @question.save
      redirect_to questions_path, notice: 'Question was successfully liked.'
    else
      redirect_to questions_path, notice: 'Error occurred. Try later.'
    end
  end

  def dislike
    @question = Question.find(params[:id])
    @question.increment!(:dislikes)
    if @question.save
      redirect_to questions_path, notice: 'Question was successfully disliked.'
    else
      redirect_to questions_path, notice: 'Error occurred. Try later.'
    end
  end

  def star
    @question.stars = params[:question][:stars].to_i
    if @question.save
      redirect_to questions_path, notice: 'Question was successfully rated.'
    else
      redirect_to questions_path, notice: 'Error occurred. Try later.'
    end
  end

  def archive
    @question.archived = !@question.archived
    if @question.save
      redirect_to questions_path,
                  notice: @question.archived ? 'Question archived successfully.' : 'Question unarchived successfully.'
    else
      redirect_to questions_path, notice: 'Error occurred. Could not toggle archive.'
    end
  end

  private

  def set_page_title
    @page_title = 'FAQ'
  end

  def set_question
    @question = Question.find_by(id: params[:id])
    return if @question

    redirect_to questions_path, notice: 'Question not found.'
  end

  def question_params
    params.require(:question).permit(:content, :email)
  end
end
