class CreateSuggestions < ActiveRecord::Migration[8.1]
  def change
    create_table :suggestions do |t|
      t.string  :title,              null: false, limit: 100
      t.text    :body,               null: false
      t.string  :submitter_name,     null: true,  limit: 50
      t.string  :submitter_contact,  null: true,  limit: 200
      t.string  :status,             null: false, limit: 20, default: "new"

      t.timestamps
    end

    add_index :suggestions, :created_at
  end
end
