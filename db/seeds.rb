puts "Seeding User..."

# 1. Create User (Find by email to avoid duplicates)
user = User.find_or_create_by!(email_address: "john@example.com") do |u|
  u.name = "John Doe"
  u.password = "password123"
  u.password_confirmation = "password123"
  u.address = "123 Main St, Cary, NC 27513"
  u.phone_number = "555-0199"
end

puts "User '#{user.name}' is ready."
puts "Login with: john@example.com / password123"

# ...

puts "Seeding Products..."

# 2. Create Products (Find by name)
Product.find_or_create_by!(name: "Pro Gaming Laptop") do |product|
  product.category = "Electronics"
  product.quantity = 50
  product.price = 1200
end

Product.find_or_create_by!(name: "Wireless Headphones") do |product|
  product.category = "Audio"
  product.quantity = 100
  product.price = 250
end

puts "Products seeded."

# 3. Create Credit Card (Find by card number)
puts "Seeding Credit Card..."

if user
  # We check if this specific card number already exists for this user
  CreditCard.find_or_create_by!(card_number: "4242424242424242", user: user) do |card|
    card.name = "John's Visa"
    card.expiration_date = Date.today + 3.years
    card.cvv = "123"
  end
  puts "Credit card for #{user.name} is ready!"
else
  puts "Error: User could not be found or created."
end

puts "Done!"