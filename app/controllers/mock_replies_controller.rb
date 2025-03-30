# frozen_string_literal: true

# MockRepliesController
class MockRepliesController < ApplicationController
  before_action :authenticate_user!
  load_and_authorize_resource

  def create
    @mock_interview = MockInterview.find(params[:mock_interview_id])
    @mock_reply = @mock_interview.mock_replies.build(mock_reply_params)
    @mock_reply.user = current_user

    if @mock_reply.save
      redirect_to mock_interviews_path, notice: 'Reply added!'
    else
      redirect_to mock_interviews_path, alert: 'Error adding reply!'
    end
  end

  private

  def mock_reply_params
    params.require(:mock_reply).permit(:content)
  end
end
