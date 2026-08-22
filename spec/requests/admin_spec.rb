# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Admins', type: :request do
  let(:player) { create(:player) }

  describe 'GET /admin/index' do
    context 'when signed out' do
      it 'redirects to the login page' do
        get admin_index_path
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when signed in as an admin' do
      before do
        Admin.create!(player: player).accepted!
        login_as(player)
      end

      it 'returns http success' do
        get admin_index_path
        expect(response).to have_http_status(:success)
      end

      it 'lists pending admin requests' do
        pending_player = create(:player, name: 'Pendington')
        Admin.create!(player: pending_player)

        get admin_index_path

        expect(response.body).to include('Pendington')
      end
    end
  end

  describe 'GET /admin/update' do
    let(:requesting_player) { create(:player) }
    let(:admin_request) { Admin.create!(player: requesting_player) }

    before do
      Admin.create!(player: player).accepted!
      login_as(player)
    end

    it 'accepts the request and redirects back to the index' do
      get admin_update_path(admin_request_id: admin_request.id, accepted: true)

      expect(response).to redirect_to(admin_index_path)
      expect(admin_request.reload).to be_accepted
    end

    it 'rejects the request when accepted is absent' do
      get admin_update_path(admin_request_id: admin_request.id)

      expect(response).to redirect_to(admin_index_path)
      expect(admin_request.reload).to be_rejected
    end
  end
end
