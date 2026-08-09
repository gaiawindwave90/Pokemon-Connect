#===============================================================================
# Mae's Customs!
#===============================================================================
MenuHandlers.add(:pokemon_debug_menu, :maes_custom, {
  "name"   => _INTL("Mae's Customs"),
  "parent" => :main
})
#===============================================================================================================================================================
#===============================================================================================================================================================
#===============================================================================

#===============================================================================
MenuHandlers.add(:pokemon_debug_menu, :change_types, {
  "name"   => _INTL("Set custom types"),
  "parent" => :maes_custom,
  "effect" => proc { |pkmn, pkmnid, heldpoke, settingUpBattle, screen|
      cmd = 0
      loop do
      msg = _INTL("{1}'s types: {2}.", pkmn.name, pkmn.types)
        cmd = screen.pbShowCommands(msg,
                                    [_INTL("Set types"),
                                     _INTL("Reset")], cmd)
        break if cmd < 0
        case cmd
        when 0   # Set Types
            newType1=pbChooseTypeList(pkmn.types[0])
               if newType1!=nil
              pkmn.types = [newType1]
            end
            newType2=pbChooseTypeList(pkmn.types[1])
               if newType2!=nil
              pkmn.types = [newType1, newType2]
            end
		     screen.pbDisplay(_INTL("{1}'s types are changed.", pkmn.name))
              screen.pbRefreshSingle(pkmnid)
        when 1   # Reset
          pkmn.types = nil
          screen.pbDisplay(_INTL("{1}'s types are set to default.", pkmn.name))
        end
        $player.pokedex.register(pkmn) if !settingUpBattle && !pkmn.egg?
        screen.pbRefreshSingle(pkmnid)
      end
    next false
  }
})
#===============================================================================
MenuHandlers.add(:pokemon_debug_menu, :change_hidden_power, {
  "name"   => _INTL("Edit Mystery Power"),
  "parent" => :maes_custom,
  "effect" => proc { |pkmn, pkmnid, heldpoke, settingUpBattle, screen|
      cmd = 0
      loop do
      typename = GameData::Type.get(pkmn.hiddenPowerType).name
      msg = _INTL("Set Attributes")
        cmd = screen.pbShowCommands(msg,
                                    [_INTL("Set Mystery Power type"),
                                     _INTL("Set Mystery Power BP"),
                                     _INTL("Set Mystery Power accuracy"),
                                     _INTL("Set Mystery Power category"),
                                     _INTL("Reset")], cmd)
        break if cmd < 0
        case cmd
        when 0   # Set Types
            newType1=pbChooseTypeList(pkmn.hiddenPowerType)
               if newType1!=nil
              pkmn.hiddenPowerType = newType1
              pkmn.calc_stats
            end
  		     screen.pbDisplay(_INTL("{1}'s Mystery Power type is changed.", pkmn.name))
             screen.pbRefreshSingle(pkmnid)

        when 1   # Randomize Base Power
              params = ChooseNumberParams.new
              params.setRange(0, 145)
              params.setDefaultValue(pkmn.hiddenPowerBase)
              h = pbMessageChooseNumber(
                _INTL("Set the Base Power number (max. 145)."), params
              ) { screen.pbUpdate }
             pkmn.hiddenPowerBase = h
             pkmn.calc_stats
             screen.pbRefreshSingle(pkmnid)

        when 2   # Randomize accuracy
              params = ChooseNumberParams.new
              params.setRange(0, 100)
              params.setDefaultValue(pkmn.hiddenPowerAccuracy)
              h = pbMessageChooseNumber(
                _INTL("Set the Accuracy number (max. 100)."), params
              ) { screen.pbUpdate }
             pkmn.hiddenPowerAccuracy = h
             pkmn.calc_stats
             screen.pbRefreshSingle(pkmnid)

        when 3   # Randomize Category
              params = ChooseNumberParams.new
              params.setRange(0, 1)
              params.setDefaultValue(pkmn.hiddenPowerCategory)
              h = pbMessageChooseNumber(
                _INTL("Set the Category number (max. 1)."), params
              ) { screen.pbUpdate }
             pkmn.hiddenPowerCategory = h
             pkmn.calc_stats
             screen.pbRefreshSingle(pkmnid)

        when 4   # Reset
          pkmn.hiddenPowerType = :NORMAL
          pkmn.hiddenPowerBase = 80
          pkmn.hiddenPowerAccuracy = 100
          pkmn.hiddenPowerCategory = 1
          screen.pbDisplay(_INTL("{1}'s Mystery Power attributes are set to default.", pkmn.name))
        end
        $player.pokedex.register(pkmn) if !settingUpBattle && !pkmn.egg?
        screen.pbRefreshSingle(pkmnid)
      end
    next false
  }
})
#===============================================================================
def pbChooseEggGroupList(default = nil)
  return pbChooseFromGameDataList(:EggGroup, default)
end
#===============================================================================
MenuHandlers.add(:pokemon_debug_menu, :change_egg_groups, {
  "name"   => _INTL("Set breeding groups"),
  "parent" => :maes_custom,
  "effect" => proc { |pkmn, pkmnid, heldpoke, settingUpBattle, screen|
      cmd = 0
      loop do
      msg = _INTL("{1}'s breeding type: {2}.", pkmn.name, pkmn.egg_groups)
        cmd = screen.pbShowCommands(msg,
                                    [_INTL("Set breeding groups"),
                                     _INTL("Reset")], cmd)
        break if cmd < 0
        case cmd
        when 0   # Set Groups
            newType1=pbChooseEggGroupList(pkmn.egg_groups[0])
               if newType1!=nil
              pkmn.egg_groups = [newType1]
            end
            newType2=pbChooseEggGroupList(pkmn.egg_groups[1])
               if newType2!=nil
              pkmn.egg_groups = [newType1, newType2]
            end
		     screen.pbDisplay(_INTL("{1}'s breeding group is changed.", pkmn.name))
              screen.pbRefreshSingle(pkmnid)
        when 1   # Reset
          pkmn.egg_groups = nil
          screen.pbDisplay(_INTL("{1}'s breeding group is set to default.", pkmn.name))
        end
        $player.pokedex.register(pkmn) if !settingUpBattle && !pkmn.egg?
        screen.pbRefreshSingle(pkmnid)
      end
    next false
  }
})
#===============================================================================
#===============================================================================
MenuHandlers.add(:pokemon_debug_menu, :glitterness, {
  "name"   => _INTL("Change glitter animation"),
  "parent" => :maes_custom,
  "effect" => proc { |pkmn, pkmnid, heldpoke, settingUpBattle, screen|
      cmd = 0
      loop do
      msg = _INTL("Set {1}'s glitter animation.", pkmn.name)
        cmd = screen.pbShowCommands(msg,
                                    [_INTL("On"),
                                     _INTL("Off")], cmd)
        break if cmd < 0
        case cmd
        when 0   # Set On
              pkmn.sparkle = true
		     screen.pbDisplay(_INTL("{1}'s glitter animation is on.", pkmn.name))
              screen.pbRefreshSingle(pkmnid)
        when 1   # Reset
          pkmn.sparkle = false
          screen.pbDisplay(_INTL("{1}'s glitter animation is off.", pkmn.name))
        end
        $player.pokedex.register(pkmn) if !settingUpBattle && !pkmn.egg?
        screen.pbRefreshSingle(pkmnid)
      end
    next false
  }
})
#===============================================================================
#===============================================================================
MenuHandlers.add(:pokemon_debug_menu, :print_atrributes, {
  "name"   => _INTL("Print Attributes!"),
  "parent" => :maes_custom,
  "effect" => proc { |pkmn, pkmnid, heldpoke, settingUpBattle, screen|
    pkmn.print_all_attributes
  }
})
#===============================================================================================================================================================
#===============================================================================================================================================================
#===============================================================================================================================================================
#===============================================================================================================================================================
#===============================================================================================================================================================