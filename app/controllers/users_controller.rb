# Member directory, public profiles and the current user's follow lists.
#
# Routes: +resources :users, only: %i[index show]+ and +GET /my_friends+.
# Auth: sign-in required (+authenticate_user!+); no Pundit checks.
class UsersController < ApplicationController
  before_action :authenticate_user!

  # +GET /users+ — renders every other user, alphabetically, optionally
  # filtered by +search+ (matches email or username).
  #
  # @return [void]
  def index
    @users = User.where.not(id: current_user.id).search(params[:search]).alphabetical
    @following_ids = current_user.friendships.pluck(:friend_id).to_set
  end

  # +GET /users/:id+ — renders the user's profile with their published posts
  # (newest first), followers and followed users.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the user does not exist
  def show
    @user = User.find(params[:id])
    @posts = @user.posts.published.newest_first
    @followers = @user.inverse_friends
    @following = @user.friends
  end

  # +GET /my_friends+ — renders who the current user follows and who follows
  # them.
  #
  # @return [void]
  def my_friends
    @following = current_user.friends.with_attached_avatar
    @followers = current_user.inverse_friends.with_attached_avatar
  end
end
