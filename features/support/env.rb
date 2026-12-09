require_relative "../../script/coverage"
ENV["RAILS_ENV"] = "test"
require "cucumber/rails"
require "database_cleaner/active_record"

Capybara.default_driver = :rack_test
Cucumber::Rails::World.use_transactional_tests = true
require "rspec/expectations"
