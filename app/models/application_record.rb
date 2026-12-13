# Abstract base class for every model in the app; holds nothing app-specific yet.
class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true
end
