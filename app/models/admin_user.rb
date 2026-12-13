# A back-office account that signs in to the ActiveAdmin panel.
# Separate from {User}: admin users authenticate with their own Devise scope.
class AdminUser < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable and :omniauthable
  devise :database_authenticatable,
         :recoverable, :rememberable, :trackable, :validatable

  # Attributes the ActiveAdmin filters may search on (Ransack allowlist).
  #
  # @param _auth_object [Object, nil] Ransack auth context (unused)
  # @return [Array<String>] searchable column names
  def self.ransackable_attributes(_auth_object = nil)
    %w[id email current_sign_in_at sign_in_count created_at]
  end

  # Associations the ActiveAdmin filters may search through (Ransack allowlist).
  #
  # @param _auth_object [Object, nil] Ransack auth context (unused)
  # @return [Array<String>] always empty: no association is searchable
  def self.ransackable_associations(_auth_object = nil)
    []
  end
end
