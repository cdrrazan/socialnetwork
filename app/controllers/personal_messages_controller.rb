# Sending private messages: starting a conversation with a user or replying in
# an existing one.
#
# Routes: +resources :personal_messages, only: %i[new create]+. Both actions
# take either +receiver_id+ (start or reuse a conversation with that user) or
# +conversation_id+ (reply in that conversation).
# Auth: sign-in required (+authenticate_user!+); with +conversation_id+, Pundit
# ConversationPolicy#show? requires the user to be a participant. Messaging
# yourself redirects to +/users+ with an alert.
class PersonalMessagesController < ApplicationController
  before_action :authenticate_user!
  before_action :find_conversation!

  # +GET /personal_messages/new+ — redirects to the existing conversation if
  # there is one, otherwise renders the new-message form.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the receiver or conversation does
  #   not exist
  # @raise [Pundit::NotAuthorizedError] if the user is not a participant in the
  #   given conversation
  def new
    return redirect_to(@conversation) if @conversation

    @personal_message = current_user.personal_messages.build
  end

  # +POST /personal_messages+ — sends a message and redirects to its
  # conversation. A blank reply redirects to the conversation with an alert; a
  # blank first message re-renders +new+ with 422.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the receiver or conversation does
  #   not exist
  # @raise [Pundit::NotAuthorizedError] if the user is not a participant in the
  #   given conversation
  def create
    @personal_message = current_user.personal_messages.build(personal_message_params)
    # A brand-new conversation is saved together with its first message, so a
    # blank first message doesn't leave an empty conversation behind.
    @personal_message.conversation = @conversation || Conversation.new(author: current_user, receiver: @receiver)

    if @personal_message.save
      redirect_to @personal_message.conversation, notice: "Your message was sent."
    elsif @conversation
      redirect_to @conversation, alert: "Message can't be blank."
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  # Strong params for a message: +body+ only.
  #
  # @return [ActionController::Parameters]
  def personal_message_params
    params.expect(personal_message: [ :body ])
  end

  # Sets +@receiver+ and any existing +@conversation+ with them from
  # +params[:receiver_id]+ (redirecting to +/users+ if that is the current
  # user), or loads and authorizes +@conversation+ from +params[:conversation_id]+.
  #
  # @return [void]
  def find_conversation!
    if params[:receiver_id]
      @receiver = User.find(params[:receiver_id])
      return redirect_to(users_path, alert: "You can't message yourself.") if @receiver == current_user

      @conversation = Conversation.between(current_user.id, @receiver.id).first
    else
      @conversation = Conversation.find(params[:conversation_id])
      authorize @conversation, :show?
    end
  end
end
