module ApplicationCable
  # Authenticates Action Cable WebSocket connections (mounted at +/cable+) with
  # the same Devise/Warden session as normal requests. Anonymous visitors are
  # rejected.
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    # Identifies the connection by the signed-in user.
    #
    # @return [void]
    # @raise [ActionCable::Connection::Authorization::UnauthorizedError] if no
    #   user is signed in (the connection is rejected)
    def connect
      self.current_user = find_verified_user
    end

    private

    # Signed-in user from the Warden session, or rejects the connection.
    #
    # @return [User]
    def find_verified_user
      env["warden"]&.user(:user) || reject_unauthorized_connection
    end
  end
end
