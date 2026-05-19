class Api::BooksController < ActionController::API
  before_action :authenticate_jwt_no_exp!

  def index
    books = Book.all.select(:id, :title, :author, :price)
    render json: books
  end

  private

  def authenticate_jwt_no_exp!
    header = request.headers["Authorization"]
    token  = header&.split(" ")&.last

    unless token
      return render json: { error: "Token ausente" }, status: :unauthorized
    end

    begin
      @current_claims = JwtConfig.decode_no_exp(token)
    rescue ArgumentError => e
      render json: { error: e.message }, status: :unauthorized
    end
  end
end
