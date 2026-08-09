class PokemonSystem
  attr_accessor :shiny_chance
  attr_accessor :skip_level_moves
  attr_accessor :special_moves
  attr_accessor :debug
  attr_accessor :exptrainerboost
  attr_accessor :expwildboost
  
  alias newoptionmode_initialize initialize
  def initialize
    newoptionmode_initialize

    @skip_level_moves   = 1      #skip level up moves (0=ff, 1=on)
    @special_moves    = 0     #special moves (0=off, 1=on)
    @exptrainerboost = 50
    @expwildboost = 50
    @textinput     = 1
if $DEBUG = true
@debug = 0
else
@debug = 1
end
#    if Settings::SHINY_POKEMON_CHANCE
#      @shiny_chance = Settings::SHINY_POKEMON_CHANCE
#    else
#      @shiny_chance = 16
#    end 
  end
  end
 


#MenuHandlers.add(:options_menu, :special_moves, {
  #"name"        => _INTL("Special Moves"),
  #"order"       => 140,
  #"type"        => EnumOption,
  #"parameters"  => [_INTL("On"), _INTL("Off")],
  #"description" => _INTL("On or off for special, event, TM and egg moves that can be taught via the move reminder."),
#  "get_proc"    => proc { next $PokemonSystem.special_moves },
#  "set_proc"    => proc { |value, _scene| $PokemonSystem.special_moves = value }
#})

#MenuHandlers.add(:options_menu, :skip_level_moves, {
#  "name"        => _INTL("Skip Level-Up Moves"),
#  "order"       => 150,
#  "type"        => EnumOption,
#  "parameters"  => [_INTL("On"), _INTL("Off")],
#  "description" => _INTL("Toggles on or off for skipping level-up moves like in Gen 9."),
#  "get_proc"    => proc { next $PokemonSystem.skip_level_moves },
#  "set_proc"    => proc { |value, _scene| $PokemonSystem.skip_level_moves = value }
#})

MenuHandlers.add(:options_menu, :debug, {
  "name"        => _INTL("Debug"),
  "order"       => 160,
  "type"        => EnumOption,
  "parameters"  => [_INTL("On"), _INTL("Off")],
  "description" => _INTL("Toggles on or off for debug."),
  "get_proc"    => proc { next $PokemonSystem.debug },
  "set_proc"    => proc { |value, _scene| $PokemonSystem.debug = value }
})


#MenuHandlers.add(:options_menu, :shiny_chance, {
#  "name"        => _INTL("Shiny Chance"),
#  "order"       => 200,
#  "type"        => SliderOption,
#  "parameters"  => [1, 65536, 1000],    #[minimum_value, maximum_value, interval]
#  "description" => _INTL("Odds that a wild Shiny Pokémon will appear."),
#  "get_proc"    => proc { next $PokemonSystem.shiny_chance },
#  "set_proc"    => proc { |value, scene|
#    next if $PokemonSystem.shiny_chance == value
#    $PokemonSystem.shiny_chance = value
#  }
#})

#MenuHandlers.add(:options_menu, :exptrainerboost, {
#  "name"        => _INTL("Trainer EXP Boosts"),
#  "order"       => 170,
#  "type"        => SliderOption,
#  "parameters"  => [0, 5000, 50],    #[minimum_value, maximum_value, interval]
#  "description" => _INTL("Percentages of EXP gained from trainer battles. (Default: 50%)"),
#  "get_proc"    => proc { next $PokemonSystem.exptrainerboost },
#  "set_proc"    => proc { |value, scene|
#    next if $PokemonSystem.exptrainerboost == value
#    $PokemonSystem.exptrainerboost = value
#  }
#})

#MenuHandlers.add(:options_menu, :expwildboost, {
#  "name"        => _INTL("Wild EXP Boosts"),
#  "order"       => 180,
#  "type"        => SliderOption,
#  "parameters"  => [0, 5000, 50],    #[minimum_value, maximum_value, interval]
#  "description" => _INTL("Percentages of EXP gained from wild Pokémon battles. (Default: 50%)"),
#  "get_proc"    => proc { next $PokemonSystem.expwildboost },
#  "set_proc"    => proc { |value, scene|
#    next if $PokemonSystem.expwildboost == value
#    $PokemonSystem.expwildboost = value
#  }
#})