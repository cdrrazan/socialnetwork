# Base Pundit policy. Everything is denied unless a subclass allows it.
#
# Every predicate returns false here, so no one (not even the record's owner
# or an admin) may do anything until a subclass opts in. +new?+ and +edit?+
# follow +create?+ and +update?+, including when a subclass overrides those.
# The private helpers give subclasses a shared vocabulary for who is signed
# in, who owns the record and who is an admin.
class ApplicationPolicy
  attr_reader :user, :record

  # @param user [User, nil] the current user; nil when signed out
  # @param record [Object] the record, or the model class, being authorized
  def initialize(user, record)
    @user = user
    @record = record
  end

  # Whether the user may list records. Denied to everyone by default.
  # @return [Boolean]
  def index? = false

  # Whether the user may view the record. Denied to everyone by default.
  # @return [Boolean]
  def show? = false

  # Whether the user may create a record. Denied to everyone by default.
  # @return [Boolean]
  def create? = false

  # Whether the user may see the new-record form. Allowed exactly when {#create?} is.
  # @return [Boolean]
  def new? = create?

  # Whether the user may update the record. Denied to everyone by default.
  # @return [Boolean]
  def update? = false

  # Whether the user may see the edit form. Allowed exactly when {#update?} is.
  # @return [Boolean]
  def edit? = update?

  # Whether the user may delete the record. Denied to everyone by default.
  # @return [Boolean]
  def destroy? = false

  private

  # True when there is a current user.
  # @return [Boolean]
  def signed_in?
    user.present?
  end

  # True when the current user is an admin; false when signed out.
  # @return [Boolean]
  def admin?
    user&.admin? || false
  end

  # True when a signed-in user owns the record (its +user_id+ is theirs).
  # Records without a +user_id+ are never owned.
  # @return [Boolean]
  def owner?
    signed_in? && record.respond_to?(:user_id) && record.user_id == user.id
  end

  # True when the current user owns the record or is an admin.
  # @return [Boolean]
  def owner_or_admin?
    owner? || admin?
  end

  # Base scope: returns every record. Subclasses narrow it in their own Scope.
  class Scope
    # @param user [User, nil] the current user; nil when signed out
    # @param scope [Class<ActiveRecord::Base>, ActiveRecord::Relation] the relation to narrow
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    # Every record in the scope, unfiltered.
    # @return [ActiveRecord::Relation]
    def resolve
      scope.all
    end

    private

    attr_reader :user, :scope
  end
end
