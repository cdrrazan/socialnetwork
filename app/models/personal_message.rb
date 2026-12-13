# A single message inside a {Conversation}, written by +user+.
# Saving a message touches its conversation, so +conversations.updated_at+
# reflects the latest activity.
class PersonalMessage < ApplicationRecord
  belongs_to :conversation, touch: true
  belongs_to :user

  validates :body, presence: true, length: { maximum: 5_000 }
end
