#=======================================================================================================
# You can create your events within this module.
#=======================================================================================================

module ZBox

  #==============================================================================
  # Starter example.
  #==============================================================================

  # Can be called from an event with: ZBox.give_bulbasaur
  def self.give_bulbasaur
    bulbasaur_data = {
      species: :BULBASAUR,
      level: 5,
      item: :ORANBERRY,
      ivs: { hp: 31, attack: 31, defense: 31, spatk: 31, spdef: 31, speed: 31 },
      moves: [:TACKLE, :GROWL, :VINEWHIP]
    }

    pkmn = PokemonFactory.create(bulbasaur_data)
    pbAddPokemonWithNickname(pkmn)
  end


  # Can be called from an event with: ZBox.give_charmander
  def self.give_charmander
    charmander_data = {
      species: :CHARMANDER,
      level: 5,
      item: :ORANBERRY,
      ivs: { hp: 31, attack: 31, defense: 31, spatk: 31, spdef: 31, speed: 31 },
      moves: [:SCRATCH, :LEER, :EMBER]
    }

    pkmn = PokemonFactory.create(charmander_data)
    pbAddPokemonWithNickname(pkmn)
  end     
  
  # Can be called from an event with: ZBox.give_squirtle
  def self.give_squirtle
    squirtle_data = {
      species: :SQUIRTLE,
      level: 5,
      item: :ORANBERRY,
      ivs: { hp: 31, attack: 31, defense: 31, spatk: 31, spdef: 31, speed: 31 },
      moves: [:TACKLE, :TAILWHIP, :WATERGUN]
    }

    pkmn = PokemonFactory.create(squirtle_data)
    pbAddPokemonWithNickname(pkmn)
  end     


  #==============================================================================
  # Starter example 2.
  #==============================================================================

  # Can be called from an event with: ZBox.give_snivy
  def self.give_snivy
    snivy_data = {
      species: :SNIVY,
      level: 5,
      item: :ORANBERRY,
      ivs: { hp: 31, attack: 31, defense: 31, spatk: 31, spdef: 31, speed: 31 },
      moves: [:TACKLE, :LEER, :VINEWHIP]
    }

    pkmn = PokemonFactory.create(snivy_data)
    pbAddPokemonWithNickname(pkmn)
  end


  # Can be called from an event with: ZBox.give_litten
  def self.give_litten
    litten_data = {
      species: :LITTEN,
      level: 5,
      item: :ORANBERRY,
      ivs: { hp: 31, attack: 31, defense: 31, spatk: 31, spdef: 31, speed: 31 },
      moves: [:SCRATCH, :GROWL, :EMBER]
    }

    pkmn = PokemonFactory.create(litten_data)
    pbAddPokemonWithNickname(pkmn)
  end     
  
  # Can be called from an event with: ZBox.give_popplio
  def self.give_popplio
    popplio_data = {
      species: :POPPLIO,
      level: 5,
      item: :ORANBERRY,
      ivs: { hp: 31, attack: 31, defense: 31, spatk: 31, spdef: 31, speed: 31 },
      moves: [:POUND, :GROWL, :WATERGUN]
    }

    pkmn = PokemonFactory.create(popplio_data)
    pbAddPokemonWithNickname(pkmn)
  end  


  #==============================================================================
  # Celebi example.
  #==============================================================================

  # Can be called from an event with: ZBox.give_celebi
  def self.give_celebi
    celebi_data = {
      species: :CELEBI,
      level: 20,
      nature: :MODEST,
      item: :SOOTHEBELL,
      poke_ball: :PREMIERBALL,
	  
      # Customizes its base stats
      base_stats: { hp: 85, spatk: 135, spe: 125 },
	  
	  #And the EVs
	  evs: { hp: 4, spatk: 252, spe: 252 },
		
      ivs: { hp: 31, attack: 31, defense: 31, spatk: 31, spdef: 31, speed: 31 },
      moves: [:NASTYPLOT, :LEAFSTORM, :RECOVER, :PSYCHIC]
    }

    pkmn = PokemonFactory.create(celebi_data)
    pbAddPokemonWithNickname(pkmn)
  end

    #==============================================================================
    # Example of No Name:
    #==============================================================================

    # Can be called from an event with: ZBox.give_no_name_eevee
    def self.give_no_name_eevee 
      eevee_cyclone = {
        species: :EEVEE,
        level: 5,
        nickname: "No Name",
        nature: :TIMID,
		gender: "female",
        poke_ball: :PREMIERBALL,
        ivs: { hp: 31, attack: 31, defense: 31, spatk: 31, spdef: 31, speed: 31 },
        moves: [:SWIFT, :CONVERSION, :CHARM],

        # Moves it can remember.
        first_moves: [:CELEBRATE, :CONVERSION, :WATERGUN, :EMBER, :THUNDERSHOCK, :CONFUSION, :PURSUIT, :LEAFAGE, :POWDERSNOW, :FAIRYWIND],
		
        # Ability it will have (Even if it doesn't belong to its species).
        ability: :UPBEAT,
		
        # Item it will come with.
        item: :MASTERBALL, 
		
        # Pokémon's happiness (From 0 to 255).
        happiness: 125,
		
        # Text about its obtention (Instead of the obtention map).
        obtain_text: "Top Secret",

        # Obtention method.
        obtain_method: 4,
		
        # Hidden Power of any type regardless of IVs.
        hidden_power: :PSYCHIC,
        
        # The value to shift the tone can be any number between -360 and 360.
        hue_change: 180, 
		
        # Uses Mareep's cry.
        cry: "Cries/MAREEP",
		
        # Ribbons it comes with.
        ribbons: [:WISHING],
		
        # Customizes the Pokémon's types
        types: [:QMARKS],
		
        # Infects with strain 4 (Strains from 1 to 15).
        pokerus: 4,
		
		# Cannot evolve.
        can_evolve: false,
		
        # --- Contest Stats ---
        contest_stats: { cool: 200, beauty: 200, cute: 200, smart: 200, tough: 200 },
		
        # Cannot be released or traded, but can be deposited on the PC (May be one or more options)
        discardable: [:release, :trade],
		
        # Ideal for Pokémon that do not evolve, are in their final stage, or do not have a form change.
        base_stats: {
          hp: 95,
          attack: 70,
          defense: 84,
          special_attack: 137,
          special_defense: 120,
          speed: 137
        },
		
        # Types that are not included in the hash will be considered neutral damage.
        type_chart_mods: {
 
          # Weakness x4 to Rock
          ROCK: 4.0,
      
          # Resistance x0.1 to Bug, Steel, Grass and Dark
          BUG: 0.1,
          STEEL: 0.1,
          GRASS: 0.1,
          DARK: 0.1,
     
          # It is stated that it is immune to certain types because its original type table is being overwritten.
          NORMAL: 0.0,
          FIGHTING: 0.0,
          POISON: 0.0,
          GROUND: 0.0,
          GHOST: 0.0,
          ELECTRIC: 0.0,
          PSYCHIC: 0.0,
          DRAGON: 0.0,
          
        },
        
        # Custom Move!
        custom_moves: [
          {
            move: :QUICKATTACK,
            name: "Delta Dance",
            description: "The user does a special dance and attacks, nullifying the foes.",
            type: :QMARKS,           
            category: :SPECIAL,
            target: :AllFoes,
			
            # Never misses.
            accuracy: 0,
			
            # Acts like Quick Attack.
            priority: 3,
			
            # Originally it has 15
            total_pp: 5, 
			
            # The power is irrelevant
            power: 140,
        
            status_effect: {
              message: "{1} unleashes the power of Delta Dance!",
              
              # Suppresses the ability.
              suppress_target_ability: true
            }
          }
        ] 

      }

      pkmn = PokemonFactory.create(eevee_cyclone)
      pbAddPokemonWithNickname(pkmn)
    end

  #==============================================================================
  # Fighting a Water-type Shiny Mew example.
  #==============================================================================

  # Can be called from an event with: ZBox.wild_aqua
  def self.wild_aqua
    aqua_data = {
      species: :MEW,
      level: 100,
      shiny: true,
      nature: :MODEST,
      item: :BLUEORB,
      ivs: :perfect,
      evs: :sweeper_special,
      types: [:WATER],
	  
        # Ability it will have (Even if it doesn't belong to its species).
        ability: :DRIZZLE,
	  
      # Customizes its base stats
      base_stats: { atk: 154, spa: 154, spe: 140 },
	  
      # And Moves
        first_moves: [:HAPPYHOUR, :AQUAJET, :AURORABEAM, :ORIGINPULSE, :EXTREMESPEED, :PSYSTRIKE, :WATERFALL, :AQUAVOLT],
        moves: [:HAPPYHOUR, :AQUAJET, :AURORABEAM],
        
        # --- Custom move ---
        custom_moves: [
          {
            move: :PSYCHIC,
            name: "Aqua Strike",
            description: "The user attacks with a torrental wave. May lower the foe's SpDef.",
            power: 140,
            accuracy: 0, 
            #category: :SPECIAL, 
            type: :WATER, 
            #priority: 1, 
            total_pp: 5,
          }
        ]
      }

    pkmn = PokemonFactory.create(aqua_data)
    WildBattle.start(pkmn)
  end
  
    #==============================================================================
    # Example showing the ability to use a Pokémon's base stats and give the  
    # option to not be able to evolve.
    #==============================================================================

    def self.found_king  # Can be called from an event with: ZBox.found_king
      
      # Zoroark's stats are obtained to be used as a base.
      zoroark_stats = GameData::Species.get(:ZOROARK).base_stats

      # The hash of modified stats is created.
      alpha_stats = {
        hp:      zoroark_stats[:HP] + 25,
        attack:  zoroark_stats[:ATTACK] + 25,
        defense: zoroark_stats[:DEFENSE] + 25,
        spatk:   zoroark_stats[:SPECIAL_ATTACK] + 25,
        spdef:   zoroark_stats[:SPECIAL_DEFENSE] + 25,
        speed:   zoroark_stats[:SPEED] + 25
      }

      # Configuration Hash Definition
      zorua_data = {
        species: :ZORUA,
        level: 25,
        nickname: "King",
		gender: "male",
        shiny: true,
		
        # The value to shift the tone can be any number between -360 and 360.
        hue_change: 15, 
  
        # --- Special Modifiers ---

        # Uses Zoroark's cry.
        cry: "Cries/ZOROARK", 
        
        # Uses the improved stats. 
        base_stats: alpha_stats,

        # Cannot evolve.
        can_evolve: false,
  
        ivs: :perfect,
        evs: :sweeper_special,
		
        # Types that are not included in the hash will be considered neutral damage.
        type_chart_mods: {
 
          # No Weakness :p
      
          # Resistance x0.1 to certain types
          NORMAL: 0.1,
          COSMIC: 0.1,
          NUCLEAR: 0.1,
          ICE: 0.1,
          DRAGON: 0.1,
          WATER: 0.1,
          FIRE: 0.1,
          ELECTRIC: 0.1,
          GRASS: 0.1,
          GROUND: 0.1,
     
          # it is immune to Flying and the types it's normally weak to.
          FIGHTING: 0.0,
          FAIRY: 0.0,
          BUG: 0.0,
          FLYING: 0.0,
          
        },
		
        # Moves it can remember.
        first_moves: [:CELEBRATE, :NIGHTMARE, :HYPNOSIS, :PLAYROUGH, :RAPIDCLAWS, :PANICSONG, :BLACKORDER, :DEPLETIONBLAST, :CHILLCLAW, :FLAMECLAW, :THUNDERCLAW, :CHILLCLAW, :FLASHSTOPPER],
		
        moves: [:DEPLETIONBLAST, :PANICSONG, :SHADOWBALL],
        
        # --- Custom move ---
        custom_moves: [
          {
            move: :NIGHTDAZE,
            name: "Night Rave",
            description: "The user attacks black-colored wave that hits all. Can cause effects.",
            power: 140,
            accuracy: 95, 
            total_pp: 5,
            target: :AllFoes,			
			#----------------------------
            status_effect: {
              message: "{1} unleashed the cursed wave at the opponents!",

              # Suppresses the ability.
              suppress_target_ability: true,
          
              # Deactivates the last move for "x" turns.
             disable_target_last_move: 5,

              stat_changes_target: [
                [:DEFENSE, -2],
                [:SPECIAL_DEFENSE, -2]
              ],

              apply_status_to_target: [:CONFUSION, 100]
            }
			#----------------------------
          }
        ]
		
      }

      pkmn = PokemonFactory.create(zorua_data)
      pbAddPokemonWithNickname(pkmn)
    end     
   
   
    #==============================================================================
    # Example of an Espeon:
    #==============================================================================

    # Can be called from an event with: ZBox.give_special_espeon
    def self.give_special_espeon
      espeon_gaia = {
        species: :ESPEON,
        level: 25,
        nickname: "Gaia",
        nature: :TIMID,
		gender: "female",
		shiny: true,
        poke_ball: :PREMIERBALL,
        ivs: { hp: 31, attack: 31, defense: 31, spatk: 31, spdef: 31, speed: 31 },
        moves: [:QUICKATTACK, :BABYDOLLEYES, :SWIFT],

        # Moves it can remember.
        first_moves: [:CELEBRATE, :HOLDBACK, :AEROBLAST, :FUTURESIGHT, :ICEBEAM, :HURRICANE, :AERIALACE, :HAZE, :MIST, :HAIL, :GUST, :WATERFALL, :FLY, :OBLIVIONWING, :BLEAKWINDSTORM, :BLIZZARD, :SNOWSCAPE, :ICYWIND, :AURORAPULSE, :AIRSHOOTER, :RISINGWAVES, :REGENERATION, :AURORABEAM, :HYDROKINESIS, :CYCLONE, :WAVECRASH, :SURF, :AIRCUTTER, :AIRSLASH, :ACIDARMOR, :LIFEDEW, :HYDROPUMP, :ORIGINPULSE, :STEAMERUPTION, :SOAK, :HYDROSTEAM, :ASTRALFLARE, :COSMICBEAM],
		
        # Ability it will have (Even if it doesn't belong to its species).
        ability: :REGENERATOR,
		
        # Item it will come with.
        item: :PERFECTBALL, 
		
        # Pokémon's happiness (From 0 to 255).
        happiness: 125,
		
        # Text about its obtention (Instead of the obtention map).
        obtain_text: "Top Secret",

        # Obtention method.
        obtain_method: 4,
		
        # Hidden Power of any type regardless of IVs.
        hidden_power: :WATER,
        
        # The value to shift the tone can be any number between -360 and 360.
        #hue_change: -73, 
        hue_change: 143, 
		
        # Uses Flareon's cry.
        cry: "Cries/FLAREON",
		
        # Ribbons it comes with.
        ribbons: [:WISHING],
		
        # Customizes the Pokémon's types
        types: [:WATER, :FLYING],
		
        # Infects with strain 4 (Strains from 1 to 15).
        pokerus: 4,
				
        # --- Contest Stats ---
        contest_stats: { cool: 255, beauty: 255, cute: 255, smart: 255, tough: 255 },
		
        # Cannot be released or traded, but can be deposited on the PC (May be one or more options)
        discardable: [:release, :trade],
		
        # Ideal for Pokémon that do not evolve, are in their final stage, or do not have a form change.
        # 65,65,60,110,130,95
        base_stats: {
          hp: 95,
          attack: 80,
          defense: 95,
          special_attack: 175,
          special_defense: 110,
          speed: 200
        },
		        
        # Custom Move!
        custom_moves: [
          {
            move: :AEROBLAST,
            name: "Gaia WindWave",
            description: "Summons a large wave of air blasted at opponents, causing a heavy rain for ten turns.",
            type: :FLYING,           
            category: :SPECIAL,
            target: :AllFoes,
			
            # Never misses.
            accuracy: 0,
			
            # Acts like Quick Attack.
            priority: 1,
			
            # Originally it has 15
            total_pp: 5, 
			
            # The power is irrelevant
            power: 130,
        
            status_effect: {
              message: "{1} summoned a intense Wind Wave!",
              
              # change_weather: [:WEATHER, DURATION].
              change_weather: [:HeavyRain, 10]
            }
          }
        ] 

      }

      pkmn = PokemonFactory.create(espeon_gaia)
      pbAddPokemonWithNickname(pkmn)
    end
	
   
end  