# Token Forgery Lab — BookStore Vulnerável

App Rails propositalmente vulnerável para o **Encontro 02** do curso
**Segurança e Automação para Rails**.

---

## Requisitos

| Ferramenta | Versão mínima |
|------------|--------------|
| Ruby       | 3.1+         |
| Bundler    | 2.x          |
| SQLite3    | 3.x          |
| curl       | qualquer     |
| bash       | qualquer     |

---

## Setup (3 comandos)

```bash
bundle install
rails db:create db:migrate db:seed
rails server
```

Acesse: **http://localhost:3000**

---

## Usuários criados pelo seed

| Email                   | Senha       | Role  | Créditos |
|-------------------------|-------------|-------|----------|
| admin@bookstore.com     | password123 | admin | 9999     |
| alice@user.com          | password123 | user  | 500      |
| bob@user.com            | password123 | user  | 300      |

---

## Rotas principais

### Web (sessão / cookies)
| Rota                   | Vulnerabilidade                        |
|------------------------|----------------------------------------|
| POST /login            | Session fixation (sem reset_session)   |
| POST /users            | Mass assignment (sem strong params)    |
| PATCH /users/profile   | CSRF (CSRF token desabilitado)         |
| GET  /orders/:id       | IDOR (sem ownership check)             |
| GET  /books/:id        | XSS stored (raw() nos comentários)     |
| POST /transfers        | CSRF financeiro (sem CSRF token)       |

### API JWT (Bearer token)
| Rota                   | Vulnerabilidade                        |
|------------------------|----------------------------------------|
| POST /api/login        | Emite token (normal)                   |
| GET  /api/profile      | Aceita alg:none (verify: false)        |
| GET  /api/admin/users  | Aceita alg:none + checa role no payload|
| DELETE /api/admin/users/:id | Aceita alg:none               |
| GET  /api/books        | Aceita token EXPIRADO                  |
| GET  /api/legacy/export| Aceita token EXPIRADO                  |
| GET  /api/orders       | **SEGURO** (decode_secure)             |

---

## Scripts dos desafios

Execute a partir da raiz do projeto com `bundle exec ruby scripts/...`

```bash
# Desafio 01 — Decodificar JWT
bundle exec ruby scripts/desafio_01_decode_jwt.rb TOKEN

# Desafio 02 — Comparar claims de dois usuários
bash scripts/desafio_02_inspect_claims.sh

# Desafio 03 — alg:none (admin sem secret)
bundle exec ruby scripts/desafio_03_alg_none.rb

# Desafio 04 — Token expirado em endpoints diferentes
bundle exec ruby scripts/desafio_04_expired_token.rb

# Desafio 05 — Bruteforce do secret
bundle exec ruby scripts/desafio_05_brute_jwt.rb TOKEN

# Desafio 06 — Forjar HS256 com secret descoberto
SECRET=secret bundle exec ruby scripts/desafio_06_forge_hs256.rb

# Desafio 07 — CSRF no perfil
# Abra o arquivo no browser com Alice logada:
open scripts/csrf_desafio_07_perfil.html   # macOS
xdg-open scripts/csrf_desafio_07_perfil.html  # Linux

# Desafio 08 — CSRF financeiro
open scripts/csrf_desafio_08_transferencia.html

# Desafio 09 — Session fixation
bash scripts/desafio_09_session_fixation.sh

# Desafio 10 — Auditoria de cookie flags
bash scripts/desafio_10_cookie_audit.sh
```

---

## Fluxo recomendado para o lab

1. Suba o servidor: `rails server`
2. Abra http://localhost:3000 no browser
3. Obtenha um token de Alice para os Desafios 01–06:

```bash
curl -s -X POST http://localhost:3000/api/login \
  -H "Content-Type: application/json" \
  -d '{"email":"alice@user.com","password":"password123"}' \
  | ruby -e "require 'json'; puts JSON.parse(STDIN.read)['token']"
```

4. Salve em variável: `export TOKEN="cole_aqui"`
5. Execute os scripts na ordem dos desafios

---

## Mapeamento de vulnerabilidades → OWASP Top 10 2021

| Vulnerabilidade   | OWASP            | Desafio(s) |
|-------------------|------------------|------------|
| JWT alg:none      | A02 Crypto Fail  | 03, 06     |
| Secret fraco      | A02 Crypto Fail  | 05         |
| Token expirado    | A07 Auth Fail    | 04         |
| CSRF              | A01 Access Ctrl  | 07, 08     |
| Session fixation  | A07 Auth Fail    | 09         |
| Cookie flags      | A05 Misconfig    | 10         |
| Mass assignment   | A04 Insec Design | (E01)      |
| IDOR              | A01 Access Ctrl  | (E01)      |
| XSS stored        | A03 Injection    | (E01)      |

---

## Correções (para o E03)

As vulnerabilidades são intencionais. No E03 você vai:

1. Adicionar `reset_session` no `SessionsController#create`
2. Habilitar `protect_from_forgery` no `ApplicationController`
3. Trocar `decode_vulnerable` por `decode_secure` nos controllers da API
4. Adicionar `verify_expiration: true` onde está desabilitado
5. Configurar `httponly: true, secure: true, same_site: :strict` no session_store
6. Substituir `permit!` por strong parameters explícitos
7. Corrigir IDOR usando `current_user.orders.find` em vez de `Order.find`
8. Remover `raw()` das views e configurar CSP

Cada correção deve ser acompanhada de um teste RSpec de regressão.
