# A member's question in the Q&A section; other members reply with {Answer}s.
class Question < ApplicationRecord
  belongs_to :user
  has_many :answers, dependent: :destroy

  validates :title, presence: true, length: { maximum: 255 }
  validates :body, presence: true, length: { maximum: 65_535 }

  scope :newest_first, -> { order(created_at: :desc) }

  # Slug used in URLs: the id followed by the parameterized title.
  # Lookups still work with +find+, which reads the leading integer.
  #
  # @return [String] e.g. "7-how-do-i-use-turbo"
  def to_param
    "#{id} #{title}".parameterize
  end

  # Attributes the ActiveAdmin filters may search on (Ransack allowlist).
  #
  # @param _auth_object [Object, nil] Ransack auth context (unused)
  # @return [Array<String>] searchable column names
  def self.ransackable_attributes(_auth_object = nil)
    %w[id title body created_at]
  end

  # Associations the ActiveAdmin filters may search through (Ransack allowlist).
  #
  # @param _auth_object [Object, nil] Ransack auth context (unused)
  # @return [Array<String>] always empty: no association is searchable
  def self.ransackable_associations(_auth_object = nil)
    []
  end
end
