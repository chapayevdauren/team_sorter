# frozen_string_literal: true

source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '3.4.10'

gem 'rails', '~> 8.1.0'

# The original asset pipeline for Rails [https://github.com/rails/sprockets-rails]
gem 'sprockets-rails'

# Use postgresql as the database for Active Record
gem 'pg', '~> 1.5'

# Use the Puma web server [https://github.com/puma/puma]
gem 'puma', '~> 6.6'

# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem 'importmap-rails'

# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem 'turbo-rails'

# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem 'stimulus-rails'

# Build JSON APIs with ease [https://github.com/rails/jbuilder]
gem 'jbuilder'

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: %i[windows jruby]

# Reduces boot times through caching; required in config/boot.rb
gem 'bootsnap', require: false

# Telegram bot gem used for Webhooks. 0.17 is the first release supporting
# Rails 8; earlier versions cap actionpack at < 7.1.
gem 'telegram-bot', '~> 0.17.0'

# Different types of access to payload
gem 'telegram-bot-types'

# Slim gem for Rails
gem 'slim'

# A Ruby gem to load environment variables from `.env`.
gem 'dotenv-rails'

# A pagination gem
gem 'will_paginate'

# Pinned to 3.x deliberately: tailwindcss-rails 4.x ships Tailwind CSS v4, which
# drops tailwind.config.js in favour of CSS-based configuration. This app still
# uses the v3 layout (config/tailwind.config.js plus @tailwind directives), so
# moving to v4 means rewriting the stylesheet setup -- a separate change.
gem 'tailwindcss-rails', '~> 3.3'

gem 'sentry-ruby', '~> 6.0'
gem 'sentry-rails', '~> 6.0'

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem 'debug', platforms: %i[mri windows]
  gem 'factory_bot_rails'
  gem 'rspec-its'
  gem 'rspec-rails'
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem 'web-console'

  # A Ruby code linter. Development-only so it stays out of the production image.
  gem 'rubocop', require: false
end

group :test do
  gem 'capybara'
  gem 'faker'
  gem 'selenium-webdriver'
end
