class CreateTranscations < ActiveRecord::Migration[8.0]
  def change
    create_table :transcations do |t|
      t.timestamps
    end
  end
end
