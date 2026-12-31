# frozen_string_literal: true

source "https://rubygems.org"

gem "flat_pack", "~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"
gem "recording_studio", "~> 7.8", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"
gem "recording_studio_metrics", "~> 0.10", github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.12.0"
# Named MCP tools. Not a gemspec dependency: MCP depends on Oauth, and Oauth depends on this gem.
gem "recording_studio_accessible", "~> 0.58", github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.71.0"
gem "recording_studio_admin", "~> 2.20", github: "bowerbird-app/RecordingStudio_admin", tag: "v2.34.1"
gem "recording_studio_api", "~> 1.21", github: "bowerbird-app/RecordingStudio_api", tag: "v1.33.0"
gem "recording_studio_attachable", "~> 0.34", github: "bowerbird-app/RecordingStudio_attachable", tag: "v0.49.2"
gem "recording_studio_cache", "~> 0.8", github: "bowerbird-app/RecordingStudio_cache", tag: "v0.11.0"
gem "recording_studio_icons", "~> 0.5", github: "bowerbird-app/RecordingStudio_icons", tag: "v0.6.0"
gem "recording_studio_logs", "~> 0.9", github: "bowerbird-app/RecordingStudio_logs", tag: "v0.9.0"
gem "recording_studio_mcp", "~> 0.58", github: "bowerbird-app/RecordingStudio_MCP", tag: "v0.58.0"
gem "recording_studio_moveable", "~> 6.1", github: "bowerbird-app/RecordingStudio_moveable", tag: "v6.1.1"
gem "recording_studio_oauth", "~> 0.30", github: "bowerbird-app/RecordingStudio_Oauth", tag: "v0.30.0"
# Admin 2.34.1 requires orderable; it is not on RubyGems.
gem "recording_studio_orderable", "~> 0.12", github: "bowerbird-app/RecordingStudio_orderable", tag: "v0.12.4"
gem "recording_studio_site_settings", "~> 0.7", github: "bowerbird-app/RecordingStudio_site_settings", tag: "v0.7.1"
gem "view_component", "4.19.0"

gemspec

gem "puma"
gem "sprockets-rails"

group :development, :test do
  gem "debug"
  gem "pg"
  gem "simplecov", require: false
end

group :development do
  gem "rubocop", require: false
  gem "rubocop-rails", require: false
end
