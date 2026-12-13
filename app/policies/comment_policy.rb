# Authorization for comments.
#
# Any signed-in user may comment. Only the author may edit a comment, so
# admins can't change what someone said; the author or an admin may delete it.
class CommentPolicy < ApplicationPolicy
  # Any signed-in user may post a comment (and see the form, via +new?+).
  # @return [Boolean]
  def create? = signed_in?

  # Only the comment's author may edit it (and see the form, via +edit?+); admins may not.
  # @return [Boolean]
  def update? = owner?

  # Only the comment's author or an admin may delete it.
  # @return [Boolean]
  def destroy? = owner_or_admin?
end
