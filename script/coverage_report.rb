require "simplecov"

SimpleCov.collate Dir["coverage-results/*/.resultset.json"], "rails" do
  enable_coverage :branch
  track_files "app/**/*.rb"
  minimum_coverage line: 80
  formatter SimpleCov::Formatter::MultiFormatter.new([
    SimpleCov::Formatter::SimpleFormatter,
    SimpleCov::Formatter::HTMLFormatter
  ])
end
