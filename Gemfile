source "https://rubygems.org"
ruby "~> 3.3.0"

gem "rails", "~> 8.0.0"
gem "puma", "~> 6.0"
gem "bcrypt", "~> 3.1"
gem "tzinfo-data", platforms: %i[windows jruby]

group :production do
  gem "pg", "~> 1.5"
end

group :development, :test do
  gem "sqlite3", "~> 2.1"
end

group :test do
  gem "rspec-rails", "~> 7.1"
  gem "cucumber-rails", "~> 4.0", require: false
  gem "database_cleaner-active_record", "~> 2.2"
  gem "simplecov", "~> 0.22", require: false
end
