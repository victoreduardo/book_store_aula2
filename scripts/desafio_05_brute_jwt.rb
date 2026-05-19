#!/usr/bin/env ruby
require 'base64'
require 'json'
require 'openssl'

token = ARGV[0]

unless token
  puts "Uso: ruby #{__FILE__} TOKEN_JWT"
  puts ""
  puts "Obtenha um token primeiro:"
  puts "  ruby scripts/desafio_01_decode_jwt.rb  (para ver o token)"
  puts "  ou curl -s -X POST http://localhost:3000/api/login \\"
  puts "       -H 'Content-Type: application/json' \\"
  puts "       -d '{\"email\":\"alice@user.com\",\"password\":\"password123\"}'"
  exit 1
end

parts = token.split(".")
unless parts.length == 3
  puts "Token inválido."
  exit 1
end

signing_input = "#{parts[0]}.#{parts[1]}"
token_sig     = parts[2]

WORDLIST = %w[
  secret password 123456 password123 admin secret123 test
  development rails jwt jwt_secret mysecret mypassword
  changeme letmein qwerty abc123 monkey master pass
  hello world welcome 1234567890 football baseball dragon
  iloveyou master sunshine princess shadow superman batman
  trustno1 login starwars solo corvette cheese donald
  freedom whatever qazwsx pa$$word p@ssword P@ssword1
  S3cr3t s3cr3t Secret1 Secret123 secretkey secret_key
  jwt-secret jwt_key api_secret app_secret rails_secret
  bookstore bookstore123 BookStore BOOKSTORE my_secret
  development test production staging local default
  supersecret topsecret ultrasecret megasecret opensesame
  sesame swordfish abcdef 654321 121212 000000 111111
  999999 696969 123123 987654 pass123 pass1234 test123
  admin123 root root123 toor password1 password12
  Password Password1 Password123 passw0rd P4ssword
  1q2w3e 1q2w3e4r qwerty123 qwerty1 q1w2e3r4
  sample example demo foobar foo bar baz
] + (1..100).map { |i| "secret#{i}" } +
    %w[my-secret my_jwt_secret rails_app_secret app123
       supersecretkey verysecretkey topsecretkey
       jwttoken jwtkey jwt123 jwtpassword]

puts "=" * 55
puts "DESAFIO 05 — JWT Secret Bruteforce"
puts "=" * 55
puts "Token       : #{token[0..50]}..."
puts "Assinatura  : #{token_sig[0..30]}..."
puts "Wordlist    : #{WORDLIST.size} candidates"
puts ""

found   = nil
tested  = 0
start   = Time.now
digest  = OpenSSL::Digest::SHA256.new

WORDLIST.each do |candidate|
  tested += 1
  sig_bytes = OpenSSL::HMAC.digest(digest, candidate, signing_input)
  computed  = Base64.urlsafe_encode64(sig_bytes, padding: false)

  if computed == token_sig
    found = candidate
    break
  end
end

elapsed = (Time.now - start).round(4)

if found
  puts "✓ SECRET ENCONTRADO: '#{found}'"
  puts "  Testados    : #{tested}/#{WORDLIST.size}"
  puts "  Tempo       : #{elapsed}s"
  puts ""
  puts "PRÓXIMO PASSO → Desafio 06: forjar token HS256 com este secret"
  puts "  SECRET='#{found}' ruby scripts/desafio_06_forge_hs256.rb"
else
  puts "✗ Secret não está na wordlist (#{elapsed}s, #{tested} candidates)"
  puts "  Dica: tente adicionar o nome da app ou variações de 'secret'"
end

puts "=" * 55
