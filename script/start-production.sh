#!/bin/sh
set -eu

: "${DATABASE_URL:?Set DATABASE_URL to your PostgreSQL connection string}"
: "${SECRET_KEY_BASE:?Set SECRET_KEY_BASE to a platform-generated secret}"

bundle exec ruby bin/rails db:migrate
bundle exec ruby bin/rails db:seed
if [ "${RENDER_SERVICE_ID:-}" = "srv-dccpqod9el5s73cn8q00" ] &&
   [ "${RENDER_EXTERNAL_HOSTNAME:-}" = "campus-lost-found-3100.onrender.com" ]; then
  bundle exec ruby bin/rails runner - <<'RESET_DEMO'
abort "Demo reset requires production PostgreSQL" unless Rails.env.production? &&
  ApplicationRecord.connection.adapter_name == "PostgreSQL"

ApplicationRecord.transaction do
  connection = ApplicationRecord.connection
  connection.execute("LOCK TABLE items, claims IN SHARE ROW EXCLUSIVE MODE")
  unless connection.table_exists?("demo_reset_20261210_items")
    emails = %w[library@example.test member@example.test sports@example.test]
    facilities = ["University Library", "University Sports Centre"]
    unless User.order(:email).pluck(:email) == emails && Facility.order(:name).pluck(:name) == facilities
      raise "Unexpected accounts or facilities in the demo database"
    end

    connection.execute("CREATE TABLE demo_reset_20261210_items AS TABLE items")
    connection.execute("CREATE TABLE demo_reset_20261210_claims AS TABLE claims")
    Claim.delete_all
    Item.delete_all
    load Rails.root.join("db/seeds.rb").to_s
    unless Item.available.count == 6 && Item.count == 6 && !Claim.exists?
      raise "Demo seed verification failed"
    end
    puts "Demo reset complete: six available listings and no claims"
  end
end
RESET_DEMO
fi
exec bundle exec ruby bin/rails server -b 0.0.0.0 -p "${PORT:-3000}"
