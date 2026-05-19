#!/usr/bin/env ruby

require 'base64'
require 'json'

token = ARGV[0] || ENV['JWT_TOKEN']

if token.nil? || token.empty?
  puts "Uso: ruby #{__FILE__} SEU_TOKEN_JWT"
  puts ""
  puts "Obtenha um token primeiro:"
  puts "  curl -s -X POST http://localhost:3000/api/login \\"
  puts "    -H 'Content-Type: application/json' \\"
  puts "    -d '{\"email\":\"alice@user.com\",\"password\":\"password123\"}'"
  exit 1
end

parts = token.split(".")

if parts.length != 3
  puts "Token inválido — deve ter 3 partes separadas por '.'"
  exit 1
end

decode_b64 = ->(s) {
  padded = s + "=" * ((4 - s.length % 4) % 4)
  Base64.urlsafe_decode64(padded)
}

begin
  header_json  = JSON.parse(decode_b64.(parts[0]))
  payload_json = JSON.parse(decode_b64.(parts[1]))
rescue => e
  puts "Erro ao decodificar: #{e.message}"
  exit 1
end

puts "=" * 55
puts "TOKEN DECODIFICADO"
puts "=" * 55
puts ""
puts ">>> HEADER:"
puts JSON.pretty_generate(header_json)
puts ""
puts ">>> PAYLOAD:"
puts JSON.pretty_generate(payload_json)
puts ""
puts ">>> ASSINATURA (base64url):"
puts parts[2][0..40] + "..."
puts ""
puts "=" * 55
puts "ANÁLISE:"
puts "  Algoritmo : #{header_json['alg']}"
puts "  Tipo      : #{header_json['typ']}"
puts "  Subject   : #{payload_json['sub']}"
puts "  Role      : #{payload_json['role']}"

if payload_json['exp']
  exp_time = Time.at(payload_json['exp'])
  puts "  Expira em : #{exp_time.strftime('%d/%m/%Y %H:%M:%S')}"
  puts "  Situação  : #{exp_time > Time.now ? 'VÁLIDO' : 'EXPIRADO'}"
end

puts ""
puts "CLAIM DE ACESSO IDENTIFICADO: 'role' = '#{payload_json['role']}'"
puts "=" * 55
