#===============================================================================
# Perfect Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:PERFECTBALL, proc { |ball, catchRate, battle, battler|
 catchRate /= 2
  next catchRate
})

Battle::PokeBallEffects::OnCatch.add(:PERFECTBALL, proc { |ball, battle, pkmn|
  pkmn.heal
  pkmn.iv[:HP] = 31
  pkmn.iv[:ATTACK] = 31
  pkmn.iv[:DEFENSE] = 31
  pkmn.iv[:SPECIAL_ATTACK] = 31
  pkmn.iv[:SPECIAL_DEFENSE] = 31
  pkmn.iv[:SPEED] = 31
  pkmn.ability_index = 2
  pkmn.calc_stats
})

#===============================================================================
# Transgender Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:TRANSGENDERBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 2
  next catchRate
})

Battle::PokeBallEffects::OnCatch.add(:TRANSGENDERBALL, proc { |ball, battle, pkmn|
if pkmn.gender == 0
  pkmn.makeFemale
elsif  pkmn.gender == 1
  pkmn.makeMale
end
})


#===============================================================================
# Purity Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:PURITYBALL, proc { |ball, catchRate, battle, battler|
  catchRate *= 5 if battler.status ==0
  next catchRate
})

#===============================================================================
# Aliment Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:ALIMENTBALL, proc { |ball, catchRate, battle, battler|
  catchRate *= 5 if battler.status !=0
  next catchRate
})

#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:LEGENDBALL, proc { |ball, catchRate, battle, battler|
  if battler.pokemon.species_data.has_flag?("Legendary") || battler.pokemon.species_data.has_flag?("Mythical")
    catchRate *= 8
  else
    catchRate /= 10
  end
  next catchRate
})

#===============================================================================
# Luster Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:LUSTERBALL, proc { |ball, catchRate, battle, battler|
 catchRate /=2
  next catchRate
})


Battle::PokeBallEffects::OnCatch.add(:LUSTERBALL, proc { |ball, battle, pkmn|
  pkmn.shiny = true
  pkmn.calc_stats
})

#===============================================================================
# Sparkle Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:SPARKLEBALL, proc { |ball, catchRate, battle, battler|
 catchRate /= 2
  next catchRate
})


Battle::PokeBallEffects::OnCatch.add(:SPARKLEBALL, proc { |ball, battle, pkmn|
  pkmn.sparkle = true
  pkmn.calc_stats
})

#===============================================================================
# Taunt Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:TAUNTBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:TAUNTBALL, proc { |ball, battle, battler|
  unless battler.effects[PBEffects::Substitute] > 0 || battler.effects[PBEffects::Taunt] > 0 || battler.hasActiveAbility?(:MIRACLEGUARD) || battler.hasActiveAbility?(:OBLIVIOUS) || battler.hasActiveAbility?(:MIRACLEGUARD)
    battler.effects[PBEffects::Taunt] = 5
    battle.pbDisplay(_INTL("{1} fell for the taunt!", battler.pbThis))
    battler.pbItemStatusCureCheck
  end
})

#===============================================================================
# Torment Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:TORMENTBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:TORMENTBALL, proc { |ball, battle, battler|
  unless battler.effects[PBEffects::Substitute] > 0 || battler.effects[PBEffects::Torment] || battler.hasActiveAbility?(:MIRACLEGUARD) || battler.hasActiveAbility?(:OBLIVIOUS) || battler.hasActiveAbility?(:MIRACLEGUARD)
    battler.effects[PBEffects::Torment] = true
    battle.pbDisplay(_INTL("{1} was subjected to torment!", battler.pbThis))
    battler.pbItemStatusCureCheck
  end
})


#===============================================================================
# Neither Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:NEITHERBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:NEITHERBALL, proc { |ball, battle, battler|
  battler.pbReduceHP(battler.totalhp / 6, false)
  battle.pbDisplay(_INTL("{1} was hurt!", battler.pbThis))
})

#===============================================================================
# Lock Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:LOCKBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:LOCKBALL, proc { |ball, battle, battler|
  unless battler.effects[PBEffects::Substitute] > 0 || battler.effects[PBEffects::MeanLook] >= 0 || (Settings::MORE_TYPE_EFFECTS && battler.pbHasType?(:GHOST))
    battler.effects[PBEffects::MeanLook] = 999
    battle.pbDisplay(_INTL("{1} can no longer escape!", battler.pbThis))
    battler.pbItemStatusCureCheck
  end
})

#===============================================================================
# Punish Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:PUNISHBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:PUNISHBALL, proc { |ball, battle, battler|
    unless battler.effects[PBEffects::Disable] > 0 || !battler.lastRegularMoveUsed || battler.hasActiveAbility?(:MIRACLEGUARD)
      battler.effects[PBEffects::Disable]     = 5
      battler.effects[PBEffects::DisableMove] = battler.lastRegularMoveUsed
      battle.pbDisplay(_INTL("{1}'s {2} was disabled!", battler.pbThis,
                              GameData::Move.get(battler.lastRegularMoveUsed).name))
      battler.pbItemStatusCureCheck
    end
})

#===============================================================================
# Ensure Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:ENSUREBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:ENSUREBALL, proc { |ball, battle, battler|
    unless battler.effects[PBEffects::Disable] > 0 || !battler.lastRegularMoveUsed || battler.hasActiveAbility?(:MIRACLEGUARD)
    battler.effects[PBEffects::Encore]     = 5
    battler.effects[PBEffects::EncoreMove] = battler.lastRegularMoveUsed
    battle.pbDisplay(_INTL("{1} received an encore!", battler.pbThis))
    battler.pbItemStatusCureCheck
    end
})

#===============================================================================
# Insult Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:INSULTBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:INSULTBALL, proc { |ball, battle, battler|
    unless !battler.lastRegularMoveUsed || battler.hasActiveAbility?(:MIRACLEGUARD)
    last_move = battler.pbGetMoveWithID(battler.lastRegularMoveUsed)
    battler.pbSetPP(last_move, 0)
    battle.pbDisplay(_INTL("{1}'s {2} lost all of its PP by an Insult Ball!",
                            battler.pbThis(true), last_move.name))
    end
})

#===============================================================================
# Truant Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:TRUANT, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:TRUANTBALL, proc { |ball, battle, battler|
    unless battler.unstoppableAbility?
    battle.pbShowAbilitySplash(battler, true, false)
    oldAbil = battler.ability
    battler.ability = :TRUANT
    battle.pbReplaceAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} acquired {2}!", battler.pbThis, battler.abilityName))
    battle.pbHideAbilitySplash(battler)
    battler.pbOnLosingAbility(oldAbil)
    battler.pbTriggerAbilityOnGainingIt
    end
})

#===============================================================================
# Normalized Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:NOMRALIZEDBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:NOMRALIZEDBALL, proc { |ball, battle, battler|
    unless !battler.canChangeType? || !GameData::Type.exists?(:NORMAL) ||
       !battler.pbHasOtherType?(:NORMAL) || battler.hasActiveAbility?(:MIRACLEGUARD) ||
	   battler.hasActiveAbility?(:MULTITYPE)|| battler.hasActiveAbility?(:RKSSYSTEM)
    battler.pbChangeTypes(:NORMAL)
    #battler.pokemon.types  = [:NORMAL]
    typeName = GameData::Type.get(:NORMAL).name
    battle.pbDisplay(_INTL("{1}'s type changed to {2}!", battler.pbThis, typeName))
    end
})

#===============================================================================
# Spark Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:SPARKBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:SPARKBALL, proc { |ball, battle, battler|
  unless battler.effects[PBEffects::Substitute] > 0 || battler.pbOwnSide.effects[PBEffects::Safeguard] > 0 || battler.hasActiveAbility?(:LIMBER) || battler.hasActiveAbility?(:MIRACLEGUARD) || (Settings::MORE_TYPE_EFFECTS && battler.pbHasType?(:ELECTRIC))
    battler.status = :PARALYSIS
    battle.pbDisplay(_INTL("{1} is paralyzed! It may be unable to move!", battler.pbThis))
    battler.pbItemStatusCureCheck
  end
})

#===============================================================================
# Toxic Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:TOXICBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:TOXICBALL, proc { |ball, battle, battler|
  unless battler.effects[PBEffects::Substitute] > 0 || battler.pbOwnSide.effects[PBEffects::Safeguard] > 0 || battler.hasActiveAbility?(:IMMUNITY) || battler.hasActiveAbility?(:PASTELVEIL) || battler.hasActiveAbility?(:MIRACLEGUARD) || battler.pbHasType?(:STEEL) || battler.pbHasType?(:POISON)
    battler.status = :POISON
    battle.pbDisplay(_INTL("{1} was poisoned!", battler.pbThis))
    battler.pbItemStatusCureCheck
  end
})

#===============================================================================
# Flare Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:FLAREBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:FLAREBALL, proc { |ball, battle, battler|
  unless battler.effects[PBEffects::Substitute] > 0 || battler.pbOwnSide.effects[PBEffects::Safeguard] > 0 || battler.hasActiveAbility?(:WATERVEIL) || battler.hasActiveAbility?(:MIRACLEGUARD) || battler.hasActiveAbility?(:WATERBUBBLE) || battler.pbHasType?(:FIRE)
    battler.status = :BURN
    battle.pbDisplay(_INTL("{1} was burned!", battler.pbThis))
    battler.pbItemStatusCureCheck
  end
})

#===============================================================================
# Frosty Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:FROSTYBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:FROSTYBALL, proc { |ball, battle, battler|
  unless battler.effects[PBEffects::Substitute] > 0 || battler.pbOwnSide.effects[PBEffects::Safeguard] > 0 || battler.hasActiveAbility?(:MAGMAARMOR) || battler.hasActiveAbility?(:MIRACLEGUARD) || battler.pbHasType?(:ICE)
    battler.status = :FROZEN
    battle.pbDisplay(_INTL("{1} was frozen!", battler.pbThis))
    battler.pbItemStatusCureCheck
  end
})

#===============================================================================
# Lull Ball
#===============================================================================
Battle::PokeBallEffects::ModifyCatchRate.add(:LULLBALL, proc { |ball, catchRate, battle, battler|
 catchRate * 1.5
  next catchRate
})

Battle::PokeBallEffects::OnFailCatch.add(:LULLBALL, proc { |ball, battle, battler|
  unless battler.effects[PBEffects::Substitute] > 0 || battler.pbOwnSide.effects[PBEffects::Safeguard] > 0 || battler.hasActiveAbility?(:INSOMNIA) || battler.hasActiveAbility?(:SWEETVEIL) || battler.hasActiveAbility?(:VITALSPIRIT) || battler.hasActiveAbility?(:MIRACLEGUARD)
    battler.status = :SLEEP
    battle.pbDisplay(_INTL("{1} fell asleep!", battler.pbThis))
    battler.pbItemStatusCureCheck
  end
})

#===============================================================================
#===============================================================================
MenuHandlers.add(:debug_menu, :give_fun_party, {
  "name"        => _INTL("Give fun party"),
  "parent"      => :pokemon_menu,
  "description" => _INTL("Give yourself 6 fun Pokémon. They overwrite the current party."),
  "effect"      => proc {
    party = []
    species = [:SERVINE, :TORRACAT, :BRIONNE, :PIKACHU, :EEVEE, :MEOWTH]
    species.each { |id| party.push(id) if GameData::Species.exists?(id) }
    $player.party.clear
    # Generate Pokémon of each species at level 25
    party.each do |spec|
      pkmn = Pokemon.new(spec,25)
      $player.party.push(pkmn)
      $player.pokedex.register(pkmn)
      $player.pokedex.set_owned(spec)
      case spec
      when :SERVINE
        pkmn.learn_move(:LEAFSTORM)
      when :TORRACAT
        pkmn.learn_move(:FLAMECHARGE)
      when :BRIONNE
        pkmn.learn_move(:SPARKLINGARIA)
      when :PIKACHU
        pkmn.learn_move(:VOLTTACKLE)
      when :EEVEE
        pkmn.learn_move(:COVET)
      when :MEOWTH
        pkmn.learn_move(:PAYDAY)
      end
      pkmn.record_first_moves
    end
    pbMessage(_INTL("Filled party with fun Pokémon."))
  }
})