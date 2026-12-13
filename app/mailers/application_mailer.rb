# Base class for the app's mailers: sets the sender address and the shared
# "mailer" layout. Devise sends from the same address.
class ApplicationMailer < ActionMailer::Base
  # The From address for outgoing mail. Override with MAILER_FROM, e.g.
  # "DevStory <hello@devstory.example>"; otherwise no-reply at APP_HOST
  # (or localhost).
  #
  # @return [String] e.g. "DevStory <no-reply@devstory.example>"
  def self.default_sender
    ENV.fetch("MAILER_FROM") { "DevStory <no-reply@#{ENV.fetch("APP_HOST", "localhost")}>" }
  end

  default from: -> { ApplicationMailer.default_sender }
  layout "mailer"
end
