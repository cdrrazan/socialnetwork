# Comments on a post.
#
# Routes: nested +resources :comments, only: %i[create edit update destroy]+
# under +/posts/:post_id+.
# Auth: sign-in required (+authenticate_user!+); Pundit CommentPolicy — any
# signed-in user may comment, only the author may edit/update, the author or an
# admin may delete.
class CommentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_post
  before_action :set_comment, only: %i[edit update destroy]

  # +POST /posts/:post_id/comments+ — adds a comment by the current user,
  # records a +comment.create+ activity and redirects to the post; on invalid
  # input redirects to the post with an alert listing the errors.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the post does not exist
  # @raise [Pundit::NotAuthorizedError] if CommentPolicy#create? denies it
  def create
    @comment = @post.comments.build(comment_params.merge(user: current_user))
    authorize @comment

    if @comment.save
      @comment.create_activity :create, owner: current_user
      redirect_to @post, notice: "Comment added."
    else
      redirect_to @post, alert: "Your comment could not be saved: #{@comment.errors.full_messages.to_sentence}."
    end
  end

  # +GET /posts/:post_id/comments/:id/edit+ — renders the edit form.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the post is missing or the comment
  #   does not belong to it
  # @raise [Pundit::NotAuthorizedError] unless the user wrote the comment
  def edit
  end

  # +PATCH/PUT /posts/:post_id/comments/:id+ — updates the comment and
  # redirects to the post, or re-renders +edit+ with 422 when invalid.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the post is missing or the comment
  #   does not belong to it
  # @raise [Pundit::NotAuthorizedError] unless the user wrote the comment
  def update
    if @comment.update(comment_params)
      redirect_to @post, notice: "Comment updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  # +DELETE /posts/:post_id/comments/:id+ — deletes the comment and redirects
  # to the post (303).
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the post is missing or the comment
  #   does not belong to it
  # @raise [Pundit::NotAuthorizedError] unless the user wrote the comment or is
  #   an admin
  def destroy
    @comment.destroy!
    redirect_to @post, notice: "Comment deleted.", status: :see_other
  end

  private

  # Loads the parent post from +params[:post_id]+.
  #
  # @return [Post]
  def set_post
    @post = Post.find(params[:post_id])
  end

  # Loads the comment, scoped to the post, and authorizes the current action.
  #
  # @return [Comment]
  def set_comment
    @comment = @post.comments.find(params[:id])
    authorize @comment
  end

  # Strong params for a comment: +body+ only.
  #
  # @return [ActionController::Parameters]
  def comment_params
    params.expect(comment: [ :body ])
  end
end
