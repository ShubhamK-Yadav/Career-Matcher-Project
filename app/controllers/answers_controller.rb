class AnswersController < ApplicationController
  def new
    @question = Question.find(params[:question_id])
    @answer = @question.build_answer
  end

  def create
    @question = Question.find(params[:question_id])
    @answer = @question.build_answer(answer_params)
    if @answer.save
      @question.update(status: "answered")
      redirect_to questions_path, notice: "Answer added successfully!"
    else
      redirect_to questions_path, alert: "Failed to submit your answer. Please try again."
    end
  end

  private

  def answer_params
    params.require(:answer).permit(:content)
  end
end
