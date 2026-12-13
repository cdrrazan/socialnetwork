# Authorization for questions.
#
# Anyone, signed in or not, may list and read questions. Signed-in users may
# ask one; only the author or an admin may edit or delete it.
class QuestionPolicy < ApplicationPolicy
  # Everyone, including signed-out visitors, may list questions.
  # @return [Boolean]
  def index? = true

  # Everyone, including signed-out visitors, may view a question.
  # @return [Boolean]
  def show? = true

  # Any signed-in user may ask a question (and see the form, via +new?+).
  # @return [Boolean]
  def create? = signed_in?

  # Only the question's author or an admin may edit it (and see the form, via +edit?+).
  # @return [Boolean]
  def update? = owner_or_admin?

  # Only the question's author or an admin may delete it.
  # @return [Boolean]
  def destroy? = owner_or_admin?
end
