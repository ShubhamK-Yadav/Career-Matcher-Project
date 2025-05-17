# frozen_string_literal: true

# MockInterviewsController
class MockInterviewsController < ApplicationController
  before_action :set_mock_interview, only: %i[show destroy]
  before_action :set_page_title

  authorize_resource

  def index
    @mock_interviews = MockInterview.accessible_by(current_ability)
                                    .includes(:mock_replies).order(sorted_mock)
  end

  def sorted_mock
    sort_param = params[:sort].presence_in(%w[created_at replies]) || 'created_at'
    case sort_param
    when 'replies'
      Arel.sql('(SELECT COUNT(*) FROM mock_replies WHERE mock_replies.mock_interview_id = mock_interviews.id) DESC')
    else
      'created_at DESC'
    end
  end

  def show
    @mock_replies = MockReply.where(mock_interview_id: params[:id]).includes(:user)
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

  def set_page_title
    @page_title = 'Mock Interviews'
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_mock_interview
    @mock_interview = MockInterview.find(params[:id])
  end
end
