# Answers to questions, listed under the "Questions" menu.
#
# Index: linked question, author, body (truncated to 80 chars), created at.
# Filters: body, created at.
# Actions: index, show and delete only (no new or edit).
ActiveAdmin.register Answer do
  menu parent: "Questions"
  actions :all, except: %i[new edit]

  filter :body
  filter :created_at

  index do
    selectable_column
    id_column
    column(:question) { |answer| link_to answer.question.title, admin_question_path(answer.question) }
    column(:author) { |answer| answer.user.display_name }
    column(:body) { |answer| truncate(answer.body, length: 80) }
    column :created_at
    actions
  end
end
