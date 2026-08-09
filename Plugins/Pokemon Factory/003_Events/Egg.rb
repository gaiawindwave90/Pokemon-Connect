module ZBox
    #==============================================================================
    # Example of a personalized egg.
    #==============================================================================

    
    # Can be called from an event with: ZBox.give_special_eevee_egg
    def self.give_special_eevee_egg 
      
      # Egg Configuration Hash Definition
      eevee_egg_config = {
        # level: are not needed, pbGenerateEgg does it for us.
        species: :EEVEE,
        
        # How many steps it will need to hatch. If not set, it will be the Pokémon's default.
        steps_to_hatch: 1,  
        
        # Hidden Attributes (Post-Hatch) 
        shiny: true,
        nature: :TIMID,
        ability_index: 2,
        ivs: :perfect, 
        
        # Origin Data.
        obtain_text: "Day-Care Couple"
      }
      
 
      # The EggFactory is called.
      if EggFactory.create(eevee_egg_config)
        # The factory already shows the "Got an Egg" message, so here we can add an additional message if we want.
        pbMessage(_INTL("Take good care of it!"))
      else
        # The factory returns nil if the party is full.
        pbMessage(_INTL("Oh, you don't have any room in your party!"))
      end
    end   
end    