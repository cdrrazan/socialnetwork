# Following and unfollowing other users.
#
# Routes: +resources :friendships, only: %i[create destroy]+.
# Auth: sign-in required (+authenticate_user!+); no Pundit checks — both actions
# only ever touch the current user's own friendships.
class FriendshipsController < ApplicationController
  before_action :authenticate_user!

  # +POST /friendships+ — follows the user given by +params[:friend_id]+ and
  # redirects back (falling back to +/my_friends+); on failure (already
  # following, or following yourself) redirects back with the errors as an alert.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the user does not exist
  def create
    friend = User.find(params[:friend_id])
    friendship = current_user.friendships.build(friend: friend)

    if friendship.save
      redirect_back_or_to my_friends_path, notice: "You are now following #{friend.display_name}."
    else
      redirect_back_or_to my_friends_path, alert: friendship.errors.full_messages.to_sentence
    end
  end

  # +DELETE /friendships/:id+ — unfollows a user and redirects back (falling
  # back to +/my_friends+, 303). +params[:id]+ is the id of the followed user.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the current user does not follow
  #   that user
  def destroy
    friendship = current_user.friendships.find_by!(friend_id: params[:id])
    friendship.destroy!
    redirect_back_or_to my_friends_path, notice: "You unfollowed #{friendship.friend.display_name}.", status: :see_other
  end
end
