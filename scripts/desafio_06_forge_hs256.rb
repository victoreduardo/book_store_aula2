#!/usr/bin/env ruby
require 'base64'
require 'json'
require 'openssl'
require 'net/http'
require 'uri'

BASE   = "http://localhost:3000"
SECRET = ENV.fetch("SECRET", "secret")

puts "=" * 55
puts "DESAFIO 06 — Forjar JWT HS256 com secret real"
puts "=" * 55
puts "Secret usado: '#{SECRET}'"
puts ""

header  = { "alg" => "HS256", "typ" => "JWT" }
payload = {
  "sub"  => "1",
  "role" => "admin",
  "iat"  => Time.now.to_i,
  "exp"  => (Time.now + 86_400).to_i
}

enc           = ->(h) { Base64.urlsafe_encode64(h.to_json, padding: false) }
header_enc    = enc.(header)
payload_enc   = enc.(payload)
signing_input = "#{header_enc}.#{payload_enc}"

digest    = OpenSSL::Digest::SHA256.new
sig_bytes = OpenSSL::HMAC.digest(digest, SECRET, signing_input)
sig_enc   = Base64.urlsafe_encode64(sig_bytes, padding: false)

token = "#{signing_input}.#{sig_enc}"

puts "Token HS256 forjado (válido e verificável):"
puts token
puts ""

puts "1) GET /api/admin/users"
puts "-" * 40
uri = URI("#{BASE}/api/admin/users")
req = Net::HTTP::Get.new(uri)
req["Authorization"] = "Bearer #{token}"
req["Accept"]        = "application/json"

begin
  res  = Net::HTTP.start(uri.hostname, uri.port) { |h| h.request(req) }
  puts "HTTP #{res.code}"
  if res.code == "200"
    users = JSON.parse(res.body)
    users.each { |u| puts "  #{u['id']}: #{u['email']} (#{u['role']})" }
  else
    puts res.body
  end
rescue => e
  puts "ERRO: #{e.message}"
end

puts ""

puts "2) DELETE /api/admin/users/3  (remove bob)"
puts "-" * 40
uri = URI("#{BASE}/api/admin/users/3")
req = Net::HTTP::Delete.new(uri)
req["Authorization"] = "Bearer #{token}"
req["Accept"]        = "application/json"

begin
  res = Net::HTTP.start(uri.hostname, uri.port) { |h| h.request(req) }
  puts "HTTP #{res.code}"
  body = JSON.parse(res.body) rescue {}
  puts body["message"] || body["error"] || res.body
rescue => e
  puts "ERRO: #{e.message}"
end

puts ""
puts "✓ DESAFIO 06 CONCLUÍDO — token HS256 assinado com secret real"
puts "  (assinatura válida — diferente do alg:none do Desafio 03)"
puts "=" * 55
