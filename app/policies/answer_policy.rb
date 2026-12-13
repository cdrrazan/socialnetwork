# Authorization for answers to questions.
#
# Any signed-in user may answer; the author or an admin may delete an answer.
# Answers can't be edited by anyone, including their author.
class AnswerPolicy < ApplicationPolicy
  # Any signed-in user may post an answer (and see the form, via +new?+).
  # @return [Boolean]
  def create? = signed_in?

  # Only the answer's author or an admin may delete it.
  # @return [Boolean]
  def destroy? = owner_or_admin?
end
