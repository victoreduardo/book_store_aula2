class Api::Admin::UsersController < ActionController::API
  before_action :authenticate_jwt!

  def index
    users = User.all.map { |u| { id: u.id, email: u.email, role: u.role, credits: u.credits } }
    render json: users
  end

  def destroy
    user = User.find(params[:id])
    user.destroy
    render json: { message: "Usuário #{user.email} removido." }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Usuário não encontrado" }, status: :not_found
  end

  private

  def authenticate_jwt!
    header = request.headers["Authorization"]
    token  = header&.split(" ")&.last

    unless token
      return render json: { error: "Token ausente" }, status: :unauthorized
    end

    begin
      claims = JwtConfig.decode_vulnerable(token)

      unless claims["role"] == "admin"
        return render json: { error: "Acesso negado. Role admin requerida." },
                      status: :forbidden
      end

      @current_claims = claims
    rescue ArgumentError => e
      render json: { error: e.message }, status: :unauthorized
    end
  end
end
