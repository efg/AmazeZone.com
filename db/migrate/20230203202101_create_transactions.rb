class CreateTransactions < ActiveRecord::Migration[6.1]
  def change
    create_table :transactions do |t|
      t.string :trans_no
      t.integer :quantity
      t.numeric :total_cost

      t.timestamps
    end
  end
end
