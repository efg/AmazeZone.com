class CreateTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :transactions do |t|
      t.integer :quantity, null: false
      t.decimal :total_cost, null: false

      t.references :user, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :credit_card, null: false, foreign_key: true

      t.timestamps
    end
  end
end