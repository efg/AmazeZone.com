class CreateCreditCards < ActiveRecord::Migration[8.0]
  def change
    create_table :credit_cards do |t|
      t.string :name, null: false
      t.string :card_number, null: false
      t.date :expiration_date, null: false
      t.string :cvv, null: false

      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
