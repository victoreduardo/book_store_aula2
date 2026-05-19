class CreateBooks < ActiveRecord::Migration[7.1]
  def change
    create_table :books do |t|
      t.string  :title,  null: false
      t.string  :author, null: false
      t.text    :description
      t.decimal :price,  precision: 8, scale: 2, default: 0
      t.timestamps
    end
  end
end
