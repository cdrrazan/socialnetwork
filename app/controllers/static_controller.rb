# Static pages and the signed-in user's own profile and settings pages.
#
# Routes: +GET /+ (root for visitors; signed-in users get +posts#index+),
# +GET /about+, +GET /contact+, +GET /profile+, +GET /settings+.
# Auth: +profile+ and +settings+ require sign-in (+authenticate_user!+); the
# rest are public. No Pundit checks.
class StaticController < ApplicationController
  before_action :authenticate_user!, only: %i[profile settings]

  # +GET /+ — renders the landing page for visitors.
  #
  # @return [void]
  def index
  end

  # +GET /about+ — renders the about page.
  #
  # @return [void]
  def about
  end

  # +GET /contact+ — renders the contact page.
  #
  # @return [void]
  def contact
  end

  # +GET /profile+ — renders the current user's posts and questions (newest
  # first), plus who they follow and who follows them.
  #
  # @return [void]
  def profile
    @posts = current_user.posts.newest_first
    @questions = current_user.questions.newest_first
    @following = current_user.friends
    @followers = current_user.inverse_friends
  end

  # +GET /settings+ — renders the settings page.
  #
  # @return [void]
  def settings
  end
end
