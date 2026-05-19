class Api::AuthController < ActionController::API
  before_action :authenticate_jwt!, only: [:profile]

  def login
    user = User.find_by(email: params[:email])

    unless user&.authenticate(params[:password])
      return render json: { error: "Credenciais inválidas" }, status: :unauthorized
    end

    token = JwtConfig.encode({ sub: user.id.to_s, role: user.role })

    render json: {
      token: token,
      user:  { id: user.id, email: user.email, role: user.role }
    }
  end

  def profile
    render json: {
      id:      @current_claims["sub"],
      role:    @current_claims["role"],
      exp:     @current_claims["exp"],
      iat:     @current_claims["iat"]
    }
  end

  private

  def authenticate_jwt!
    header = request.headers["Authorization"]
    token  = header&.split(" ")&.last

    unless token
      return render json: { error: "Token ausente" }, status: :unauthorized
    end

    begin
      @current_claims = JwtConfig.decode_vulnerable(token)
    rescue ArgumentError => e
      render json: { error: e.message }, status: :unauthorized
    end
  end
end
