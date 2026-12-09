Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true
  config.active_record.dump_schema_after_migration = false
  config.consider_all_requests_local = false
  config.assume_ssl = true
  config.force_ssl = true
  config.logger = ActiveSupport::Logger.new($stdout)
  config.log_level = :info
end
