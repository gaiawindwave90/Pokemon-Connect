module ZBox
    # You can use any name as long as it starts with "self." and the name is separated with "_" if necessary.
    # To call them via an event, use ZBox.(name without the self.). Review the examples.

    #==============================================================================
    # Example showing almost all applicable settings.
    #==============================================================================
    
    # Can be called from an event with: ZBox.give_abyssal_guardian
    def self.give_abyssal_guardian 
            
      # --- Full Configuration Hash Definition ---
      guardian_data = {

        # --- Basic Attributes ---
        
        # Internal name of the Pokémon.
        species: :CORVIKNIGHT, 

        # Level.
        level: 75,  
        
        # Name the Pokémon will have.
        nickname: "Abyss Wing",

        # Gender of the Pokémon.
        gender: "male",   
      
        # If a form doesn't exist, it loads the base form. 
      # form: 1,
        
        # If it is Shiny.
        shiny: true,  
      
        # If it is a SuperShiny.
      # super_shiny: true,

        # Pokeball it comes in (Use its internal name).
        poke_ball: :CHERISHBALL, 
        
        # A fixed personal ID.
      # personal_id: 1234567890,  
        

        # --- Combat Attributes ---

        # Ability it will have (From those it can possess). 
      # ability_index: 1,

        # Ability it will have (Even if it doesn't belong to its species).
        ability: :MIRRORARMOR,  

        # Nature of the Pokémon.
        nature: :ADAMANT, 

        # Hidden Power of any type regardless of IVs.
        hidden_power: :BUG,
        
        # Item it will come with.
        item: :LEFTOVERS, 
        
        # # Deletes the moves you learn in the levels prior to the one you obtained them. Must be false to activate
      # reset_moves: false,

        # Moveset (It is filled with what it learns per level if 4 are not defined and "reset_moves:" is not included)
        moves: [:IRONHEAD, :SPIRITSHACKLE, :BODYPRESS, :ROOST], 

        # Moves it can remember.
        first_moves: [:PECK, :LEER, :PHANTOMFORCE, :SHADOWFORCE, :SHADOWSNEAK, :SHADOWBALL, :SHADOWCLAW, :SPECTRALTHIEF, :SPIRITSHACKLE],

        # HP the Pokémon is received with.
      # hp: 1,

        # Experience the Pokémon will have. This overwrites the assigned level.  
      # exp: 5500,

        # Custom Cry (The path must be relative to the project's "Audio/SE/").
        cry: "Cries/PIDGEOT", 

        # --- IVs y EVs ---

        # Using Preset.
      # ivs: :perfect, 

        # Manually.
        ivs: { hp: 31, attack: 31, def: 31, spa: 31, spd: 31, spe: 31 },

        # Using Preset.
      # evs: :tank_physical, # Using Preset.

        # Manually.
        evs: { hp: 252, def: 252, spe: 4 },


        # --- Origin and Ownership Attributes ---

        # Original Trainer.
        owner_name: "Zik",

        # Trainer's gender.
        owner_gender: 0,

        # 2 = English.
        owner_language: 2,

        # A random ID that is not the player's will be assigned 
      # owner_foreign: true 

        # Sets the given number as the ID
        owner_foreign: 23256, 

        # Level at which it was obtained.
        obtain_level: 70,
        
        # Map where it was obtained.
      # obtain_map: 42,

        # Text about its obtention (Instead of the obtention map).
        obtain_text: "At the peak of an ancient mountain.",

        # Obtention method.
        obtain_method: 4,
        
        # Date it was obtained (In this case, it will be your system's current time).
      # time_received: Time.now.to_i

        # Custom date it was obtained: Time.new(year, month, day, hour, minute, second). 
        time_received: Time.new(2023, 12, 25, 10, 30, 0).to_i,


        # --- Status and Miscellaneous Attributes ---

        # Pokémon's happiness (From 0 to 255).
        happiness: 255, 

        # Ribbons it comes with.
        ribbons: [:WORLDCHAMPION],

        # Alternating marks: ●, ▲, ■, ♥, ★, ♦.
        markings: [0, 1, 3, 1, 0, 2], 

        # Infects with a random strain and duration.
     #  pokerus: true

        # Infects with strain 4 (Strains from 1 to 15).
        pokerus: 4,
        

        # --- Egg Attributes (if we declare obtain_method: 1) ---

        # Map where it hatched.
     #  hatched_map: 1, 

        # When it hatched (Same format as with time_received:).
     #  time_egg_hatched: Time.new(2023, 12, 25, 10, 30, 0).to_i,
        
        # --- Contest Stats ---
        contest_stats: { cool: 100, beauty: 50, cute: 10, smart: 80, tough: 120 },
        
        # --- Restrictions ---

        # Cannot be released, traded, or deposited on the PC (May be one or more options)
        discardable: [:release, :trade, :store],  
        
        # --- Special Pokémon ---

        # If it were a Shadow Pokémon
      # shadow: true, 

        # If it were fused
      # fused: pkmn2, 
      
      
        # --- Base Modifications ---

        # Customizes the Pokémon's types
        types: [:STEEL, :GHOST],

        # Customizes its base stats
        base_stats: { hp: 255, atk: 255, def: 255 }
      }
      
      # --- Creation and Delivery ---

      # We create the Pokémon and save it in "pkmn"
      pkmn = PokemonFactory.create(guardian_data)
      
      # In case you want the HP to be a percentage instead of a fixed value, you have to apply it once the Pokémon is created.
      pkmn.hp = (pkmn.totalhp / 2).floor 

      # Method to give a Pokémon, but skipping the naming part.
      pbAddPokemonWithNickname(pkmn) 
    end     
end    