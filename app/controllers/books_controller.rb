class BooksController < ApplicationController
  def index
    @books = Book.all.order(:title)
  end

  def show
    @book    = Book.find(params[:id])
    @comments = @book.comments.includes(:user).order(created_at: :desc)
    @comment  = Comment.new
  end
end
