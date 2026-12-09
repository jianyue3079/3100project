#!/bin/sh
set -eu

: "${DATABASE_URL:?Set DATABASE_URL to your PostgreSQL connection string}"
: "${SECRET_KEY_BASE:?Set SECRET_KEY_BASE to a platform-generated secret}"

bundle exec ruby bin/rails db:migrate
bundle exec ruby bin/rails db:seed
exec bundle exec ruby bin/rails server -b 0.0.0.0 -p "${PORT:-3000}"
