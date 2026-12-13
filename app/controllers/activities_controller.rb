# Timeline of what the people you follow have been doing.
#
# Routes: +GET /activities+ (+resources :activities, only: :index+).
# Auth: sign-in required (+authenticate_user!+); no Pundit checks.
class ActivitiesController < ApplicationController
  before_action :authenticate_user!

  # +GET /activities+ — renders the 100 newest PublicActivity entries owned by
  # users the current user follows.
  #
  # @return [void]
  def index
    @activities = PublicActivity::Activity
                    .where(owner_type: "User", owner_id: current_user.friends.select(:id))
                    .includes(:owner, :trackable)
                    .order(created_at: :desc)
                    .limit(100)
  end
end
