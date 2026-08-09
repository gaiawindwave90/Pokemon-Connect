#===============================================================================
ItemHandlers::UseOnPokemon.add(:MEAT, proc { |item, qty, pkmn, scene|
  next pbHPItem(pkmn, 65, scene)
})

ItemHandlers::UseOnPokemon.add(:BIGMEAT, proc { |item, qty, pkmn, scene|
  next pbHPItem(pkmn, 135, scene)
})

ItemHandlers::CanUseInBattle.copy(:POTION,
                                  :SUPERPOTION, :HYPERPOTION, :MAXPOTION,
                                  :BERRYJUICE, :SWEETHEART, :FRESHWATER, :SODAPOP,
                                  :LEMONADE, :MOOMOOMILK, :ORANBERRY, :SITRUSBERRY,
                                  :ENERGYPOWDER, :ENERGYROOT, :MEAT, :BIGMEAT)
								  
ItemHandlers::BattleUseOnPokemon.add(:MEAT, proc { |item, pokemon, battler, choices, scene|
  pbBattleHPItem(pokemon, battler, 65, scene)
})

ItemHandlers::BattleUseOnPokemon.add(:BIGMEAT, proc { |item, pokemon, battler, choices, scene|
  pbBattleHPItem(pokemon, battler, 135, scene)
})


#===============================================================================
#===============================================================================
ItemHandlers::CanUseInBattle.addIf(:poke_balls,
  proc { |item| GameData::Item.get(item).is_poke_ball? },
  proc { |item, pokemon, battler, move, firstAction, battle, scene, showMessages|
    if battle.pbPlayer.party_full? && $PokemonStorage.full?
      scene.pbDisplay(_INTL("There is no room left in the PC!")) if showMessages
      next false
    end
    if battle.disablePokeBalls
      scene.pbDisplay(_INTL("You can't throw a Poké Ball!")) if showMessages
      next false
    end
    if $player.party.none? { |pkmn| (pkmn.level + 3) >= pokemon.level  }
      scene.pbDisplay(_INTL("Your opponent is too strong to be captured!")) if showMessages
      next false
    end
    # NOTE: Using a Poké Ball consumes all your actions for the round. The code
    #       below is one half of making this happen; the other half is in def
    #       pbItemUsesAllActions?.
    if !firstAction
      scene.pbDisplay(_INTL("It's impossible to aim without being focused!")) if showMessages
      next false
    end
    if battler.semiInvulnerable?
      scene.pbDisplay(_INTL("It's no good! It's impossible to aim at a Pokémon that's not in sight!")) if showMessages
      next false
    end
    # NOTE: The code below stops you from throwing a Poké Ball if there is more
    #       than one unfainted opposing Pokémon. (Snag Balls can be thrown in
    #       this case, but only in trainer battles, and the trainer will deflect
    #       them if they are trying to catch a non-Shadow Pokémon.)
    if battle.pbOpposingBattlerCount > 1 && !(GameData::Item.get(item).is_snag_ball? && battle.trainerBattle?)
      if battle.pbOpposingBattlerCount == 2
        scene.pbDisplay(_INTL("It's no good! It's impossible to aim when there are two Pokémon!")) if showMessages
      elsif showMessages
        scene.pbDisplay(_INTL("It's no good! It's impossible to aim when there is more than one Pokémon!"))
      end
      next false
    end
    next true
  }
)
#===============================================================================
#===============================================================================
# OnMissingTarget handlers
#===============================================================================

Battle::ItemEffects::OnMissingTarget.add(:BLUNDERPOLICY,
  proc { |item, user, target, move, hit_num, battle|
    next if hit_num > 0 || target.damageState.invulnerable
    next if ["OHKO", "OHKOIce", "OHKOHitsUndergroundTarget", "OHKODark"].include?(move.function_code)
    next if !user.pbCanRaiseStatStage?(:SPEED, user)
    battle.pbCommonAnimation("UseItem", user)
    user.pbRaiseStatStageByCause(:SPEED, 3, user, user.itemName)
    battle.pbDisplay(_INTL("The {1} was used up...", user.itemName))
    user.pbHeldItemTriggered(item)
  }
)


#===============================================================================
# UseInBattle handlers
# For items used directly or on an opposing battler
#===============================================================================
class Battle::Battler
  def pbCureEffects
    @effects[PBEffects::Taunt] = 0
    @effects[PBEffects::LeechSeed] = 0
    @effects[PBEffects::Attract] = 0
    @effects[PBEffects::ThroatChop] = 0
    @effects[PBEffects::Encore] = 0
    @effects[PBEffects::HealBlock] = 0
    @effects[PBEffects::GastroAcid] = false
    @effects[PBEffects::Nightmare] = false
    @effects[PBEffects::Curse] = false
    @effects[PBEffects::Torment] = false
    @effects[PBEffects::Disable] = 0
    @effects[PBEffects::Encore] = 0
    @effects[PBEffects::EncoreMove] = nil
    @effects[PBEffects::SmackDown] = false
    @effects[PBEffects::SlowStart] = 0
    @effects[PBEffects::Embargo] = 0
    @effects[PBEffects::Truant] = false
  end
end

#===============================================================================
# Reset Box
#===============================================================================
ItemHandlers::UseOnPokemonMaximum.copy(:FRESHSTARTMOCHI, :RESETBOX)
ItemHandlers::UseOnPokemon.copy(:FRESHSTARTMOCHI, :RESETBOX)

#===============================================================================
# EV-Lowering Discs
#===============================================================================
#HP
ItemHandlers::UseOnPokemonMaximum.copy(:POMEGBERRY, :PURPLEDISC)
ItemHandlers::UseOnPokemon.copy(:POMEGBERRY, :PURPLEDISC)

#Attack
ItemHandlers::UseOnPokemonMaximum.copy(:KELPSYBERRY, :REDDISC)
ItemHandlers::UseOnPokemon.copy(:KELPSYBERRY, :REDDISC)

#Defense
ItemHandlers::UseOnPokemonMaximum.copy(:QUALOTBERRY, :YELLOWDISC)
ItemHandlers::UseOnPokemon.copy(:QUALOTBERRY, :YELLOWDISC)

#Speed
ItemHandlers::UseOnPokemonMaximum.copy(:TAMATOBERRY, :PINKDISC)
ItemHandlers::UseOnPokemon.copy(:TAMATOBERRY, :PINKDISC)

#Special Attack
ItemHandlers::UseOnPokemonMaximum.copy(:HONDEWBERRY, :BLUEDISC)
ItemHandlers::UseOnPokemon.copy(:HONDEWBERRY, :BLUEDISC)

#Special Defense
ItemHandlers::UseOnPokemonMaximum.copy(:GREPABERRY, :GREENDISC)
ItemHandlers::UseOnPokemon.copy(:GREPABERRY, :GREENDISC)


#===============================================================================
# CanUseInBattle handlers
#===============================================================================
ItemHandlers::CanUseInBattle.add(:SAFESPEC, proc { |item, pokemon, battler, move, firstAction, battle, scene, showMessages|
  if !battler || battler.pbOwnSide.effects[PBEffects::Safeguard] > 0
    scene.pbDisplay(_INTL("It won't have any effect.")) if showMessages
    next false
  end
  next true
})

#===============================================================================
# UseInBattle handlers
# For items used directly or on an opposing battler
#===============================================================================
ItemHandlers::UseInBattle.add(:SAFESPEC, proc { |item, battler, battle|
  battler.pbOwnSide.effects[PBEffects::Safeguard] = 5
  battle.pbDisplay(_INTL("{1} became cloaked in a mystical veil!", battler.pbTeam))
  battler.pokemon.changeHappiness("battleitem")
})


#===============================================================================
#===============================================================================
#===============================================================================
#===============================================================================
# CanUseInBattle handlers
#===============================================================================
ItemHandlers::CanUseInBattle.add(:BLACKSPEC, proc { |item, pokemon, battler, move, firstAction, battle, scene, showMessages|
  if !battler || !battler.hasLoweredStatStages?
    scene.pbDisplay(_INTL("It won't have any effect.")) if showMessages
    next false
  end
  next true
})

#===============================================================================
# UseInBattle handlers
# For items used directly or on an opposing battler
#===============================================================================
ItemHandlers::UseInBattle.add(:BLACKSPEC, proc { |item, battler, battle|
      if battler.hasLoweredStatStages?
        battler.statsRaisedThisRound = true
        GameData::Stat.each_battle { |s| battler.stages[s.id] = 0 if battler.stages[s.id] < 0 }
        PBDebug.log("     'battlerStats': #{battler.name} (#{battler.index})'s stat stages returning to normal")
        battle.pbDisplay(_INTL("{1}'s stats returned to normal!", battler.pbThis))
      end
  battler.pokemon.changeHappiness("battleitem")
})

#===============================================================================
# Mental Herb
#===============================================================================
Battle::ItemEffects::StatusCure.add(:MENTALHERB,
  proc { |item, battler, battle, forced|
    next false if battler.effects[PBEffects::Attract] == -1 &&
                  battler.effects[PBEffects::Taunt] == 0 &&
                  battler.effects[PBEffects::Encore] == 0 &&
                  !battler.effects[PBEffects::Torment] &&
                  battler.effects[PBEffects::Disable] == 0 &&
                  battler.effects[PBEffects::Disorient] == 0 &&
                  battler.effects[PBEffects::HealBlock] == 0
    itemName = GameData::Item.get(item).name
    PBDebug.log("[Item triggered] #{battler.pbThis}'s #{itemName}")
    battle.pbCommonAnimation("UseItem", battler) if !forced
    if battler.effects[PBEffects::Attract] >= 0
      if forced
        battle.pbDisplay(_INTL("{1} got over its infatuation.", battler.pbThis))
      else
        battle.pbDisplay(_INTL("{1} cured its infatuation status using its {2}!",
           battler.pbThis, itemName))
      end
      battler.pbCureAttract
    end
    if battler.effects[PBEffects::Disorient] >= 0
      if forced
        battle.pbDisplay(_INTL("{1} snapped out of disorientation!", battler.pbThis))
      else
        battle.pbDisplay(_INTL("{1} cured its disorientation status using its {2}!",
           battler.pbThis, itemName))
      end
      battler.pbCureDisorient
    end
    battle.pbDisplay(_INTL("{1}'s taunt wore off!", battler.pbThis)) if battler.effects[PBEffects::Taunt] > 0
    battler.effects[PBEffects::Taunt] = 0
    battle.pbDisplay(_INTL("{1}'s encore ended!", battler.pbThis)) if battler.effects[PBEffects::Encore] > 0
    battler.effects[PBEffects::Encore]     = 0
    battler.effects[PBEffects::EncoreMove] = nil
    battle.pbDisplay(_INTL("{1}'s torment wore off!", battler.pbThis)) if battler.effects[PBEffects::Torment]
    battler.effects[PBEffects::Torment] = false
    battle.pbDisplay(_INTL("{1} is no longer disabled!", battler.pbThis)) if battler.effects[PBEffects::Disable] > 0
    battler.effects[PBEffects::Disable] = 0
    battle.pbDisplay(_INTL("{1}'s Heal Block wore off!", battler.pbThis)) if battler.effects[PBEffects::HealBlock] > 0
    battler.effects[PBEffects::HealBlock] = 0
    next true
  }
)


ItemHandlers::CanUseInBattle.add(:GREENFLUTE, proc { |item, pokemon, battler, move, firstAction, battle, scene, showMessages|
  if !battler || battler.effects[PBEffects::Disorient] < 0 ||
     battler.hasActiveAbility?(:SOUNDPROOF)
    scene.pbDisplay(_INTL("It won't have any effect.")) if showMessages
    next false
  end
  next true
})

ItemHandlers::BattleUseOnBattler.add(:GREENFLUTE, proc { |item, battler, scene|
  battler.pbCureDisorient
  scene.pbDisplay(_INTL("{1} snapped out of disorientation!", battler.pbThis))
})

#===============================================================================
ItemHandlers::CanUseInBattle.add(:MAXMUSHROOMS, proc { |item, pokemon, battler, move, firstAction, battle, scene, showMessages|
  if !pbBattleItemCanRaiseStat?(:ATTACK, battler, scene, false) &&
     !pbBattleItemCanRaiseStat?(:DEFENSE, battler, scene, false) &&
     !pbBattleItemCanRaiseStat?(:SPECIAL_ATTACK, battler, scene, false) &&
     !pbBattleItemCanRaiseStat?(:SPECIAL_DEFENSE, battler, scene, false) &&
     !pbBattleItemCanRaiseStat?(:SPEED, battler, scene, false)
    scene.pbDisplay(_INTL("It won't have any effect.")) if showMessages
    next false
  end
  next true
})

ItemHandlers::CanUseInBattle.copy(:MAXMUSHROOMS, :XALL)
#===============================================================================
ItemHandlers::BattleUseOnBattler.add(:XALL, proc { |item, battler, scene|
  show_anim = true
  GameData::Stat.each_main_battle do |stat|
    next if !battler.pbCanRaiseStatStage?(stat.id, battler)
    battler.pbRaiseStatStage(stat.id, 6, battler, show_anim)
    show_anim = false
  end
  battler.pokemon.changeHappiness("battleitem")
})
#===============================================================================
ItemHandlers::UseOnPokemon.add(:EXPCANDYXXL, proc { |item, qty, pkmn, scene|
  next pbGainExpFromExpCandy(pkmn, 80_000, qty, scene)
})
#===============================================================================
ItemHandlers::UseOnPokemon.add(:EXPCANDYMAX, proc { |item, qty, pkmn, scene|
  next pbGainExpFromExpCandy(pkmn, 500_000, qty, scene)
})
#===============================================================================
ItemHandlers::UseOnPokemon.add(:EXPCANDYXXS, proc { |item, qty, pkmn, scene|
  next pbGainExpFromExpCandy(pkmn, 5, qty, scene)
})
#===============================================================================
ItemHandlers::UseOnPokemonMaximum.add(:RARECANDY, proc { |item, pkmn|
  next GameData::GrowthRate.max_level - pkmn.level
})
ItemHandlers::UseOnPokemonMaximum.copy(:RARECANDY, :SUPERCANDY, :WONDERCANDY)
#===============================================================================
ItemHandlers::UseOnPokemon.add(:SUPERCANDY, proc { |item, qty, pkmn, scene|
  if pkmn.shadowPokemon?
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
  if pkmn.level >= GameData::GrowthRate.max_level
    new_species = pkmn.check_evolution_on_level_up
    if !Settings::RARE_CANDY_USABLE_AT_MAX_LEVEL || !new_species
      scene.pbDisplay(_INTL("It won't have any effect."))
      next false
    end
    # Check for evolution
    pbFadeOutInWithMusic do
      evo = PokemonEvolutionScene.new
      evo.pbStartScreen(pkmn, new_species)
      evo.pbEvolution
      evo.pbEndScreen
      scene.pbRefresh if scene.is_a?(PokemonPartyScreen)
    end
    next true
  end
  # Level up
  pbChangeLevel(pkmn, pkmn.level + (5 * qty), scene)
  scene.pbHardRefresh
  next true
})
#===============================================================================
ItemHandlers::UseOnPokemon.add(:WONDERCANDY, proc { |item, qty, pkmn, scene|
  if pkmn.shadowPokemon?
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
  if pkmn.level >= GameData::GrowthRate.max_level
    new_species = pkmn.check_evolution_on_level_up
    if !Settings::RARE_CANDY_USABLE_AT_MAX_LEVEL || !new_species
      scene.pbDisplay(_INTL("It won't have any effect."))
      next false
    end
    # Check for evolution
    pbFadeOutInWithMusic do
      evo = PokemonEvolutionScene.new
      evo.pbStartScreen(pkmn, new_species)
      evo.pbEvolution
      evo.pbEndScreen
      scene.pbRefresh if scene.is_a?(PokemonPartyScreen)
    end
    next true
  end
  # Level up
  pbChangeLevel(pkmn, pkmn.level + (10 * qty), scene)
  scene.pbHardRefresh
  next true
})


#===============================================================================
#===============================================================================
# Change Shininess
#===============================================================================
ItemHandlers::UseOnPokemon.add(:COLORCAPSULE, proc { |item, qty, pkmn, scene|
  next pbMakeShiny(pkmn, scene)
})

  def shiny?
    return pkmn.shiny = true
  end

def pbMakeShiny(pkmn, scene)
  shininess = pkmn.shiny?
  if shininess
    pkmn.shiny = false
    pkmn.calc_stats
  end
  if !shininess
    pkmn.shiny = true
    pkmn.calc_stats
  end
  scene.pbRefresh
  scene.pbDisplay(_INTL("{1} changed colors!", pkmn.name))
  return true
end

=begin
###-------------------------------------------------------------------------------
###-------------------------------------------------------------------------------
ItemHandlers::UseText.add(:ZKMACHINE, proc { |item|
  next _INTL("Change Natures")
})

ItemHandlers::UseInField.add(:ZKMACHINE, proc { |item|
pbChangeNature
  next true
})
###-------------------------------------------------------------------------------
ItemHandlers::UseText.add(:ZKMACHINE2, proc { |item|
  next _INTL("Change Abilities")
})

ItemHandlers::UseInField.add(:ZKMACHINE2, proc { |item|
pbChangeAbilityJason
  next true
})
###-------------------------------------------------------------------------------
ItemHandlers::UseText.add(:ZKMACHINE3, proc { |item|
  next _INTL("Change Moves")
})

ItemHandlers::UseInField.add(:ZKMACHINE3, proc { |item|
pbTeachMovePokedit
  next true
})
=end

###-------------------------------------------------------------------------------
#--------Eevee changer---------
ItemHandlers::UseOnPokemon.add(:EEVEECHANGER, proc { |item, qty, pkmn, scene, valid_eevee_forms|
 
  #=====Settings====#
  # Displays evolution screen when using item
  # true = yes, false = no
  EEVEE_EVOLUTION_SCENE = true
  # Settings end

  valid_eevee_forms = [:EEVEE, :FLAREON, :VAPOREON, :JOLTEON, :LEAFEON, :GLACEON, :ESPEON, :UMBREON, :SYLVEON]

  unless valid_eevee_forms.include?(pkmn.species)
    scene.pbDisplay(_INTL("It had no effect."))
    next false
  end

  if pkmn.fainted?
    scene.pbDisplay(_INTL("This can't be used on the fainted Pokémon."))
    next false
  end
  
  # Define the evolve_with_item method
  def evolve_with_item(item, pkmn, scene, evolutions)
    old_name = pkmn.name
    selected_option = evolutions.keys.first
    target_species = evolutions[selected_option]

    if EEVEE_EVOLUTION_SCENE
      if pkmn.species != target_species
        pbFadeOutInWithMusic {
          evo = PokemonEvolutionScene.new
          evo.pbStartScreen(pkmn, target_species)
          evo.pbEvolution(false)
          evo.pbEndScreen
          if scene.is_a?(PokemonPartyScreen)
            scene.pbRefreshAnnotations(proc { |p| !p.check_evolution_on_use_item(item).nil? })
            scene.pbRefresh
          end
        }
      else
        pbMessage(_INTL("Your Pokemon is already in #{pkmn.species.capitalize} form."))
        return false
      end
    else
      evolutions.each do |source_group, _|
        if source_group.include?(pkmn.species)
          pbFadeOutIn {
            pkmn.species = target_species
            pkmn.reset_moves
            scene.pbRefresh
            pkmn.calc_stats
          }
          pbMessage(_INTL("Congratulations! Your #{old_name} changed into #{pkmn.name}!"))
          return true
        end
      end
      pbMessage(_INTL("Your Pokemon is already in #{pkmn.species.capitalize} form."))
      return false
    end
  end

  options = [
    [0, _INTL("Eevee Machine")],
    [1, _INTL("Flareon Machine")],
    [2, _INTL("Vaporeon Machine")],
    [3, _INTL("Jolteon Machine")],
    [4, _INTL("Leafeon Machine")],
    [5, _INTL("Glaceon Machine")],
    [6, _INTL("Espeon Machine")],
    [7, _INTL("Umbreon Machine")],
    [8, _INTL("Sylveon Machine")],
  ]
  choices = options.map { |_, label| label }
  command = pbMessage("Which form?", choices, -1)
  next if command == -1 # canceled
  selected_option = options[command][0]

  evolutions = case selected_option
  when 0 then { valid_eevee_forms - [:EEVEE]  => :EEVEE }
  when 1 then { valid_eevee_forms - [:FLAREON]  => :FLAREON }
  when 2 then { valid_eevee_forms - [:VAPOREON] => :VAPOREON }
  when 3 then { valid_eevee_forms - [:JOLTEON]  => :JOLTEON }
  when 4 then { valid_eevee_forms - [:LEAFEON]  => :LEAFEON }
  when 5 then { valid_eevee_forms - [:GLACEON]  => :GLACEON }
  when 6 then { valid_eevee_forms - [:ESPEON]   => :ESPEON }
  when 7 then { valid_eevee_forms - [:UMBREON] => :UMBREON }
  when 8 then { valid_eevee_forms - [:SYLVEON] => :SYLVEON }
  else
    pbMessage("Invalid option: #{selected_option}")
    next
  end

  evolve_with_item(item, pkmn, scene, evolutions)
})

####
ItemHandlers::UseOnPokemon.add(:SMEARGLEBOX, proc { |item, qty, pkmn, scene|
  if !pkmn.isSpecies?(:SMEARGLE) || pkmn.form == 0
    scene.pbDisplay(_INTL("It had no effect."))
    next false
  elsif pkmn.fainted?
    scene.pbDisplay(_INTL("This can't be used on the fainted Pokémon."))
    next false
  end
  case scene.pbShowCommands(_INTL("Select the color that {1} can change.", pkmn.name),
                            [_INTL("Red"), _INTL("Blue"), _INTL("Green"), _INTL("Pink"), _INTL("Purple"), _INTL("White"), _INTL("Black"), _INTL("Brown"),_INTL("Cancel")])
  when 0   # Red
    pkmn.setForm(8) do
      scene.pbRefresh
      scene.pbDisplay(_INTL("{1} gained a new color!", pkmn.name))
    end
    next true
  when 1   # Blue
    pkmn.setForm(2) do
      scene.pbRefresh
      scene.pbDisplay(_INTL("{1} gained a new color!", pkmn.name))
    end
    next true
  when 2   # Green
    pkmn.setForm(3) do
      scene.pbRefresh
      scene.pbDisplay(_INTL("{1} gained a new color!", pkmn.name))
    end
    next true
  when 3   # Pink
    pkmn.setForm(4) do
      scene.pbRefresh
      scene.pbDisplay(_INTL("{1} gained a new color!", pkmn.name))
    end
    next true
  when 4   # Purple
    pkmn.setForm(5) do
      scene.pbRefresh
      scene.pbDisplay(_INTL("{1} gained a new color!", pkmn.name))
    end
    next true
  when 5   # White
    pkmn.setForm(6) do
      scene.pbRefresh
      scene.pbDisplay(_INTL("{1} gained a new color!", pkmn.name))
    end
    next true
  when 6   # Black
    pkmn.setForm(7) do
      scene.pbRefresh
      scene.pbDisplay(_INTL("{1} gained a new color!", pkmn.name))
    end
    next true
  when 7   # Brown
    pkmn.setForm(1) do
      scene.pbRefresh
      scene.pbDisplay(_INTL("{1} gained a new color!", pkmn.name))
    end
    next true
  end
  next false
})


ItemHandlers::UseOnPokemon.add(:GOLDPOTION, proc { |item, qty, pkmn, scene|
  pbSEPlay("Use item in party")
    GameData::Stat.each_main { |s| pkmn.iv[s.id] = 31 }
    pkmn.level = GameData::GrowthRate.max_level
    pkmn.happiness = 255
    pkmn.calc_stats
    scene.pbRefresh
    scene.pbDisplay(_INTL("{1} became extremely strong!", pkmn.name))
    pkmn.changeHappiness("vitamin")
  next true
})


ItemHandlers::UseOnPokemon.add(:AURORASTONE, proc { |item, qty, pkmn, scene|
  next false if pkmn.egg? || pkmn.shadowPokemon?
  if pbForceEvo(pkmn)
    next true
  else
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
  })
  
ItemHandlers::UseOnPokemon.add(:DEVOLUTIONSPRAY, proc { |item, qty, pkmn, scene|
  next false if pkmn.egg? || pkmn.shadowPokemon?
  if pbForceDevo(pkmn)
    next true
  else
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
  })

ItemHandlers::UseOnPokemon.add(:AURAWING, proc { |item, qty, pkmn, scene|
  pbSEPlay("Use item in party")
    GameData::Stat.each_main { |s| pkmn.iv[s.id] = 31 }
    pkmn.calc_stats
    scene.pbRefresh
    scene.pbDisplay(_INTL("{1}'s advanced value increased.", pkmn.name))
    pkmn.changeHappiness("vitamin")
  next true
})



ItemHandlers::CanUseInBattle.add(:SILVERPOTION, proc { |item, pokemon, battler, move, firstAction, battle, scene, showMessages|
  if !pokemon.able? ||
     (pokemon.hp == pokemon.totalhp && pokemon.status == :NONE && pokemon.status == :NONE &&
     (!battler || battler.effects[PBEffects::Confusion] == 0 || battler.effects[PBEffects::Disorient] == 0))
    scene.pbDisplay(_INTL("It won't have any effect.")) if showMessages
    next false
  end
  next true
})


ItemHandlers::BattleUseOnPokemon.add(:SILVERPOTION, proc { |item, pokemon, battler, choices, scene|
  pokemon.moves.length.times do |i|
    pbBattleRestorePP(pokemon, battler, i, pokemon.moves[i].total_pp)
  end
  pokemon.heal_status
  battler&.pbCureStatus(false)
  battler&.pbCureDisorient
  battler&.pbCureAttract
  battler&.pbCureConfusion
  battler&.pbCureEffects
  name = (battler) ? battler.pbThis : pokemon.name
  if pokemon.hp < pokemon.totalhp
    pbBattleHPItem(pokemon, battler, pokemon.totalhp, scene)
  else
    scene.pbRefresh
    scene.pbDisplay(_INTL("{1} became healthy.", name))
  end
})

ItemHandlers::UseOnPokemon.add(:SILVERPOTION, proc { |item, qty, pkmn, scene|
  pprestored = 0
  if pkmn.fainted? || (pkmn.hp == pkmn.totalhp && pkmn.status == :NONE && pprestored == 0)
    scene.pbDisplay(_INTL("It won't have any effect."))
    next false
  end
  pkmn.moves.length.times do |i|
    pprestored += pbRestorePP(pkmn, i, pkmn.moves[i].total_pp - pkmn.moves[i].pp)
  end
  pbSEPlay("Use item in party")
  hpgain = pbItemRestoreHP(pkmn, pkmn.totalhp - pkmn.hp)
  pkmn.heal_status
  scene.pbRefresh
  if hpgain > 0
    scene.pbDisplay(_INTL("{1}'s HP was restored by {2} points.", pkmn.name, hpgain))
  else
    scene.pbDisplay(_INTL("{1} became healthy.", pkmn.name))
  end
  next true
})
