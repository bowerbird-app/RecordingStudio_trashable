class CreatePressClippings < ActiveRecord::Migration[8.1]
  def change
    create_table :press_clippings, id: :uuid do |t|
      t.string :title, null: false
      t.string :slug, null: false

      t.timestamps
    end

    add_index :press_clippings, :slug, unique: true
  end
end
