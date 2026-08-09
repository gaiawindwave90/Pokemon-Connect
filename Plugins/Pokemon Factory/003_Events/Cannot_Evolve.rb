module ZBox
    #==============================================================================
    # Example showing the ability to use a Pokémon's base stats and give the  
    # option to not be able to evolve.
    #==============================================================================

    def self.give_alpha_growlithe  # Can be called from an event with: ZBox.give_alpha_growlithe
      
      # Arcanine's stats are obtained to be used as a base.
      arcanine_stats = GameData::Species.get(:ARCANINE).base_stats

      # The hash of modified stats is created.
      alpha_stats = {
        hp:      arcanine_stats[:HP] + 15,
        attack:  arcanine_stats[:ATTACK] + 15,
        defense: arcanine_stats[:DEFENSE] + 15,
        spatk:   arcanine_stats[:SPECIAL_ATTACK] + 15,
        spdef:   arcanine_stats[:SPECIAL_DEFENSE] + 15,
        speed:   arcanine_stats[:SPEED] + 15
      }

      # Configuration Hash Definition
      growlithe_data = {
        species: :GROWLITHE,
        level: 50,
        nickname: "Alpha",
        shiny: true,
  
        # --- Special Modifiers ---

        # Uses Arcanine's cry.
        cry: "Cries/ARCANINE", 
        
        # Uses the improved stats. 
        base_stats: alpha_stats,

        # Cannot evolve.
        can_evolve: false,
  
        ivs: :perfect,
        evs: :sweeper_physical,
        moves: [:FLAREBLITZ, :EXTREMESPEED, :WILDCHARGE, :CLOSECOMBAT]
      }

      pkmn = PokemonFactory.create(growlithe_data)
      pbChooseWildPokemonByVersion(pkmn)
    end     
end    