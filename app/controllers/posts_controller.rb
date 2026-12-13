# Blog posts, including voting.
#
# Routes: +resources :posts+ plus member routes +PUT /posts/:id/like+ (upvote)
# and +PUT /posts/:id/dislike+ (downvote). Signed-in users also land on
# +posts#index+ at +/+ (+authenticated_root+). +:id+ is the post's
# +to_param+ slug ("<id>-<title>").
# Auth: sign-in required (+authenticate_user!+); Pundit PostPolicy — any
# signed-in user may list, read published posts, vote and create; drafts
# (+state == "unpublished"+) are visible only to their author or an admin;
# only the author or an admin may edit, update or delete.
class PostsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_post, only: %i[show edit update destroy upvote downvote]

  # +GET /posts+ — renders published posts, newest first or by net votes with
  # +sort=top+, optionally filtered by +tag+.
  #
  # @return [void]
  def index
    authorize Post
    # Tag names come from posts.cached_tag_list, but acts-as-taggable-on still
    # reads each post's taggings once to check its tag contexts; preloading
    # them keeps that to a single query for the whole page.
    @posts = policy_scope(Post).includes(:user, :taggings)
    @posts = params[:sort] == "top" ? @posts.top_rated : @posts.newest_first
    @posts = @posts.tagged_with(params[:tag]) if params[:tag].present?
  end

  # +GET /posts/:id+ — renders the post with its comments (oldest first), a
  # blank comment form and similar posts.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the post does not exist
  # @raise [Pundit::NotAuthorizedError] for another user's draft
  def show
    @comments = @post.comments.includes(:user).chronological
    @comment = Comment.new
    @similar_posts = @post.similar_posts
  end

  # +GET /posts/new+ — renders the new-post form.
  #
  # @return [void]
  def new
    @post = authorize Post.new
  end

  # +POST /posts+ — creates a post owned by the current user (after the
  # reCAPTCHA check, when configured), records a +post.create+ activity and
  # redirects to it; re-renders +new+ with 422 on failure.
  #
  # @return [void]
  def create
    @post = authorize current_user.posts.build(post_params)

    if verify_captcha(@post) && @post.save
      @post.create_activity :create, owner: current_user
      redirect_to @post, notice: "Your post was published."
    else
      render :new, status: :unprocessable_content
    end
  end

  # +GET /posts/:id/edit+ — renders the edit form.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the post does not exist
  # @raise [Pundit::NotAuthorizedError] unless the user is the author or an admin
  def edit
  end

  # +PATCH/PUT /posts/:id+ — updates the post and redirects to it, or
  # re-renders +edit+ with 422 when invalid.
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the post does not exist
  # @raise [Pundit::NotAuthorizedError] unless the user is the author or an admin
  def update
    if @post.update(post_params)
      redirect_to @post, notice: "Post updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  # +DELETE /posts/:id+ — deletes the post and redirects to +/posts+ (303).
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the post does not exist
  # @raise [Pundit::NotAuthorizedError] unless the user is the author or an admin
  def destroy
    @post.destroy!
    redirect_to posts_path, notice: "Post deleted.", status: :see_other
  end

  # +PUT /posts/:id/like+ — upvotes the post as the current user and redirects
  # back (falling back to the post).
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the post does not exist
  # @raise [Pundit::NotAuthorizedError] if the user may not see the post
  def upvote
    @post.upvote_from current_user
    redirect_back_or_to @post
  end

  # +PUT /posts/:id/dislike+ — downvotes the post as the current user and
  # redirects back (falling back to the post).
  #
  # @return [void]
  # @raise [ActiveRecord::RecordNotFound] if the post does not exist
  # @raise [Pundit::NotAuthorizedError] if the user may not see the post
  def downvote
    @post.downvote_from current_user
    redirect_back_or_to @post
  end

  private

  # Loads the post from +params[:id]+ and authorizes it for the current action.
  #
  # @return [Post]
  def set_post
    @post = Post.find(params[:id])
    authorize @post, action_policy
  end

  # Policy query for the current action: +:vote?+ for upvote/downvote,
  # otherwise +:<action>?+.
  #
  # @return [Symbol]
  def action_policy
    %w[upvote downvote].include?(action_name) ? :vote? : :"#{action_name}?"
  end

  # Strong params for a post: +title+, +body+ and +tag_list+.
  #
  # @return [ActionController::Parameters]
  def post_params
    params.expect(post: [ :title, :body, :tag_list ])
  end

  # Runs reCAPTCHA verification against +post+; only enforced when keys are
  # configured (see .env.example).
  #
  # @param post [Post] record that receives the captcha error
  # @return [Boolean] true when verification passes or is not configured
  def verify_captcha(post)
    return true if Recaptcha.configuration.site_key.blank?

    verify_recaptcha(model: post)
  end
end
