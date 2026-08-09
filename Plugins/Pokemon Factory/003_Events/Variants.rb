module ZBox
    #==============================================================================
    # Example of variants: to deliver different Pokémon.
    #------------------------------------------------------------------------------
    #
    # The weights: do not need to add up to 100; the script already takes care 
    # of creating the probabilities based on the sum of the weights:.
    #==============================================================================

    # Can be called from an event with: ZBox.give_regional_bird
    def self.give_regional_bird  
      
      bird_data = {
        # --- Common Attributes ---

        # All Pokémon given by this event will be level 15.
        level: 15,
        
        # --- Variant Definition ---
        variants: [
          # --- Base Variants (Always available) ---
          
          # Variant 1: Pidgey (Weight 40)
          { weight: 40,
            config: { species: :PIDGEY, 
                      nature: :JOLLY 
            }
          },
          # Variant 2: Spearow (Weight 30)
          { weight: 30,
            config: { species: :SPEAROW, 
                      nature: :ADAMANT 
            }
          },
          # Variant 3: Hoothoot (Weight 30)
          { weight: 30,
            config: { species: :HOOTHOOT, 
                      nature: :CALM 
            }
          },
          
          # --- Conditional Variants (Depend on the game's state) ---
          
          # Variant 4: Taillow (Only if Variable 40 is equal to or greater than 1)
          
          # It has a high weight, but will only be considered if the condition is met.
          { weight: 50,             
            condition: proc { $game_variables[40] >= 1 },
            config: {
              species: :TAILLOW,
              ability_index: 1, 
              moves: [:WINGATTACK, :QUICKATTACK, :FOCUSENERGY, :AERIALACE]
            }
          },
          
          # Variant 5: Starly (Only if Variable 40 is equal to 2)
          { weight: 50,
            condition: proc { $game_variables[40] == 2 },
            config: {
              species: :STARLY,
              ability_index: 1, 
              moves: [:WINGATTACK, :QUICKATTACK, :ENDEAVOR, :AERIALACE]
            }
          },
          
          # Variant 6: Shiny Fletchling (Only if Switch 12 is ON)
          { weight: 20,
            condition: proc { $game_switches[12] },
            config: {
              species: :FLETCHLING,
              shiny: true,
              ability_index: 1,
              moves: [:PECK, :QUICKATTACK, :FLAIL, :ACROBATICS]
            }
          }
        ]
      }
      
      pkmn = PokemonFactory.create(bird_data)
      pbAddPokemon(pkmn)
    end


    #==============================================================================
    # Example of variants: to deliver the same Pokémon with different variants.
    #==============================================================================

    # Can be called from an event with: ZBox.give_multibuild_arcanine
    def self.give_multibuild_arcanine  
      
      arcanine_data = {
        # All variants will share these attributes.
        species: :ARCANINE,
        level: 50,
        shiny: true,
        poke_ball: :FASTBALL,
        ivs: :perfect, 
        
        # --- Variant Definition ---
        variants: [
          # --- Variant 1: Physical Attacker (Weight 40) ---
          { weight: 40,
            config: {
              nickname: "Blaze",
              nature: :ADAMANT,
              ability: :INTIMIDATE,
              item: :LIFEORB,
              evs: :sweeper_physical, # 252 Atk, 252 Spe, 4 HP
              moves: [:FLAREBLITZ, :EXTREMESPEED, :WILDCHARGE, :CLOSECOMBAT]
            }
          },
          
          # --- Variant 2: Special Attacker (Weight 40) ---
          { weight: 40,
            config: {
              nickname: "Inferno",
              nature: :TIMID,
              ability: :FLASHFIRE,
              item: :CHOICESPECS,
              evs: :sweeper_special, # 252 SpA, 252 Spe, 4 HP
              moves: [:FLAMETHROWER, :DRAGONPULSE, :SCORCHINGSANDS, :EXTREMESPEED]
            }
          },
          
          # --- Variant 3: Defensive Tank (Weight 20) ---
          { weight: 20,
            config: {
              nickname: "Guardian",
              nature: :IMPISH,
              ability: :INTIMIDATE,
              item: :HEAVYDUTYBOOTS,
              evs: :tank_physical, # 252 HP, 252 Def, 4 SpD
              moves: [:FLAREBLITZ, :WILLOWISP, :MORNINGSUN, :TELEPORT]
            }
          }
        ]
      }
      
      pkmn = PokemonFactory.create(arcanine_data)
      pbAddPokemonWithNickname(pkmn)
    end


    #==============================================================================
    # Example of variants: to deliver an egg.
    #==============================================================================
    
    # Can be called from an event with: ZBox.give_fossil_egg
    def self.give_fossil_egg  
      
      fossil_egg_data = {

        # All variants will share these attributes.
        steps_to_hatch: 1,
        obtain_method: 1, 
        obtain_text: "Science Museum",
        poke_ball: :POKEBALL,
        
        # --- Variant Definition (what will hatch from the egg) ---
        variants: [
          # --- Variant 1: Omanyte (Common, Weight 45) ---
          { weight: 45,
            config: {
              species: :OMANYTE,
              nature: :MODEST,
              moves: [:CONSTRICT, :WITHDRAW] 
            }
          },
          
          # --- Variant 2: Kabuto (Common, Weight 45) ---
          { weight: 45,
            config: {
              species: :KABUTO,
              nature: :ADAMANT,
              moves: [:SCRATCH, :HARDEN]
            }
          },
          
          # --- Variant 3: Aerodactyl (Rare, Weight 10) ---
          { weight: 10,
            config: {
              species: :AERODACTYL,
              shiny: true, 
              nature: :JOLLY,
              ability_index: 2, 
              moves: [:WINGATTACK, :SUPERSONIC, :BITE]
            }
          }
        ]
      }
      
      if EggFactory.create(fossil_egg_data)
        pbMessage(_INTL("I wonder what that Egg will hatch into?"))
      else
        pbMessage(_INTL("Oh, you can't carry it with you. Make some space in your party and come back."))
      end
    end 
end    