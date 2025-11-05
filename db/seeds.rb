# db/seeds.rb
# Create sample products
products = [
  {
    name: "Premium Wireless Headphones",
    description: "High-quality wireless headphones with noise cancellation and premium sound quality.",
    price: 299.99,
    stock_quantity: 50,
    image_url: "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400"
  },
  {
    name: "Smart Fitness Watch",
    description: "Advanced fitness tracking with heart rate monitoring and GPS.",
    price: 199.99,
    stock_quantity: 30,
    image_url: "https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400"
  },
  {
    name: "Organic Cotton T-Shirt",
    description: "Comfortable and sustainable organic cotton t-shirt in various colors.",
    price: 29.99,
    stock_quantity: 100,
    image_url: "https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400"
  },
  {
    name: "Stainless Steel Water Bottle",
    description: "Eco-friendly insulated water bottle that keeps drinks cold for 24 hours.",
    price: 39.99,
    stock_quantity: 75,
    image_url: "https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=400"
  },
  {
    name: "Professional Camera Backpack",
    description: "Durable camera backpack with padded compartments and laptop sleeve.",
    price: 89.99,
    stock_quantity: 25,
    image_url: "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400"
  },
  {
    name: "Wireless Charging Pad",
    description: "Fast wireless charging pad compatible with all Qi-enabled devices.",
    price: 49.99,
    stock_quantity: 60,
    image_url: "https://images.unsplash.com/photo-1586953208448-b95a79798f07?w=400"
  }
]

products.each do |product_attrs|
  Product.create!(product_attrs)
end

puts "Created #{Product.count} sample products"