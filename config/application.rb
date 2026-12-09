require_relative "boot"
require "rails"
require "active_model/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"

Bundler.require(*Rails.groups)

module CampusLostFound
  class Application < Rails::Application
    config.load_defaults 8.0
    config.time_zone = "Hong Kong"
    config.session_store :cookie_store, key: "_campus_lost_found", expire_after: 8.hours, httponly: true, same_site: :lax
  end
end
