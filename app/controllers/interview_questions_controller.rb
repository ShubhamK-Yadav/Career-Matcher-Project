# frozen_string_literal: true

# Interest Controller
class InterviewQuestionsController < ApplicationController
  # before_action :authenticate_user!

  # index displays the questions
  def index
    @user = current_user
    if session[:current_interview_question].nil?
      puts session[:current_interview_question]
      session[:current_interview_question] = pick_random_question('')
    end
    @question = session[:current_interview_question]
    @show = params[:toggle] == 'true'
  end

  def next
    session[:current_interview_question] = pick_random_question('')
    redirect_to interview_questions_path
  end

  def new
    @question = InterviewQuestion.new
  end

  private

  def pick_random_question(field)
    InterviewQuestion.random_question_in_field(field)
  end

  # Only allow a list of trusted parameters through.
  def interview_question_params
    params.require(:interview_question).permit(:content, :answer, :field)
  end
end
