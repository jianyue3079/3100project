require "simplecov"

SimpleCov.start "rails" do
  enable_coverage :branch
  track_files "app/**/*.rb"
end
