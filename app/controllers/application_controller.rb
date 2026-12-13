# Base controller for the app.
#
# Wires in Pundit and PublicActivity (which records +current_user+ for
# activities), restricts access to modern browsers, permits the extra Devise
# fields (+username+, +avatar+), and turns every Pundit::NotAuthorizedError into
# a redirect back (or to root) with an alert.
class ApplicationController < ActionController::Base
  include Pundit::Authorization
  include PublicActivity::StoreController

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :configure_permitted_parameters, if: :devise_controller?

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  protected

  # Lets Devise accept +username+ on sign-up and +username+/+avatar+ on account
  # update.
  #
  # @return [void]
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :username ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :username, :avatar ])
  end

  private

  # Handles Pundit denials: redirects back (falling back to root) with an alert.
  #
  # @return [void]
  def user_not_authorized
    redirect_back_or_to root_path, alert: "You are not authorized to perform this action."
  end
end
