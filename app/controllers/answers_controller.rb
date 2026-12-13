# Answers posted on a question.
#
# Routes: nested +resources :answers, only: %i[create destroy]+ under
# +/questions/:question_id+.
# Auth: sign-in required (+authenticate_user!+); Pundit AnswerPolicy — any
# signed-in user may answer, only the answer's author or an admin may delete.
class AnswersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_question

  # +POST /questions/:question_id/answers+ — adds an answer by the current user
  # and redirects to the question, with an alert listing errors if it is invalid.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the question does not exist
  # @raise [Pundit::NotAuthorizedError] if AnswerPolicy#create? denies it
  def create
    @answer = @question.answers.build(answer_params.merge(user: current_user))
    authorize @answer

    if @answer.save
      redirect_to @question, notice: "Your answer was submitted."
    else
      redirect_to @question, alert: "Your answer could not be saved: #{@answer.errors.full_messages.to_sentence}."
    end
  end

  # +DELETE /questions/:question_id/answers/:id+ — deletes the answer and
  # redirects to the question (303).
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the question is missing or the
  #   answer does not belong to it
  # @raise [Pundit::NotAuthorizedError] unless the user wrote the answer or is
  #   an admin
  def destroy
    @answer = @question.answers.find(params[:id])
    authorize @answer
    @answer.destroy!
    redirect_to @question, notice: "Answer deleted.", status: :see_other
  end

  private

  # Loads the parent question from +params[:question_id]+.
  #
  # @return [Question]
  def set_question
    @question = Question.find(params[:question_id])
  end

  # Strong params for an answer: +body+ only.
  #
  # @return [ActionController::Parameters]
  def answer_params
    params.expect(answer: [ :body ])
  end
end
