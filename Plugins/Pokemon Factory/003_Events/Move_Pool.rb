module ZBox
    #==============================================================================
    # Example of the move_pool option.
    #==============================================================================

    # Can be called from an event with: ZBox.give_mystery_pichu
    def self.give_mystery_pichu  
      
      # A draw is made to decide HOW MANY moves will be learned from the move_pool.
      num_moves_to_learn = (rand(100) < 5) ? 2 : 1
  
      pichu_data = {
        species: :PICHU,
        level: 5,
        item: :LIGHTBALL,
        can_evolve: false,
        moves: [:THUNDERSHOCK],
        
        # The :move_pool key is used.
        move_pool: {
          # Defines how many moves will be selected from the pool.          
          # In this case, there is a 5% chance it will be 2, and a 95% chance it will be 1.
          learn_count: num_moves_to_learn,
      
          # Defines the list of available moves and their relative probability weights.
          moves: [
            # [ :MOVIMIENTO, peso ]
            # [ :MOVE, weight ]
            [:SURF, 50],
            [:FLY,  50]
          ]
          # Since both weights are equal, Surf and Fly have the same probability (50/50) of being chosen.
        }
      }

      pkmn = PokemonFactory.create(pichu_data)
      pbAddPokemon(pkmn)
    end   
end    