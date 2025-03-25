# frozen_string_literal: true

# Interest Controller
class InterviewQuestionsController < ApplicationController
  before_action :authenticate_user!, :init

  # index displays the questions
  def index
    @fields = InterviewQuestion.all_fields
  end

  def show
    puts "InterviewQuestionsController::show #{params[:field]}"
    session[:current_interview_question] =
      InterviewQuestion.random_question_in_field(session[:current_interview_question_field])
    @question = session[:current_interview_question]
    @show = params[:toggle] == 'true'
  end

  def next
    session[:current_interview_question] =
      InterviewQuestion.random_question_in_field(session[:current_interview_question_field])
    redirect_to interview_question_show_path(field: params[:field])
  end

  def start
    session[:current_interview_question_field] = params[:field]
    puts "InterviewQuestionsController::start #{params.inspect}"
    self.next
  end

  private

  def init
    session[:current_interview_question_field] = '' if session[:current_interview_question_field].nil?
  end

  # Only allow a list of trusted parameters through.
  def interview_question_params
    params.require(:interview_question).permit(:content, :answer, :field)
  end
end
