# frozen_string_literal: true

require 'rails_helper'
require 'timeout'

module PlayerServices
  RSpec.describe DivideToTeams do
    # The service reads venue.players.game_ordered, which goes through the games
    # join table, so both sides have to be persisted and linked.
    def venue_with_ratings(ratings)
      create(:venue).tap do |venue|
        ratings.each_with_index do |rating, index|
          player = create(:player, rating: rating, name: "P#{index}")
          Game.create!(player: player, venue: venue)
        end
      end
    end

    def team_totals(teams)
      teams.map { |team| team.sum(&:rating) }
    end

    describe '#call' do
      it 'returns the requested number of teams, evenly sized' do
        venue = venue_with_ratings([5.0] * 12)

        teams = described_class.new(venue, 3, 12).call

        expect(teams.size).to eq(3)
        expect(teams.map(&:size)).to all(eq(4))
      end

      it 'places every player exactly once' do
        venue = venue_with_ratings([5.0] * 12)

        teams = described_class.new(venue, 3, 12).call
        ids = teams.flatten.map(&:id)

        expect(ids.uniq.size).to eq(12)
      end

      it 'uses only the requested number of players' do
        venue = venue_with_ratings([5.0] * 10)

        teams = described_class.new(venue, 2, 6).call

        expect(teams.flatten.size).to eq(6)
      end

      it 'finds the perfectly balanced split when one exists' do
        # Totals 44.0, so two balanced teams are 22.0 each.
        venue = venue_with_ratings([9.0, 8.0, 7.0, 6.0, 5.0, 4.0, 3.0, 2.0])

        teams = described_class.new(venue, 2, 8).call

        expect(team_totals(teams)).to all(be_within(0.001).of(22.0))
      end

      it 'balances ratings that cannot sum exactly' do
        # Ratings a half-step apart do not land on a clean per-team total, so
        # this exercises the closest-match path rather than an exact hit.
        venue = venue_with_ratings([7.5, 6.5, 5.5, 4.5, 3.5, 2.5])

        teams = described_class.new(venue, 2, 6).call

        expect(team_totals(teams)).to all(be_within(1.0).of(15.0))
      end

      it 'completes for a roster too large to enumerate exhaustively' do
        # Splitting 30 players into 2 teams means C(30,15) -- over 155 million
        # combinations. Enumerating them all does not finish.
        venue = venue_with_ratings(Array.new(30) { |i| (i % 10) + 1.0 })

        teams = Timeout.timeout(20) { described_class.new(venue, 2, 30).call }

        expect(teams.size).to eq(2)
        expect(teams.flatten.size).to eq(30)
      end
    end
  end
end
