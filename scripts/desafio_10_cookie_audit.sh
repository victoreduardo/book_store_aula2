#!/bin/bash
BASE="http://localhost:3000"

echo "======================================================="
echo "DESAFIO 10 — Auditoria de Cookie Flags"
echo "======================================================="
echo ""

echo "Fazendo login e capturando headers Set-Cookie..."
echo ""

RAW_HEADERS=$(curl -s -v -X POST "$BASE/login" \
  -d "email=alice%40user.com&password=password123" \
  2>&1)

SET_COOKIE=$(echo "$RAW_HEADERS" | grep -i "set-cookie" | head -1)

if [ -z "$SET_COOKIE" ]; then
  SET_COOKIE=$(curl -s -I -X POST "$BASE/login" \
    -d "email=alice%40user.com&password=password123" \
    | grep -i "set-cookie")
fi

echo "Header Set-Cookie retornado:"
echo "  $SET_COOKIE"
echo ""

echo "-------------------------------------------------------"
echo "ANÁLISE DE FLAGS:"
echo "-------------------------------------------------------"

if echo "$SET_COOKIE" | grep -qi "httponly"; then
  echo "  HttpOnly  : ✓ PRESENTE  — JavaScript não pode ler o cookie"
else
  echo "  HttpOnly  : ✗ AUSENTE   — JavaScript PODE ler via document.cookie"
fi

if echo "$SET_COOKIE" | grep -qi "secure"; then
  echo "  Secure    : ✓ PRESENTE  — Cookie vai apenas por HTTPS"
else
  echo "  Secure    : ✗ AUSENTE   — Cookie vai em HTTP (plain text)"
fi

if echo "$SET_COOKIE" | grep -qi "samesite=strict"; then
  echo "  SameSite  : ✓ Strict    — Cookie bloqueado em requests cross-site"
elif echo "$SET_COOKIE" | grep -qi "samesite=lax"; then
  echo "  SameSite  : ~ Lax       — Proteção parcial"
elif echo "$SET_COOKIE" | grep -qi "samesite=none"; then
  echo "  SameSite  : ✗ None      — Cookie enviado em todos os requests"
else
  echo "  SameSite  : ✗ AUSENTE   — Sem proteção SameSite (CSRF mais fácil)"
fi

echo ""
echo "-------------------------------------------------------"
echo "IMPACTOS:"
echo "-------------------------------------------------------"
echo "  Ausência HttpOnly  → XSS do E01 consegue roubar a sessão:"
echo "    document.cookie  → retorna _bookstore_session=..."
echo ""
echo "  Ausência SameSite  → CSRF dos Desafios 07 e 08 funcionam"
echo "    sem nenhuma restrição adicional do browser"
echo ""
echo "  Ausência Secure    → Em redes sem HTTPS (ex: Wi-Fi público)"
echo "    o cookie trafega em plain text e pode ser interceptado"
echo ""
echo "-------------------------------------------------------"
echo "PROVA: leia o cookie via JavaScript (DevTools Console):"
echo "-------------------------------------------------------"
echo ""
echo "  Abra http://localhost:3000 logado como Alice"
echo "  Pressione F12 → aba Console"
echo "  Execute: console.log(document.cookie)"
echo ""
echo "  Se HttpOnly AUSENTE → você verá o session token"
echo "  Se HttpOnly PRESENTE → retorna string vazia ''"
echo ""
echo "-------------------------------------------------------"
echo "CORREÇÃO (config/initializers/session_store.rb):"
echo "-------------------------------------------------------"
cat << 'RUBY'
Rails.application.config.session_store :cookie_store,
  key:       "_bookstore_session",
  httponly:  true,
  secure:    Rails.env.production?,
  same_site: :strict
RUBY
echo "======================================================="
