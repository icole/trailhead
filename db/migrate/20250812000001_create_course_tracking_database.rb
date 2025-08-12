class CreateCourseTrackingDatabase < ActiveRecord::Migration[8.0]
  def change
    # Users table
    create_table :users do |t|
      t.string :email_address, null: false
      t.string :password_digest, null: false

      t.timestamps
    end
    add_index :users, :email_address, unique: true

    # Tracks table - organize courses by hobby/topic
    create_table :tracks do |t|
      t.string :name, null: false
      t.string :status, null: false, default: 'active'
      t.text :notes
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
    add_index :tracks, :status

    # Resources table - individual courses
    create_table :resources do |t|
      t.string :title, null: false
      t.string :provider
      t.string :external_url
      t.text :notes
      t.references :track, null: false, foreign_key: true

      t.timestamps
    end

    # Resource Units table - tasks/lessons within courses
    create_table :resource_units do |t|
      t.string :title, null: false
      t.integer :position, null: false
      t.integer :duration_minutes
      t.boolean :required, null: false, default: true
      t.boolean :completed, null: false, default: false
      t.datetime :completed_at
      t.references :resource, null: false, foreign_key: true

      t.timestamps
    end
    add_index :resource_units, [ :resource_id, :position ], unique: true
    add_index :resource_units, :completed
  end
end
