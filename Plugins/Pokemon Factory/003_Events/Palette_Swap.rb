module ZBox
    #=============================================================================================================
    # Example of palette_swap:
    #
    # You need to create an image 2px high. 
    # The width will depend on the number of colors you want to change in the palette. 
    # The original colors will go in the first row and the colors that will replace them in the second.
    # NOTE: Although the script has a certain tolerance, created for the icons, keep in mind that if you 
    # want the evolutionary line, forms, icons and their shiny versions to have continuity, you'll also need to 
    # add their color palettes along with the color that will replace them. If you don't, the tolerance 
    # will find similar colors, but the result won't be ideal.
    #=============================================================================================================
    
    # NOTE: NOT RECOMMENDED FOR USE IF YOU HAVE THE DBK ANIMATED POKÉMON SYSTEM, 
    # BECAUSE THE LARGER THE SPRITESHEET, THE LONGER IT WILL TAKE TO APPLY OR 
    # IT MAY EVEN CRASH THE GAME
    
    
    # Can be called from an event with: ZBox.give_bulbasaur_dry 
    def self.give_bulbasaur_dry  
      bulbasaur_data = {
        species: :BULBASAUR,
        level: 30,
        nickname: "Drysaur",
        poke_ball: :ULTRABALL,
        
        # --- Palette Swap ---
        # It is assumed that a file "BULBASAUR_DRY" exists in
        # the "Graphics/Plugins/Pokemon Factory/Palettes/" folder.
        palette_swap: "DRY"
      }

      pkmn = PokemonFactory.create(bulbasaur_data)      
      pbAddPokemonWithNickname(pkmn)
    end
end   



