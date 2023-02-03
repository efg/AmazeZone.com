class CreateCreditCards < ActiveRecord::Migration[6.1]
  def change
    create_table :credit_cards do |t|
      t.string :name
      t.string :card_no
      t.date :exp_date
      t.string :cvv

      t.timestamps
    end
  end
end
