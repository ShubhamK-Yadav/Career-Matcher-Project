# frozen_string_literal: true

# The Answers Controller
class AnswersController < ApplicationController
  before_action :set_answer, only: %i[like dislike archive]
  authorize_resource
  
  def create
    @question = Question.find(params[:question_id])
    @answer = @question.build_answer(answer_params)
    if @answer.save
      @question.update(status: 'answered')
      redirect_to questions_path, notice: 'Answer added successfully!'
    else
      redirect_to questions_path, alert: 'Failed to submit your answer. Please try again.'
    end
  end

  def new
    @question = Question.find(params[:question_id])
    @answer = @question.build_answer
  end

  def edit
    @answer = Answer.find(params[:id])
  end

  def update
    @answer = Answer.find(params[:id])
    if @answer.update(answer_params)
      redirect_to questions_path, notice: 'Answer updated successfully!'
    else
      redirect_to questions_path, alert: 'Failed to update your answer. Please try again.'
    end
  end

  private

  def answer_params
    params.require(:answer).permit(:content)
  end
end
