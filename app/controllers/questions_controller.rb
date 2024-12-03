# frozen_string_literal: true

# Questions Controller
class QuestionsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[index new create]
  authorize_resource
  
  def index
    @questions = Question.includes(:answer).all
  end

  def new
    @question = Question.new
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

  def question_params
    params.require(:question).permit(:content, :email)
  end
end
