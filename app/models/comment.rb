# A member's comment on a {Post}.
# Keeps +posts.comments_count+ up to date through the counter cache; activity
# entries are recorded manually via PublicActivity::Common.
class Comment < ApplicationRecord
  include PublicActivity::Common

  belongs_to :post, counter_cache: true
  belongs_to :user

  validates :body, presence: true, length: { maximum: 10_000 }

  scope :chronological, -> { order(created_at: :asc) }
end
