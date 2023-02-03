json.extract! transaction, :id, :trans_no, :quantity, :total_cost, :created_at, :updated_at
json.url transaction_url(transaction, format: :json)
