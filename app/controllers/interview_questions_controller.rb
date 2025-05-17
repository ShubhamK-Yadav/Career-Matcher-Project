# frozen_string_literal: true

# Interview Questions Controller
class InterviewQuestionsController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_field_session

  def index
    @fields = InterviewQuestion.all_fields
  end

  def show
    redirect_to interview_questions_path and return unless current_question.present?

    @question = current_question
    @show = params[:toggle] == 'true'
  end

  def next
    redirect_to interview_questions_path and return unless current_field.present?

    session[:current_interview_question] = InterviewQuestion.random_question_in_field(current_field)
    redirect_to interview_question_show_path(toggle: 'false')
  end

  def start
    session[:current_interview_question_field] = params[:field]
    redirect_to interview_question_next_path
  end

  private

  def current_field
    session[:current_interview_question_field]
  end

  def current_question
    session[:current_interview_question]
  end

  def ensure_field_session
    session[:current_interview_question_field] ||= ''
  end

  def interview_question_params
    params.require(:interview_question).permit(:content, :answer, :field)
  end
end
