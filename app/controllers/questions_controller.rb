# frozen_string_literal: true

# Questions Controller
class QuestionsController < ApplicationController
  before_action :set_question, only: [:archive]
  skip_before_action :authenticate_user!, only: %i[index new create]
  authorize_resource
  
  def index
    @questions = Question.accessible_by(current_ability)
  end

  def new
    @question = Question.new
  end

  def archive
    @question.archived = !@question.archived
    if @question.save
      redirect_to questions_path, notice: @question.archived ? 'Question archived successfully.' : 'Question unarchived successfully.'
    else
      redirect_to questions_path, notice: 'Error occurred. Could not toggle archive.'
    end
  end

  def create
    @question = Question.new(question_params)
    if @question.save
      redirect_to questions_path, notice: 'Your question has been submitted!'
    else
      render :new
    end
  end

  private

  def set_question
    @question = Question.find(params[:question_id])
  end

  def question_params
    params.require(:question).permit(:content, :email)
  end
end
