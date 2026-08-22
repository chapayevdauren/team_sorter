# frozen_string_literal: true

module PlayerServices
  # Service Object to divide players to balanced teams.
  class DivideToTeams
    # Team totals are sums of floats, so two totals that are equal in intent are
    # regularly a few ulps apart. Comparing them with == misses those, which is
    # what the exact match here used to do.
    RATING_TOLERANCE = 0.001

    # Ceiling on how many candidate teams are examined when picking each team.
    #
    # The search space is C(players, team_size) and it explodes: 15 players into
    # 3 teams is 3_003 candidates, but 30 players into 2 teams is 155_117_520,
    # which does not finish and takes the bot down with it. Past this many
    # candidates the search stops enumerating the space and samples it instead.
    MAX_CANDIDATES = 50_000

    attr_reader :venue, :teams_count, :players_count

    def initialize(venue, teams_count, players_count)
      @venue = venue
      @teams_count = teams_count
      @players_count = players_count
    end

    def call
      players = venue.players.game_ordered.first(players_count)
      team_size = players_count / teams_count
      # Not an average rating despite the arithmetic: this is the total each
      # team should add up to.
      target = players.sum(&:rating) / teams_count
      result = []

      until players.blank?
        team = pick_team(players.to_a, team_size, target)
        players -= team
        result << team
      end

      result
    end

    private

    # Returns the team whose total sits closest to the target, picking at random
    # among the teams that reach it so one roster does not always split the same
    # way.
    def pick_team(pool, team_size, target)
      return pool if pool.size <= team_size

      balanced = nil
      balanced_seen = 0
      closest = nil
      closest_diff = Float::INFINITY

      each_candidate_team(pool, team_size) do |team|
        diff = (team.sum(&:rating) - target).abs

        if diff <= RATING_TOLERANCE
          balanced_seen += 1
          # Reservoir sampling: gives every balanced team an equal chance
          # without holding them all in memory first.
          balanced = team if rand(balanced_seen).zero?
        elsif diff < closest_diff
          closest = team
          closest_diff = diff
        end
      end

      balanced || closest
    end

    def each_candidate_team(pool, team_size, &block)
      if combination_count(pool.size, team_size) <= MAX_CANDIDATES
        pool.combination(team_size, &block)
      else
        MAX_CANDIDATES.times { block.call(pool.sample(team_size)) }
      end
    end

    # C(n, k), abandoned as soon as it passes the ceiling. team_size is at most
    # half the pool, so the running count only grows and stopping early is safe.
    def combination_count(pool_size, team_size)
      return 0 if team_size.negative? || team_size > pool_size

      (0...team_size).reduce(1) do |count, i|
        break MAX_CANDIDATES + 1 if count > MAX_CANDIDATES

        count * (pool_size - i) / (i + 1)
      end
    end
  end
end
