# THE OPTIONS MUST BE ENTERED EXACTLY AS WRITTEN

#=============================================================================
# Options for stat_changes: and stat_changes_target:
# :ATTACK
# :DEFENSE
# :SPECIAL_ATTACK
# :SPECIAL_DEFENSE
# :SPEED
# :ACCURACY
# :EVASION
#==============================================================================
# Options for apply_status_to_user: and apply_status_to_target:
# :SLEEP
# :POISON
# :BURN
# :PARALYSIS
# :FROZEN
# :ATTRACTION
# :FLINCH
#==============================================================================
# Options for target:
# :NearFoe          (Un oponente cercano, a elegir) 
# :AllNearFoes      (Todos los oponentes cercanos)
# :Foe              (Un oponente cualquiera, incluso lejano)
# :AllFoes          (Todos los oponentes)
# :NearAlly         (Un aliado cercano)
# :UserOrNearAlly   (El usuario o un aliado cercano)
# :AllAllies        (Todos los aliados, sin incluir al usuario)
# :UserAndAllies    (El usuario y todos sus aliados)
# :NearOther        (Cualquier otro Pokémon cercano, a elegir)
# :AllNearOthers    (Todos los demás Pokémon cercanos)
# :Other            (Cualquier otro Pokémon, a elegir)
# :AllBattlers      (Todos los Pokémon en el campo)
# :User             (El propio usuario)
#==============================================================================
# Options for change_weather:
# :Sun	            Día Soleado	    
# :Rain	            Lluvia     
# :Sandstorm	      Tormenta Arena   
# :Hail	            Granizo	        
# :HarshSun	        Sol Abrasador   
# :HeavyRain	      Diluvio	        
# :StrongWinds	    Vientos Fuertes	
# :ShadowSky	      Cielo Sombrío	    
# :None	            Ninguno	        
#=============================================================================
# Options for change_terrain:
# :Electric	        Campo Eléctrico	
# :Grassy	          Campo de Hierba	
# :Misty	          Campo de Niebla	
# :Psychic	        Campo Psíquico	
# :None	            Ninguno		
#==============================================================================
# Options for add_hazards_to_target_side:
# :STEALTHROCK	    Trampa Rocas	
# :SPIKES	          Púas	
# :TOXICSPIKES	    Púas Tóxicas	
# :STICKYWEB	      Red Pegajosa	
#==============================================================================
# Options for add_side_effect_to_user:
# :TAILWIND	        Viento Afín	
# :REFLECT	        Reflejo
# :LIGHTSCREEN    	Pantalla de Luz
# :AURORAVEIL	      Velo Aurora	 
# :SAFEGUARD	      Velo Sagrado
# :MIST	   	        Neblina
#==============================================================================
# NOTE ABOUT heal_user:, heal_target:, fixed_damage_target: and recoil_user:
#
# If the value you provide is less than 2 (e.g., 0.5, 0.25),
# the system will treat it as a percentage of the maximum HP.
# If the value is 2 or greater (e.g., 50, 100),
# the system will treat it as a fixed amount of HP.
#==============================================================================

module ZBox
    #==============================================================================
    # Example of custom_moves:
    #==============================================================================
 
    # Can be called from an event with: ZBox.give_anomalous_tyranitar
    def self.give_anomalous_tyranitar  
      
      titan_data = {
        species: :TYRANITAR,
        level: 85,
        nickname: "Anomaly",
        shiny: true,
        poke_ball: :DUSKBALL,
        item: :ASSAULTVEST,
        ivs: :perfect,
        base_stats: { atk: 204, spa: 4, spe: 121 },
        
        # --- Custom moves ---
        custom_moves: [
          # A "Crunch" that becomes a priority attack and has its own name.
          {
            move: :CRUNCH,
            
            # Personalized name
            name: "Abyssal Bite",  
            
            # Custom description.
            description: "It crushes with surprising sharp fangs. It can lower the defense.",  
            
            # Originally it has 15
            total_pp: 10, 
            
            # Slightly increased power.
            power: 90,    
            
            # Acts like Quick Attack.
            priority: 1   
          },
          
          # A "Stone Edge" that never misses.
          {
            move: :STONEEDGE,
            
            # 0 or 101 means it always hits.
            accuracy: 0,        
           
            power: 100
          },
          
          # A Dark-type "Earthquake" 
          {
            move: :EARTHQUAKE,

            # Changes its type to Dark.
            type: :DARK,       
            
            power: 100,
          },
          
          # A physical "Ice Beam" to use its high Attack.
          {
            move: :ICEBEAM,
            
            # Ahora usa el Ataque Físico. 
            # Now uses Physical Attack.
            category: :PHYSICAL, 
            
            power: 90,
          }
        ]
      }
      
      pkmn = PokemonFactory.create(titan_data)
      pbAddPokemonWithNickname(pkmn)
    end

    #==============================================================================
    # Example of custom moves: with moves:
    #==============================================================================
    
    # Can be called from an event with: ZBox.give_pikachu_of_ash
    def self.give_pikachu_of_ash  
      
      pikachu_data = {
        species: :PIKACHU,
        level: 88,
        item: :LIGHTBALL,
        poke_ball: :POKEBALL,
        ivs: :perfect,
        evs: :sweeper_special,
        happiness: 255,
        owner_name: "Ash",
        
        # The moveset is defined without the custom move.
        moves: [:QUICKATTACK, :IRONTAIL, :ELECTROWEB],
        
        # --- Custom move ---
        custom_moves: [
          {
            move: :THUNDERSHOCK,
            name: "Giga Thunder",
            description: "The most powerful Thunder Shock in the world.",
            power: 110,
            accuracy: 0, 
            total_pp: 15,
          }
        ]
      }
      
      pkmn = PokemonFactory.create(pikachu_data)
      pbAddPokemonWithNickname(pkmn)
    end

    #==============================================================================
    # Example of status_effect:
    #==============================================================================

    # --- Movements that affect the user ---

    # Can be called from an event with: ZBox.give_berserker_dragonite
    def self.give_berserker_dragonite  
      
      dragonite_data = {
        species: :DRAGONITE,
        level: 100,
        nickname: "Berserker",
        item: :LUMBERRY,
        ivs: :perfect,
        evs: :sweeper_physical,
        moves: [:DRAGONCLAW, :EXTREMESPEED, :ROOST],
        
        custom_moves: [
          {
            move: :DRAGONDANCE,
            name: "Dragon's Wrath",
            description: "Wild dance that greatly increases Attack and Speed, but lowers defenses.",
            
            
            status_effect: {
              # Message that will appear when you use the movement. {1} is the one who uses the movement
              message: "The fury of {1} is unleashed!",
              
              
              stat_changes: [
                [:ATTACK, 3],
                [:SPEED, 2],
                [:DEFENSE, -2],         
                [:SPECIAL_DEFENSE, -2]
              ],

            # apply_status_to_user: [:STATUS, PROBABILITY] 
              apply_status_to_user: [:CONFUSION, 30]   

            # Multiple Status
            # apply_status_to_user: [ [:CONFUSION, 30], [:PARALYSIS, 30] ]

            }
          }
        ]
      }
      
      pkmn = ZBox::PokemonFactory.create(dragonite_data)
      WildBattle.start(pkmn)
    end


    # --- Moves that affect the opponent ---

    # Can be called from an event with: ZBox.give_spooky_gengar   
    def self.give_spooky_gengar
      gengar_data = {
        species: :GENGAR,
        level: 100,
        moves: [:SHADOWBALL, :SLUDGEBOMB, :THUNDERBOLT],
        
        custom_moves: [
          {
            move: :SCARYFACE, 
            name: "Spectral Gaze",
            description: "A terrifying gaze that lowers one's defenses. It can paralyze and confuse.",
            type: :GHOST,
            
            # Targets that the move will affect.":AllFoes" refers to all opponents.
            target: :AllFoes,
            
            status_effect: {
              message: "{1} casts a terrifying look!",

              stat_changes_target: [
                [:DEFENSE, -2],         
                [:SPECIAL_DEFENSE, -2]
              ],
              apply_status_to_target: [
                [:PARALYSIS, 30], 
                [:CONFUSION, 30]  
              ]
            }
          }
        ]
      }
      
      pkmn = ZBox::PokemonFactory.create(gengar_data)
      pbAddPokemon(pkmn)
    end

    # --- Movements to change the climate ---

    # Can be called from an event with: ZBox.give_drought_torkoal
    def self.give_drought_torkoal
      torkoal_data = {
        species: :TORKOAL,
        level: 100,
        custom_moves: [
          {
            move: :SUNNYDAY,
            name: "Sudden Drought",
            description: "It causes a scorching sun that lasts for 8 turns.",
            status_effect: {
              # There's really no difference with message:
              message_user: "{1} expels a cloud of ash that intensifies the sun!",
            
              # change_weather: [:WEATHER, DURATION]
              change_weather: [:Sun, 8]
            }
          }
        ]
      }
      pkmn = ZBox::PokemonFactory.create(torkoal_data)
      pbAddPokemon(pkmn)
    end

    # --- Movements to change terrains ---

    # Can be called from an event with: ZBox.give_psy_gardevoir
    def self.give_psy_gardevoir
      gardevoir_data = {
        species: :GARDEVOIR,
        level: 100,
        custom_moves: [
          {
            move: :CALMMIND,
            name: "Psionic Pulse",
            description: "It emits a wave that creates a strange field and sharpens the mind.",
            status_effect: {
              message_user: "The mind of {1} expanded, altering the battlefield!",
              stat_changes: [[:SPECIAL_ATTACK, 1]],
              
            # change_terrain: [:TERRAIN, DURATION]
              change_terrain: [:Psychic, 10]
            }
          }
        ]
      }
      pkmn = ZBox::PokemonFactory.create(gardevoir_data)
      pbAddPokemon(pkmn)
    end


    # --- Movements to set traps ---

    # Can be called from an event with: ZBox.give_trapper_ariados
    def self.give_trapper_ariados
      ariados_data = {
        species: :ARIADOS,
        level: 100,
        custom_moves: [
          {
            move: :TOXICSPIKES,
            name: "Spider's Nest",
            description: "It weaves a complex web of poisonous and sticky traps.",
            status_effect: {
              message: "¡{1} has woven a nest of traps in the enemy field!",
              
              # There can be multiple effects
              add_hazards_to_target_side: [
                { hazard: :TOXICSPIKES, message: "Poison spikes were scattered all around {1}'s feet!" },
                { hazard: :STICKYWEB,   message: "A sticky web has been laid out beneath {1}'s feet!" }
              ]
            }
          }
        ]
      }
      pkmn = ZBox::PokemonFactory.create(ariados_data)
      pbAddPokemon(pkmn)
    end


    # --- Support movements ---

    # Can be called from an event with: ZBox.give_support_alcremie
    def self.give_support_alcremie
      alcremie_data = {
        species: :ALCREMIE,
        level: 100,
    
        custom_moves: [
          {
            move: :DECORATE,
            name: "Glazed Fortress",
            description: "Cover the equipment with a sweet and durable protective barrier.",
            target: :UserAndAllies,
            status_effect: {
              message_user: "{1} covered its team with a protective icing!",
             
              add_side_effect_to_user: [
                { effect: :REFLECT,     duration: 8, message: "A barrier raised {1}'s Defense!" },
                { effect: :LIGHTSCREEN, duration: 6, message: "A barrier raised {1}'s Special Defense!" },
                { effect: :SAFEGUARD,   duration: 10, message: "{1} became cloaked in a mystical veil!" }
              ]
            }
          }
        ]
      }
  
      pkmn = ZBox::PokemonFactory.create(alcremie_data)
      pbAddPokemon(pkmn)
    end


    # --- Move that heals the user or deals recoil damage ---
    
    # Can be called from an event with: ZBox.give_sacrifice_gardevoir
    def self.give_sacrifice_gardevoir
      gardevoir_data = {
        species: :GARDEVOIR,
        level: 100,
        hp: 9,
        custom_moves: [
          {
            move: :CELEBRATE,
            name: "Vital Sacrifice",
            description: "It restores all HP, but the user suffers great damage in return.",
            status_effect: {
              message_user: "{1} channels their own life force!",

              # The user receives 50% of their maximum HP as recoil damage.
              recoil_user: 0.5,

              # Heals 100% of maximum HP.
              heal_user: 1
              
            }
          }
        ]
      }
      pkmn = ZBox::PokemonFactory.create(gardevoir_data)
      pbAddPokemon(pkmn)
    end

    # --- Movement that heals a target ---
    
    # Can be called from an event with: ZBox.give_healer_chansey
    def self.give_healer_chansey
      chansey_data = {
        species: :CHANSEY,
        level: 100,
        custom_moves: [
          {
            move: :GROWL,
            target: :UserOrNearAlly,
            name: "Heal Pulse",
            description: "It emits a calming wave that restores an ally's HP.",
            status_effect: {
              message: "{1} emits a healing wave!",
              
              # Heals the target for 25% of their maximum HP.
              heal_target: 0.25
            }
          }
        ]
      }
      pkmn = ZBox::PokemonFactory.create(chansey_data)
      pbAddPokemon(pkmn)
    end

    # --- Move that deals fixed damage --- ---

    # Can be called from an event with: ZBox.figth_dragon_charmander
    def self.figth_dragon_charmander
      charmander_data = {
        species: :CHARMANDER,
        level: 20,
        custom_moves: [
          {
            move: :EMBER,
            name: "Dragon Flame",
            description: "It unleashes a shockwave that always inflicts 80 HP of damage.",
            type: :DRAGON,           
            category: :SPECIAL,

            # The power is irrelevant, it's so it comes out like ???
            power: 1,
        
            status_effect: {
              message: "{1} unleashes a furious shockwave!",
              
              # Inflicts 40 fixed damage to the target.
              fixed_damage_target: 80
            }
          }
        ]
      }
      pkmn = ZBox::PokemonFactory.create(charmander_data)
      WildBattle.start(pkmn)
    end


    # --- Move that cancels the last one used, changes the ability, or deactivates it.

    # Can be called from an event with: ZBox.give_saboteur_sableye
    def self.give_saboteur_sableye
      sableye_data = {
        species: :SABLEYE,
        level: 100,
    
        custom_moves: [
          {
            move: :CONFUSERAY,
            name: "Total Maleficent",
            description: "A terrible spell that nullifies the opponent's abilities.",
            type: :DARK,
            target: :NearFoe,
        
            status_effect: {
              message: "{1} casts a terrible curse upon its opponent!",

              # Suppresses the ability.
              suppress_target_ability: true,

              # Change the ability to another one.
            # change_target_ability: :INTIMIDATE,
          
              # Deactivates the last move for "x" turns.
            # disable_target_last_move: 10,

              stat_changes_target: [
                [:DEFENSE, -1],
                [:SPECIAL_DEFENSE, -1]
              ],

              apply_status_to_target: [:CONFUSION, 100]
            }
          }
        ]
      }
  
      pkmn = ZBox::PokemonFactory.create(sableye_data)
      pbAddPokemon(pkmn)
    end
end   



