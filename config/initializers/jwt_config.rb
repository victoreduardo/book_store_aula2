module JwtConfig
  SECRET = ENV.fetch("JWT_SECRET", "secret")

  ALGORITHM = "HS256"

  def self.encode(payload)
    payload = payload.merge(
      iat: Time.current.to_i,
      exp: (Time.current + 1.hour).to_i
    )
    JWT.encode(payload, SECRET, ALGORITHM)
  end

  def self.decode_vulnerable(token)
    decoded = JWT.decode(token, SECRET, false)
    decoded[0].with_indifferent_access
  rescue JWT::DecodeError => e
    raise ArgumentError, "Token inválido: #{e.message}"
  end

  def self.decode_no_exp(token)
    decoded = JWT.decode(
      token, SECRET, true,
      {
        algorithms:        [ALGORITHM],
        verify_expiration: false
      }
    )
    decoded[0].with_indifferent_access
  rescue JWT::DecodeError => e
    raise ArgumentError, "Token inválido: #{e.message}"
  end

  def self.decode_secure(token)
    decoded = JWT.decode(
      token, SECRET, true,
      {
        algorithms:        [ALGORITHM],
        verify_expiration: true,
        verify_iat:        true
      }
    )
    decoded[0].with_indifferent_access
  rescue JWT::ExpiredSignature
    raise ArgumentError, "Token expirado"
  rescue JWT::DecodeError => e
    raise ArgumentError, "Token inválido: #{e.message}"
  end
end
