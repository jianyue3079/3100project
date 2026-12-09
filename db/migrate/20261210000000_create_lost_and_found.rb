class CreateLostAndFound < ActiveRecord::Migration[8.0]
  def change
    create_table :facilities do |t|
      t.string :name, null: false
      t.string :kind, null: false
      t.timestamps
    end
    add_index :facilities, :name, unique: true

    create_table :users do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.integer :role, null: false
      t.references :facility, foreign_key: true
      t.timestamps
    end
    add_index :users, :email, unique: true
    add_check_constraint :users, "(role = 0 AND facility_id IS NULL) OR (role = 1 AND facility_id IS NOT NULL)", name: "user_role_facility"

    create_table :items do |t|
      t.references :facility, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description, null: false
      t.string :category, null: false
      t.date :found_date, null: false
      t.integer :status, default: 0, null: false
      t.timestamps
    end
    add_index :items, [:status, :found_date]
    add_check_constraint :items, "status IN (0, 1, 2)", name: "item_status"

    create_table :claims do |t|
      t.references :item, null: false, foreign_key: true
      t.references :claimant, null: false, foreign_key: { to_table: :users }
      t.text :evidence_description, null: false
      t.string :contact_details, null: false
      t.integer :status, default: 0, null: false
      t.timestamps
    end
    add_index :claims, [:item_id, :claimant_id], unique: true
    add_index :claims, :item_id, unique: true, where: "status IN (0, 1, 3)", name: "one_open_or_collected_claim_per_item"
    add_check_constraint :claims, "status IN (0, 1, 2, 3)", name: "claim_status"
  end
end
