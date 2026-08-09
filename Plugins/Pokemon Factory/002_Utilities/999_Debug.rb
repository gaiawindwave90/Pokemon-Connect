if $DEBUG
  #==============================================================================
  # Muestra en la consola las modificaciones de HUE y Stats de los Pokémon
  # salvajes al inicio de la batalla.
  # Displays on the console the HUE and Stats modifications of wild Pokémon 
  # at the start of the battle.
  #==============================================================================
  class Battle
    alias_method :zbox_debug_on_battlers_entering, :pbOnAllBattlersEnteringBattle  
    def pbOnAllBattlersEnteringBattle
      zbox_debug_on_battlers_entering
    
      @battlers.each do |b|
        next if !b || !b.wild?
        
        pkmn = b.pokemon
        
        debug_message = "--- Wild Pokémon Mods for #{pkmn.name} (Index: #{b.index}) ---"
        
        if pkmn.respond_to?(:zbox_hue_value) && pkmn.zbox_hue_value
          debug_message += "\nHue Change: #{pkmn.zbox_hue_value}"
        end
      
        if pkmn.respond_to?(:zbox_stat_additions) && pkmn.zbox_stat_additions
          stats_str = pkmn.zbox_stat_additions.map { |stat, val|
            formatted_val = val >= 0 ? "+#{val}" : val
            "#{stat}: #{formatted_val}"
          }.join(", ")
          debug_message += "\nStat Additions: { #{stats_str} }"
        end 
        puts debug_message
        puts "----------------------------------------------------"
      end
    end
  end

  #==============================================================================
  # Añade una opción para ejecutar los eventos de la Pokémon Factory.
  # Add an option to run Pokémon Factory events.
  #==============================================================================
  module ZBox
    # Este hash almacena los métodos de entrega que se mostrarán en el menú de depuración.
    # This hash stores the delivery methods that will be displayed in the debug menu.
    FACTORY_EVENT_REGISTRY = {}

    # Método de ayuda para registrar un nuevo evento.
    # Help method for registering a new event.
    def self.register_factory_event(display_name, method_symbol, description)
      FACTORY_EVENT_REGISTRY[display_name] = {
        method: method_symbol,
        desc: description
      }
    end
  end

  ZBox.register_factory_event(
    "Abyssal Guardian (Corviknight)",
    :give_abyssal_guardian,
    "Complete example showcasing most of the Factory's configurations."
  )
  ZBox.register_factory_event(
    "Eevee Hope",
    :give_eevee,
    "Basic example of a shiny Eevee with good IVs."
  )
  ZBox.register_factory_event(
    "Alpha Growlithe (Cannot Evolve)",
    :give_alpha_growlithe,
    "Example of a Pokémon with modified base stats using another Pokémon's stats plus an addition, and using can_evolve: to block its evolution."
  )
  ZBox.register_factory_event(
    "Porygon Glitch (Base Stats)",
    :give_glitched_porygon,
    "Demonstrates the use of base_stats: to create a Pokémon whose base stats will not change regardless of evolution or form changes."
  )
  ZBox.register_factory_event(
    "Lineage Eevee (Add Stats)",
    :give_lineage_eevee,
    "Demonstrates the use of add_stats: to create a Pokémon whose base stats can be increased+ or decreased-. This variability remains even when it evolves or changes form."
  )
  ZBox.register_factory_event(
    "Special Eevee Egg",
    :give_special_eevee_egg,
    "Example of the EggFactory to create an egg with predefined properties."
  )
  ZBox.register_factory_event(
    "Mystery Pichu (Move Pool)",
    :give_mystery_pichu,
    "Demonstrates the use of move_pool:. This Pichu can come with the moves :SURF or :FLY, but has a small chance of coming with both."
  )
  ZBox.register_factory_event(
    "Eevee (Sprite Override and Hue Change)",
    :give_eevee_override,
    "Demonstrates the use of sprite_override: which will change the sprites displayed (front, back, etc.). As well as the use of hue_change: which will change the Pokémon's palette tone."
  )
  ZBox.register_factory_event(
    "Bulbasaur Dry (Palette Swap)",
    :give_bulbasaur_dry,
    "Demonstrates the use of palette_swap: to selectively change a Pokémon's color palette using an image as a color map."
  )
  ZBox.register_factory_event(
    "Figth Golem (Type Chart Mods)",
    :figth_golem,
    "Demonstrates the use of type_chart_mods: to change the effectiveness and resistance the Pokémon will have regardless of its own types. Weak x6 to WATER AND GRASS. Resists x0.1 to NORMAL, POISON AND FIRE."
  )
  ZBox.register_factory_event(
    "Figth Fat Snorlax (Type Chart Adds)",
    :figth_fat_snorlax,
    "Demonstrates the use of type_chart_adds: to add effectiveness and resistances to those already existing on the Pokémon. Adds x0.5 resistance to FIRE AND ICE."
  )
  ZBox.register_factory_event(
    "Regional Bird (Variants)",
    :give_regional_bird,
    "Demonstrates the use of variants: to deliver different Pokémon, also including conditionals."
  )
  ZBox.register_factory_event(
    "Multibuild Arcanine (Variants)",
    :give_multibuild_arcanine,
    "Demonstrates the use of variants: to deliver the same Pokémon with different variants."
  )
  ZBox.register_factory_event(
    "Fossil Egg (Variants)",
    :give_fossil_egg,
    "Demonstrates the use of variants: to deliver an egg."
  )
  ZBox.register_factory_event(
    "Anomalous Tyranitar (Custom Moves)",
    :give_anomalous_tyranitar,
    "Demonstrates the use of custom_moves: to create custom moves."
  )
  ZBox.register_factory_event(
    "Pikachu of Ash (Custom Moves)",
    :give_pikachu_of_ash,
    "Demonstrates the use of custom_moves: together with moves:."
  )
  ZBox.register_factory_event(
    "Berserker Dragonite (Status Effect)",
    :give_berserker_dragonite,
    "Demonstrates the use of stat_changes: and apply_status_to_user: in status_effect: to create a move(:DRAGONDANCE) that affects the user."
  )
  ZBox.register_factory_event(
    "Spooky Gengar (Status Effect and Target)",
    :give_spooky_gengar,
    "Demonstrates the use of stat_changes_target: and apply_status_to_target: in status_effect: to create a move(:SCARYFACE) that affects a target. Also uses target: to define the move's scope."
  )
  ZBox.register_factory_event(
    "Drought Torkoal (Status Effect)",
    :give_drought_torkoal,
    "Demonstrates the use of change_weather: in status_effect: to create a move(:SUNNYDAY) that can alter the weather."
  )
  ZBox.register_factory_event(
    "Psy Gardevoir (Status Effect)",
    :give_psy_gardevoir,
    "Demonstrates the use of change_terrain: in status_effect: to create a move(:CALMMIND) that can alter the terrain."
  )
  ZBox.register_factory_event(
    "Trapper Ariados (Status Effect)",
    :give_trapper_ariados,
    "Demonstrates the use of add_hazards_to_target_side: in status_effect: to create a move(:TOXICSPIKES) that can set traps."
  )
  ZBox.register_factory_event(
    "Support Alcremi (Status Effect)",
    :give_support_alcremie,
    "Demonstrates the use of add_side_effect_to_user: in status_effect: to create a support move(:DECORATE)."
  )
  ZBox.register_factory_event(
    "Sacrifice Gardevoir (Status Effect)",
    :give_sacrifice_gardevoir,
    "Demonstrates the use of recoil_user: and heal_user: in status_effect: to create a move(:CELEBRATE) that heals the user or deals recoil damage."
  )
  ZBox.register_factory_event(
    "Healer Chansey (Status Effect)",
    :give_healer_chansey,
    "Demonstrates the use of heal_target: in status_effect: to create a move(:GROWL) that heals a target."
  )
  ZBox.register_factory_event(
    "Figth Dragon Charmander (Status Effect)",
    :figth_dragon_charmander,
    "Demonstrates the use of fixed_damage_target: in status_effect: to create a move(:EMBER) that deals fixed damage."
  )
  ZBox.register_factory_event(
    "Sabouter Sableye (Status Effect)",
    :give_saboteur_sableye,
    "Demonstrates the use of suppress_target_ability: in status_effect: to create a move (:CONFUSERAY) that suppresses the ability. You can edit the method to test change_target_ability: to change the ability or disable_target_last_move: to disable the last move for 'x' turns."
  )
  ZBox.register_factory_event(
    "Give King (Zorua)",
    :found_king,
    "Custom example of a Zorua with custom configurations."
  )
  ZBox.register_factory_event(
    "Fight Aqua",
    :wild_aqua,
    "Custom example of a Shiny Mew with custom configurations."
  )
  ZBox.register_factory_event(
    "Give No Name (Eevee)",
    :give_no_name_eevee,
    "Custom example of an Eevee with custom configurations."
  )
  ZBox.register_factory_event(
    "Give Gaia (Espeon)",
    :give_special_espeon,
    "Custom example of an Espeon with custom configurations."
  )

  MenuHandlers.add(:debug_menu, :pokemon_factory_events, {
    "name"        => _INTL("Pokémon Factory Events..."),
    "parent"      => :pokemon_menu,
    "description" => _INTL("Execute the Pokémon delivery methods defined in the Pokémon Factory."),
    "effect"      => proc {
      # Se comprueba si hay eventos registrados.
      # Check if there are any registered events.
      if !defined?(ZBox::FACTORY_EVENT_REGISTRY) || ZBox::FACTORY_EVENT_REGISTRY.empty?
        pbMessage(_INTL("There are no Pokémon Factory events registered."))
        next
      end
      
      loop do
        commands = ZBox::FACTORY_EVENT_REGISTRY.keys      
        cmd = pbMessage(_INTL("Choose a Factory event to run."), commands, -1)
        break if cmd < 0

        selected_event_name = commands[cmd]
        event_data = ZBox::FACTORY_EVENT_REGISTRY[selected_event_name]

        message = _INTL("Description: {1}", event_data[:desc])
        message += "\n" + _INTL("Execute this event?")
        
        if pbConfirmMessage(message)
          pbMessage(_INTL("Running {1}...", selected_event_name))
          ZBox.send(event_data[:method])
          pbMessage(_INTL("Event completed!"))
        end
      end
    }
  })
  
end
