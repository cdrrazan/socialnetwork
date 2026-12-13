# Q&A questions, served as HTML and JSON.
#
# Routes: +resources :questions+ (answers are nested; see AnswersController).
# Auth: +index+ and +show+ are public; everything else requires sign-in
# (+authenticate_user!+). Pundit QuestionPolicy — any signed-in user may ask,
# only the author or an admin may edit, update or delete.
class QuestionsController < ApplicationController
  before_action :authenticate_user!, except: %i[index show]
  before_action :set_question, only: %i[show edit update destroy]

  # +GET /questions(.json)+ — renders all questions, newest first.
  #
  # @return [void]
  def index
    @questions = Question.includes(:user).newest_first
  end

  # +GET /questions/:id(.json)+ — renders the question with its answers
  # (oldest first) and a blank answer form.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the question does not exist
  def show
    @answers = @question.answers.includes(:user).chronological
    @answer = Answer.new
  end

  # +GET /questions/new+ — renders the new-question form.
  #
  # @return [void]
  def new
    @question = authorize current_user.questions.build
  end

  # +POST /questions(.json)+ — creates a question owned by the current user.
  # HTML redirects to it, JSON renders +show+ with 201; invalid input
  # re-renders +new+ / returns the errors, both with 422.
  #
  # @return [void]
  def create
    @question = authorize current_user.questions.build(question_params)

    respond_to do |format|
      if @question.save
        format.html { redirect_to @question, notice: "Question was successfully created." }
        format.json { render :show, status: :created, location: @question }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @question.errors, status: :unprocessable_content }
      end
    end
  end

  # +GET /questions/:id/edit+ — renders the edit form.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the question does not exist
  # @raise [Pundit::NotAuthorizedError] unless the user is the author or an admin
  def edit
  end

  # +PATCH/PUT /questions/:id(.json)+ — updates the question. HTML redirects to
  # it, JSON renders +show+; invalid input re-renders +edit+ / returns the
  # errors, both with 422.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the question does not exist
  # @raise [Pundit::NotAuthorizedError] unless the user is the author or an admin
  def update
    respond_to do |format|
      if @question.update(question_params)
        format.html { redirect_to @question, notice: "Question was successfully updated." }
        format.json { render :show, status: :ok, location: @question }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @question.errors, status: :unprocessable_content }
      end
    end
  end

  # +DELETE /questions/:id(.json)+ — deletes the question. HTML redirects to
  # +/questions+ (303), JSON returns 204.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the question does not exist
  # @raise [Pundit::NotAuthorizedError] unless the user is the author or an admin
  def destroy
    @question.destroy!

    respond_to do |format|
      format.html { redirect_to questions_path, notice: "Question was successfully deleted.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private

  # Loads the question from +params[:id]+ and authorizes the current action.
  #
  # @return [Question]
  def set_question
    @question = Question.find(params[:id])
    authorize @question
  end

  # Strong params for a question: +title+ and +body+.
  #
  # @return [ActionController::Parameters]
  def question_params
    params.expect(question: [ :title, :body ])
  end
end
