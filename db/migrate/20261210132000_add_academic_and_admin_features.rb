class AddAcademicAndAdminFeatures < ActiveRecord::Migration[8.1]
  def change
    add_column :sections, :max_capacity, :integer, default: 40, null: false
    add_reference :sections, :laboratory, null: true, foreign_key: true

    add_column :classlists, :grade, :string

    create_table :activity_logs do |t|
      t.references :user, null: true, foreign_key: true
      t.string :action, null: false
      t.string :target_type
      t.bigint :target_id
      t.string :summary, null: false

      t.timestamps
    end

    add_index :activity_logs, :created_at
    add_index :activity_logs, [ :target_type, :target_id ]
  end
end
