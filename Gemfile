# frozen_string_literal: true

source "https://rubygems.org"

# Specify your gem's dependencies in recording_studio_agents.gemspec
gemspec

# GitHub-only gems. The gemspec pins the floors; these lines give Bundler a source and a tag.
gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"
gem "recording_studio", "~> 7.17", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"
gem "recording_studio_accessible", "~> 0.71", github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"
gem "recording_studio_ai", "~> 0.28", github: "bowerbird-app/RecordingStudio_AI", tag: "v0.28.0"
gem "recording_studio_api", "~> 1.34", github: "bowerbird-app/RecordingStudio_api", tag: "v1.34.0"
gem "recording_studio_icons", "~> 0.6", github: "bowerbird-app/RecordingStudio_icons", tag: "v0.6.0"
gem "recording_studio_logs", "~> 0.10", github: "bowerbird-app/RecordingStudio_logs", tag: "v0.10.0"
gem "recording_studio_metrics", "~> 0.12", github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"
gem "recording_studio_moveable", "~> 6.2", github: "bowerbird-app/RecordingStudio_moveable", tag: "v6.2.0"
gem "recording_studio_trashable", "~> 1.4", github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.4.0"
gem "view_component", "~> 4.19"

gem "devise"
gem "puma", "~> 8.1"
gem "sprockets-rails"

group :development, :test do
  gem "debug"
  gem "minitest-mock"
  gem "simplecov", require: false
end

group :development do
  gem "rubocop", require: false
  gem "rubocop-rails", require: false
end
