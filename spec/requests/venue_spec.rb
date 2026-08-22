# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Venues', type: :request do
  let(:player) { create(:player) }

  describe 'GET /venues' do
    context 'when signed out' do
      it 'redirects to the login page' do
        get venues_path
        expect(response).to redirect_to(root_path)
      end
    end

    context 'when signed in as an admin' do
      let!(:own_venue) { create(:venue, location: 'Own Pitch') }
      let!(:other_venue) { create(:venue, location: 'Someone Elses Pitch') }

      before do
        Admin.create!(player: player).accepted!
        Game.create!(player: player, venue: own_venue)
        login_as(player)
      end

      it 'returns http success' do
        get venues_path
        expect(response).to have_http_status(:success)
      end

      it 'shows only venues the player is part of' do
        get venues_path

        expect(response.body).to include('Own Pitch')
        expect(response.body).not_to include('Someone Elses Pitch')
      end
    end

    context 'when signed in as a super admin' do
      let!(:own_venue) { create(:venue, location: 'Own Pitch') }
      let!(:other_venue) { create(:venue, location: 'Someone Elses Pitch') }

      before do
        Admin.create!(player: player).sadmin!
        login_as(player)
      end

      it 'shows every venue' do
        get venues_path

        expect(response.body).to include('Own Pitch')
        expect(response.body).to include('Someone Elses Pitch')
      end
    end
  end
end
