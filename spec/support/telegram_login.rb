# frozen_string_literal: true

# Signs a request spec in through the real Telegram login flow rather than by
# stubbing it, so AuthHelper#check_auth? -- the HMAC verification protecting the
# dashboard -- is exercised on the way in.
#
# Telegram signs login payloads with HMAC-SHA256, keyed on the SHA256 digest of
# the bot token. This mirrors that construction so the signature the controller
# recomputes matches the one sent.
module TelegramLogin
  def login_as(player)
    get root_path, params: telegram_auth_params(player)
  end

  def telegram_auth_params(player)
    data = {
      'id' => player.t_id.to_s,
      'first_name' => player.name,
      'last_name' => player.surname,
      'username' => player.nickname,
      'auth_date' => Time.now.to_i.to_s
    }
    data.merge('hash' => telegram_signature(data))
  end

  def telegram_signature(data)
    check_data = data.sort.to_h.map { |k, v| "#{k}=#{v}" }.join("\n")
    secret = Digest::SHA256.digest(ENV.fetch('BOT_TOKEN'))
    OpenSSL::HMAC.hexdigest(OpenSSL::Digest.new('sha256'), secret, check_data)
  end
end

RSpec.configure do |config|
  config.include TelegramLogin, type: :request
end
