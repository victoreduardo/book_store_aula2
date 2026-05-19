class CommentsController < ApplicationController
  before_action :require_login

  def create
    @book    = Book.find(params[:book_id])
    @comment = @book.comments.build(
      body: params.dig(:comment, :body),
      user: current_user
    )

    if @comment.save
      redirect_to book_path(@book), notice: "Comentário adicionado."
    else
      redirect_to book_path(@book), alert: "Não foi possível adicionar o comentário."
    end
  end
end
