puts "Limpando banco..."
Transfer.delete_all
Order.delete_all
Comment.delete_all
Book.delete_all
User.delete_all

puts "Criando usuários..."

admin = User.create!(
  name:     "Admin BookStore",
  email:    "admin@bookstore.com",
  password: "password123",
  role:     "admin",
  credits:  9999
)

alice = User.create!(
  name:    "Alice Silva",
  email:   "alice@user.com",
  password: "password123",
  role:    "user",
  credits: 500
)

bob = User.create!(
  name:    "Bob Santos",
  email:   "bob@user.com",
  password: "password123",
  role:    "user",
  credits: 300
)

puts "Criando livros..."

books_data = [
  {
    title:       "Clean Code",
    author:      "Robert C. Martin",
    description: "Um guia prático para escrever código limpo e sustentável.",
    price:       89.90
  },
  {
    title:       "The Pragmatic Programmer",
    author:      "David Thomas, Andrew Hunt",
    description: "Da teoria à prática: como se tornar um programador melhor.",
    price:       79.90
  },
  {
    title:       "Designing Data-Intensive Applications",
    author:      "Martin Kleppmann",
    description: "Fundamentos de sistemas distribuídos e bancos de dados modernos.",
    price:       120.00
  },
  {
    title:       "Rails Security Guide",
    author:      "Heiko Webers",
    description: "Tudo sobre segurança em aplicações Ruby on Rails.",
    price:       0.00
  }
]

books = books_data.map { |b| Book.create!(b) }

puts "Criando comentários (incluindo XSS)..."

Comment.create!(
  book: books[0],
  user: alice,
  body: "Leitura essencial para qualquer desenvolvedor. Recomendo muito!"
)

Comment.create!(
  book: books[0],
  user: bob,
  body: 'Ótimo livro! <script>document.title="XSS:"+document.cookie</script>'
)

Comment.create!(
  book: books[1],
  user: alice,
  body: "Mudou minha forma de pensar sobre software."
)

puts "Criando pedidos..."

Order.create!(user: alice, book: books[0], total: 89.90, status: "completed")
Order.create!(user: bob,   book: books[1], total: 79.90, status: "completed")
Order.create!(user: admin, book: books[2], total: 120.00, status: "pending")
Order.create!(user: alice, book: books[3], total: 0.00,   status: "completed")

puts "Criando transferências..."

Transfer.create!(sender: alice, recipient: admin, amount: 50, note: "teste inicial")

puts ""
puts "━" * 50
puts "✓ Seed concluído!"
puts ""
puts "  Usuários criados:"
puts "  admin@bookstore.com  / password123  (admin,  9999 créditos)"
puts "  alice@user.com       / password123  (user,   #{alice.reload.credits} créditos)"
puts "  bob@user.com         / password123  (user,   #{bob.reload.credits} créditos)"
puts ""
puts "  Livros: #{Book.count}"
puts "  Comentários: #{Comment.count}  (1 com XSS payload)"
puts "  Pedidos: #{Order.count}"
puts "━" * 50
