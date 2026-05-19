#!/bin/bash
BASE="http://localhost:3000"

echo "Obtendo tokens de Alice e Admin..."

ALICE_TOKEN=$(curl -s -X POST "$BASE/api/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"alice@user.com","password":"password123"}' \
  | ruby -e "require 'json'; puts JSON.parse(STDIN.read)['token'] rescue puts ''")

ADMIN_TOKEN=$(curl -s -X POST "$BASE/api/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@bookstore.com","password":"password123"}' \
  | ruby -e "require 'json'; puts JSON.parse(STDIN.read)['token'] rescue puts ''")

if [ -z "$ALICE_TOKEN" ] || [ -z "$ADMIN_TOKEN" ]; then
  echo "ERRO: Não foi possível obter tokens. Verifique se o servidor está rodando."
  exit 1
fi

decode_payload() {
  local token="$1"
  echo "$token" | cut -d'.' -f2 | \
    ruby -e "
      require 'base64'; require 'json'
      raw = STDIN.read.strip
      padded = raw + '=' * ((4 - raw.length % 4) % 4)
      puts JSON.pretty_generate(JSON.parse(Base64.urlsafe_decode64(padded)))
    "
}

echo ""
echo "======================================================="
echo "PAYLOAD DE ALICE (alice@user.com):"
echo "======================================================="
decode_payload "$ALICE_TOKEN"

echo ""
echo "======================================================="
echo "PAYLOAD DE ADMIN (admin@bookstore.com):"
echo "======================================================="
decode_payload "$ADMIN_TOKEN"

echo ""
echo "======================================================="
echo "DIFERENÇAS:"
diff \
  <(decode_payload "$ALICE_TOKEN") \
  <(decode_payload "$ADMIN_TOKEN") \
  || true

echo ""
echo "CLAIMS QUE DIFERENCIAM OS DOIS TOKENS:"
echo "  'role'  → controla nível de acesso (user vs admin)"
echo "  'sub'   → ID do usuário no banco"
echo "  'iat'   → issued_at (horário de emissão)"
echo "  'exp'   → expira em horário diferente"
echo "======================================================="
