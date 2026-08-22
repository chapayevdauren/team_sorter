# frozen_string_literal: true

# Telegram bot configuration.
#
# The gem discovers its settings through Telegram::Bot::ConfigMethods#bots_config,
# which reads Rails.application.credentials[:telegram] or
# Rails.application.secrets[:telegram]. Rails 7.2 removed `secrets` entirely and
# this app keeps no encrypted credentials, so neither source exists any more --
# the config is assigned here from the environment instead.
#
# Replies are sent synchronously, inside the webhook request. The gem also offers
# `async: true`, which was set previously, but it is unsafe on this deployment:
# it enqueues replies through ActiveJob, whose default adapter runs jobs on an
# in-process thread. The production machine suspends once it has answered the
# webhook, so a queued reply can be discarded before it is ever delivered.
#
# The token falls back to a placeholder rather than raising, because the Docker
# build boots the app for assets:precompile with no bot credentials present. A
# missing token surfaces as a 401 from the Telegram API at runtime.
Telegram.bots_config = {
  default: {
    token: ENV.fetch('BOT_TOKEN', 'missing-bot-token'),
    username: ENV.fetch('BOT_NAME', nil)
  }
}
