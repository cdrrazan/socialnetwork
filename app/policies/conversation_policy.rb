# Authorization for private conversations between two users.
#
# Any signed-in user may open their inbox; only the conversation's author or
# receiver may read it. Admins get no extra access: messages are private.
class ConversationPolicy < ApplicationPolicy
  # Any signed-in user may list their conversations.
  # @return [Boolean]
  def index? = signed_in?

  # Only a signed-in participant (the author or the receiver) may view the conversation.
  # @return [Boolean]
  def show? = signed_in? && record.participates?(user)

  # Limits conversations to those the user takes part in.
  class Scope < Scope
    # Conversations where the user is the author or the receiver.
    # @return [ActiveRecord::Relation<Conversation>]
    def resolve
      scope.participating(user)
    end
  end
end
