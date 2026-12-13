# Private conversations between two users.
#
# Routes: +resources :conversations, only: %i[index show]+.
# Auth: sign-in required (+authenticate_user!+); Pundit ConversationPolicy —
# the index is scoped to conversations the user takes part in, and only a
# participant may view one.
class ConversationsController < ApplicationController
  before_action :authenticate_user!

  # +GET /conversations+ — renders the user's conversations, most recently
  # updated first.
  #
  # @return [void]
  def index
    @conversations = policy_scope(Conversation)
                       .includes(:author, :receiver, :personal_messages)
                       .order(updated_at: :desc)
  end

  # +GET /conversations/:id+ — renders the conversation with a blank reply form.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the conversation does not exist
  # @raise [Pundit::NotAuthorizedError] unless the user is a participant
  def show
    @conversation = Conversation.find(params[:id])
    authorize @conversation
    @personal_message = PersonalMessage.new
  end
end
