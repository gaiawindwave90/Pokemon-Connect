module ZBox

    #==============================================================================
    # Ejemplo de type_chart_mods y type_chart_adds 
    # Example of type_chart_mods and type_chart_adds 
    #==============================================================================

    # --- Reemplazar la Tabla de Tipos ---
    # --- Replace the Type Chart ---
    
    # Can be called from an event with: ZBox.figth_golem
    def self.figth_golem
      golem_data = {
        species: :GOLEM,
        level: 100,
    
        # Types that are not included in the hash will be considered neutral damage.
        type_chart_mods: {
          # Weakness x6 to Water and Plant
          WATER: 6.0,
          GRASS: 6.0,
      

          # Resistance x0.1 to Normal, Poison and Fire
          NORMAL: 0.1,
          POISON: 0.1,
          FIRE: 0.1,
      
          # It is stated that it is immune to electrical because its original type table is being overwritten.
          ELECTRIC: 0.0,
          
        }
      }
  
      pkmn = ZBox::PokemonFactory.create(golem_data)
      WildBattle.start(pkmn)
    end

    # --- Add the Type Chart ---

    # NOTE: CAUTION! IF YOU ADD A MULTIPLIER TO A TYPE THAT THE POKÉMON ALREADY HAS ONE TO, 
    # IT WILL BE MULTIPLIED BY THAT VALUE. SO IF YOU ADD "ICE: 2" TO A POKÉMON THAT HAS 
    # A 4X WEAKNESS TO THIS TYPE, IT WILL BE MULTIPLIED BY OUR VALUE, MAKING IT NOW 8X WEAK TO THE ICE TYPE.

    # Can be called from an event with: ZBox.figth_fat_snorlax
    def self.figth_fat_snorlax
      snorlax_data = {
        species: :SNORLAX,
        level: 50,
    
        # Instead of replacing, the ones that the Pokémon already possesses will be added.
        type_chart_adds: {
          FIRE: 0.5,
          ICE: 0.5
        }
      }
  
      pkmn = ZBox::PokemonFactory.create(snorlax_data)
      WildBattle.start(pkmn)
    end
end   



