# frozen_string_literal: true

# MockInterviewsController
class MockInterviewsController < ApplicationController
  before_action :set_mock_interview, only: %i[show destroy]

  authorize_resource

  def index
    @mock_interviews = MockInterview.accessible_by(current_ability).page(params[:page]).per_page(10)
  end

  def show
    @mock_replies = @mock_interview.mock_replies.page(params[:page]).per_page(10)
  end

  def create
    default_question = 'What is recent problem you had and how did you fix it?'
    question = InterviewQuestion.find(InterviewQuestion.pluck(:id).sample).content || default_question
    @mock_interview = MockInterview.new(question: question, user: current_user)

    if @mock_interview.save
      redirect_to @mock_interview, notice: 'Mock interview created.'
    else
      redirect_to mock_interview_path, notice: 'Failed to create new mock interview.'
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_mock_interview
    @mock_interview = MockInterview.find(params[:id])
  end
end
