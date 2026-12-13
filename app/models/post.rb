# A member's blog-style post: votable, taggable and commentable.
# Members' posts have no state (treated as published); posts drafted from the
# admin panel stay "unpublished" until an admin publishes them.
class Post < ApplicationRecord
  include PublicActivity::Common

  belongs_to :user
  has_many :comments, dependent: :destroy

  acts_as_votable
  acts_as_taggable_on :tags

  # Posts created by members have no state; posts created from the admin panel
  # are drafted as "unpublished" until an admin publishes them. The database
  # enforces the same values with the posts_valid_state check constraint.
  STATES = %w[published unpublished].freeze

  validates :title, presence: true, length: { maximum: 255 }
  validates :body, presence: true, length: { maximum: 65_535 }
  validates :state, inclusion: { in: STATES }, allow_nil: true

  # A nil state counts as published (see STATES).
  scope :published, -> { where(state: [ nil, "published" ]) }
  scope :unpublished, -> { where(state: "unpublished") }
  scope :newest_first, -> { order(created_at: :desc) }
  # Ranked by net votes (cached_votes_score), then by recency.
  scope :top_rated, -> { order(cached_votes_score: :desc, created_at: :desc) }

  # Marks the post as published and saves it.
  #
  # @return [true]
  # @raise [ActiveRecord::RecordInvalid] if the post fails validation
  def publish!
    update!(state: "published")
  end

  # Whether the post is publicly visible; a nil state counts as published.
  #
  # @return [Boolean]
  def published?
    state.nil? || state == "published"
  end

  # Slug used in URLs: the id followed by the parameterized title.
  # Lookups still work with +find+, which reads the leading integer.
  #
  # @return [String] e.g. "42-my-first-post"
  def to_param
    "#{id} #{title}".parameterize
  end

  # Posts most similar to this one, by TF-IDF cosine similarity of their bodies.
  # Only published posts are candidates and posts with no shared terms are left out.
  #
  # @param limit [Integer] maximum number of posts to return
  # @return [ActiveRecord::Relation<Post>] most similar first; empty if nothing matches
  # @example
  #   post.similar_posts(limit: 3)
  def similar_posts(limit: 5)
    PostRecommender.new(self).similar(limit: limit)
  end

  # Attributes the ActiveAdmin filters may search on (Ransack allowlist).
  #
  # @param _auth_object [Object, nil] Ransack auth context (unused)
  # @return [Array<String>] searchable column names
  def self.ransackable_attributes(_auth_object = nil)
    %w[id title body state created_at updated_at]
  end

  # Associations the ActiveAdmin filters may search through (Ransack allowlist).
  #
  # @param _auth_object [Object, nil] Ransack auth context (unused)
  # @return [Array<String>] always empty: no association is searchable
  def self.ransackable_associations(_auth_object = nil)
    []
  end
end
