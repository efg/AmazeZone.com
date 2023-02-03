json.extract! product, :id, :prod_id, :name, :category, :quantity, :price, :created_at, :updated_at
json.url product_url(product, format: :json)
