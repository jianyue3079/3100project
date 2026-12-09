require_relative "../script/coverage"
ENV["RAILS_ENV"] = "test"
require_relative "../config/environment"
require "rspec/rails"

abort "Tests must run in the test environment" unless Rails.env.test?

RSpec.configure do |config|
  config.use_transactional_fixtures = true
end
