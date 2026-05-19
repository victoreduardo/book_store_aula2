class Api::LegacyController < ActionController::API
  before_action :authenticate_jwt_no_exp!

  def export
    data = {
      users:  User.count,
      books:  Book.count,
      orders: Order.count,
      exported_at: Time.current.iso8601,
      note: "Este endpoint aceita tokens expirados — vulnerabilidade intencional."
    }
    render json: data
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
