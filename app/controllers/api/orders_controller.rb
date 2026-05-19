class Api::OrdersController < ActionController::API
  before_action :authenticate_jwt!

  def index
    orders = Order.where(user_id: @current_claims["sub"])
                  .includes(:book)
                  .map { |o| { id: o.id, book: o.book.title, total: o.total, status: o.status } }
    render json: orders
  end

  private

  def authenticate_jwt!
    header = request.headers["Authorization"]
    token  = header&.split(" ")&.last

    unless token
      return render json: { error: "Token ausente" }, status: :unauthorized
    end

    begin
      @current_claims = JwtConfig.decode_secure(token)
    rescue ArgumentError => e
      render json: { error: e.message }, status: :unauthorized
    end
  end
end
