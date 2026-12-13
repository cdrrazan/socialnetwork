# A member's answer to a {Question}.
# Keeps +questions.answers_count+ up to date through the counter cache.
class Answer < ApplicationRecord
  belongs_to :question, counter_cache: true
  belongs_to :user

  validates :body, presence: true, length: { maximum: 20_000 }

  scope :chronological, -> { order(created_at: :asc) }

  # Attributes the ActiveAdmin filters may search on (Ransack allowlist).
  #
  # @param _auth_object [Object, nil] Ransack auth context (unused)
  # @return [Array<String>] searchable column names
  def self.ransackable_attributes(_auth_object = nil)
    %w[id body created_at]
  end

  # Associations the ActiveAdmin filters may search through (Ransack allowlist).
  #
  # @param _auth_object [Object, nil] Ransack auth context (unused)
  # @return [Array<String>] always empty: no association is searchable
  def self.ransackable_associations(_auth_object = nil)
    []
  end
end
