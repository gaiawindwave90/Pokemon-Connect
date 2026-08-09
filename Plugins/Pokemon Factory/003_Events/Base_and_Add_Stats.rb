module ZBox

    #==============================================================================
    # Example of base_stats and add_stats 
    #==============================================================================
    
    # Can be called from an event with: ZBox.give_glitched_porygon
    def self.give_glitched_porygon
      porygon_data = {
        species: :PORYGON,
        level: 25,
        nickname: "P0ryg0n_err",
        nature: :SERIOUS,
        ivs: :zero,
        hue_change: 180,
        
        
        # Even if it evolves or changes form, the statistics will be the same.
        # Ideal for Pokémon that do not evolve, are in their final stage, or do not have a form change.
        base_stats: {
          hp: 30,
          attack: 30,
          defense: 30,
          special_attack: 150,
          special_defense: 30,
          speed: 150
        },
    
        moves: [:TRIATTACK, :DISCHARGE, :RECOVER, :SIGNALBEAM]
      }
  
      pkmn = ZBox::PokemonFactory.create(porygon_data)
      pbAddPokemonWithNickname(pkmn)
    end

    # Can be called from an event with: ZBox.give_lineage_eevee
    def self.give_lineage_eevee
      eevee_data = {
        species: :EEVEE,
        level: 100,
        nickname: "Noble Heart",
        shiny: true,
        item: :SILKSCARF,
        nature: :SERIOUS,
        ivs: :zero,
    
        # These stats are added to or subtracted from the Pokémon's stats. 
        # This variation remains even when it evolves or changes form.
        add_stats: {
          hp: 30,
          attack: 30,
          defense: -15,
          special_attack: 30,
          special_defense: -15,
          speed: 20
        },
    
        moves: [:QUICKATTACK, :TAILWHIP, :BITE]
      }
  
      pkmn = ZBox::PokemonFactory.create(eevee_data)
      pbAddPokemon(pkmn)
    end
end   



