# A private, two-person message thread between +author+ (who started it) and
# +receiver+. There is at most one conversation per ordered pair, and a user
# cannot start one with themselves.
class Conversation < ApplicationRecord
  belongs_to :author, class_name: "User"
  belongs_to :receiver, class_name: "User"

  has_many :personal_messages, -> { order(created_at: :asc) }, dependent: :destroy

  validates :author, uniqueness: { scope: :receiver }
  validate :participants_are_different

  scope :participating, ->(user) { where(author: user).or(where(receiver: user)) }
  # Matches the pair in either direction, whoever started the conversation.
  scope :between, lambda { |sender_id, receiver_id|
    where(author_id: sender_id, receiver_id: receiver_id)
      .or(where(author_id: receiver_id, receiver_id: sender_id))
  }

  # The other participant, from +user+'s point of view.
  # Assumes +user+ takes part; for anyone else it returns the author.
  #
  # @param user [User] one of the two participants
  # @return [User] the participant who is not +user+
  # @example
  #   conversation.with(current_user) # => the person current_user is talking to
  def with(user)
    author == user ? receiver : author
  end

  # Whether +user+ is the author or the receiver of this conversation.
  #
  # @param user [User, nil] the user to check
  # @return [Boolean]
  def participates?(user)
    author == user || receiver == user
  end

  private

  # Mirrors the conversations_distinct_participants check constraint.
  def participants_are_different
    errors.add(:receiver, "can't be yourself") if author_id.present? && author_id == receiver_id
  end
end
