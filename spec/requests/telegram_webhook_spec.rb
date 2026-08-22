require 'rails_helper'

RSpec.describe TelegramWebhookController, telegram_bot: :rails do
  let(:default_chat_id) { 456 }
  
  describe '#ping!' do
    subject { -> { dispatch_command :ping } }
    it { should respond_with_message 'pong' }
  end

  describe '#start!' do
    subject {-> { dispatch_command :start }}
    
    let(:player) { create(:player) }
    let(:admin) { Admin.create(player_id: player.id) }
    let(:from) { {
      first_name: player.name,
      last_name: player.surname,
      username: player.nickname,
      id: player.t_id
    }}

    context 'when not authorized' do
      it { should respond_with_message "#{player.name} #{player.surname} /become_admin to use the bot!"}
    end

    context 'when authorized' do
      before { admin.accepted! }

      it { should respond_with_message "Location?" }
      
      it "should ask for date after recieving locaiton" do
        expect { dispatch_message('Test Location').to respond_with_message "Date?" }
      end

      it "should ask for time after recieving time" do
        expect { dispatch_message('12.12').to respond_with_message "Time?" }
      end

      it "should create new venue successfully" do
        expect { dispatch_message('18.00').to eq(Venue.last) }
      end
    end
  end

  describe '#become_admin!' do
    it 'creates an admin request' do
      expect { dispatch_command :become_admin }.to change(Admin, :count).by(1)
    end
  end

  describe '#login!' do
    subject {-> { dispatch_command :login }}

    let(:markup_login_url) { AuthHelper::LOGIN_MARKUP }
    it { should make_telegram_request(bot, :sendMessage).with({
      text:'Please login through this link to access Dashboard',
      reply_markup: markup_login_url,
      chat_id: default_chat_id
      })
    }
  end

  describe '#callback_query' do
    let(:chat) { { id: default_chat_id, title: 'Test Chat' } }
    let(:from) { { id: 555, first_name: 'Callback', last_name: 'Player', username: 'cbplayer' } }
    let!(:venue) { create(:venue, chat_title: 'Test Chat') }

    context 'with a whitelisted action', :callback_query do
      let(:data) { 'add_player' }

      it 'runs the action' do
        expect { subject.call }.to change { venue.players.count }.by(1)
      end
    end

    context 'with an action that is not whitelisted', :callback_query do
      # finalize_venue is a private method that `send` reached happily before
      # callback data was validated. Venue has no validations, so dispatching it
      # persisted a junk record built entirely from an empty session.
      let(:data) { 'finalize_venue' }

      it 'does not invoke the method' do
        expect { subject.call }.not_to change(Venue, :count)
      end

      it 'does not edit the message' do
        expect { subject.call }.not_to make_telegram_request(bot, :editMessageText)
      end
    end
  end
end
