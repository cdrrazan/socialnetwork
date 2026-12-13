# Authorization for posts.
#
# Signed-in users may list, read, vote on and write posts. Unpublished posts
# are visible only to their author and admins. Only the author or an admin
# may edit or delete a post. Signed-out visitors may do nothing.
class PostPolicy < ApplicationPolicy
  # Any signed-in user may list posts.
  # @return [Boolean]
  def index? = signed_in?

  # Any signed-in user may view a post, unless it is unpublished; then only
  # its author or an admin may.
  # @return [Boolean]
  def show? = signed_in? && (record.state != "unpublished" || owner_or_admin?)

  # Any signed-in user may write a post (and see the form, via +new?+).
  # @return [Boolean]
  def create? = signed_in?

  # Only the post's author or an admin may edit it (and see the form, via +edit?+).
  # @return [Boolean]
  def update? = owner_or_admin?

  # Only the post's author or an admin may delete it.
  # @return [Boolean]
  def destroy? = owner_or_admin?

  # Anyone who may view the post may vote on it; same rule as {#show?}.
  # @return [Boolean]
  def vote? = show?

  # Limits listed posts to published ones.
  class Scope < Scope
    # Published posts only (state nil or "published"), for every user.
    # @return [ActiveRecord::Relation<Post>]
    def resolve
      scope.published
    end
  end
end
