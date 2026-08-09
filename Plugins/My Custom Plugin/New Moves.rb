#===============================================================================
# Acts like an Ice-type. Effectiveness against Ice-types and Articuno is 2x. (Anti-Ice)
#===============================================================================
class Battle::Move::IceTypeSuperEffectiveAgainstIce < Battle::Move
  def pbBaseType(user)
    ret = :ICE
    return ret
  end

  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::SUPER_EFFECTIVE_MULTIPLIER if target.isSpecies?(:ARTICUNO) || defType == :ICE
    return super
  end
end

#===============================================================================
# Acts like an Electric-type. Effectiveness against Electric-types and Zapdos is 2x. (Anti-Thunder)
#===============================================================================
class Battle::Move::ElectricTypeSuperEffectiveAgainstElectric < Battle::Move
  def pbBaseType(user)
    ret = :ELECTRIC
    return ret
  end

  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::SUPER_EFFECTIVE_MULTIPLIER if target.isSpecies?(:ZAPDOS) || defType == :ELECTRIC
    return super
  end
end

#===============================================================================
# Acts like a Fire-type. Effectiveness against Fire-types and Moltres is 2x. (Anti-Fire)
#===============================================================================
class Battle::Move::FireTypeSuperEffectiveAgainstFire < Battle::Move
  def pbBaseType(user)
    ret = :FIRE
    return ret
  end

  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::SUPER_EFFECTIVE_MULTIPLIER if target.isSpecies?(:MOLTRES) || defType == :FIRE
    return super
  end
end

#===============================================================================
# OHKO. Accuracy increases by difference between levels of user and target.
# Lower accuracy when used by a non-Dark-type Pokémon. Doesn't affect Dark-type
# Pokémon. (Red Beam of Death)
#===============================================================================
class Battle::Move::OHKODark < Battle::Move::OHKO
  def pbFailsAgainstTarget?(user, target, show_message)
    if target.pbHasType?(:DARK)
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return super
  end

  def pbAccuracyCheck(user, target)
    acc = @accuracy + user.level - target.level
    acc -= 10 if !user.pbHasType?(:DARK)
    return @battle.pbRandom(100) < acc
  end
end


#===============================================================================
# Loses the PP all of the target's last move. Damaging move. (Depletion Blast)
#===============================================================================
class Battle::Move::DepletePPOfTargetLastMove < Battle::Move
  def pbAdditionalEffect(user, target)
    return if target.fainted? || target.damageState.substitute
    last_move = target.pbGetMoveWithID(target.lastRegularMoveUsed)
    return if !last_move || last_move.pp == 0 || last_move.total_pp <= 0
    target.pbSetPP(last_move, 0)
     @battle.pbDisplay(_INTL("{1}'s {2} lost all of its PP!",
                  target.pbThis, last_move.name))
  end
end

#===============================================================================
# Permanently devolves the target. (Devolution Beam)
#===============================================================================
class Battle::Move::DevolvesTarget < Battle::Move
  def pbEffectAgainstTarget(user, target)
    return if target.damageState.substitute
    user.pbDevolve(target)
  end
  

end


#===============================================================================
# OHKO. User faints upon being used. Ignores abilities like Sturdy.
#===============================================================================
class Battle::Move::OHKOFaintsUponUsed < Battle::Move::FixedDamageMove
  def hitsFlyingTargets?; return true; end
  def hitsDiggingTargets?; return true; end
  def hitsDivingTargets?; return true; end

  def pbFixedDamage(user, target)
    return target.totalhp
  end

  def pbHitEffectivenessMessages(user, target, numTargets = 1)
    super
    @battle.pbDisplay(_INTL("It's a one-hit KO!")) if target.fainted?
  end
  
  def pbSelfKO(user)
    return if user.fainted?
    user.pbReduceHP(user.hp, false)
    user.pbItemHPHealCheck
  end
end

#===============================================================================
# Maximizes the user's Attack, Defense, Speed, Special Attack and Special Defense.
# (Max Rage, Max Blast)
#===============================================================================
class Battle::Move::RaiseUserMainStats6 < Battle::Move::MultiStatUpMove
  def initialize(battle, move)
    super
    @statUp = [:ATTACK, 12, :DEFENSE, 12, :SPECIAL_ATTACK, 12, :SPECIAL_DEFENSE, 12, :SPEED, 12]
  end
end

#===============================================================================
# Effectiveness against any type is 2x.
# Ignores all abilities that alter this move's success or damage. This move is
# physical if user's Attack is higher than its Special Attack (after applying
# stat stages), and special otherwise.(Exo Blast)
#===============================================================================
class Battle::Move::SuperEffectiveCategoryDependsOnHDIgnoreTargetAbility < Battle::Move::IgnoreTargetAbility
  def initialize(battle, move)
    super
    @calcCategory = 1
  end

  def physicalMove?(thisType = nil); return (@calcCategory == 0); end
  def specialMove?(thisType = nil);  return (@calcCategory == 1); end

  def pbOnStartUse(user, targets)
    # Calculate user's effective attacking value
    max_stage = Battle::Battler::STAT_STAGE_MAXIMUM
    stageMul = Battle::Battler::STAT_STAGE_MULTIPLIERS
    stageDiv = Battle::Battler::STAT_STAGE_DIVISORS
    atk        = user.attack
    atkStage   = user.stages[:ATTACK] + max_stage
    realAtk    = (atk.to_f * stageMul[atkStage] / stageDiv[atkStage]).floor
    spAtk      = user.spatk
    spAtkStage = user.stages[:SPECIAL_ATTACK] + max_stage
    realSpAtk  = (spAtk.to_f * stageMul[spAtkStage] / stageDiv[spAtkStage]).floor
    # Determine move's category
    @calcCategory = (realAtk > realSpAtk) ? 0 : 1
  end
  
  def pbChangeUsageCounters(user, specialUsage)
    super
    @battle.moldBreaker = true if !specialUsage
  end
  
  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::SUPER_EFFECTIVE_MULTIPLIER
    return super
  end
end
#===============================================================================
# User sets its Defense and Special Defense to maximum. (Heart Shield)
#===============================================================================
class Battle::Move::MaxUserDefSpDef < Battle::Move
  attr_reader :statUp

  def canSnatch?; return true; end

  def initialize(battle, move)
    super
    @statUp = [:DEFENSE, 12,
	           :SPECIAL_DEFENSE, 12]
  end

  def pbMoveFailed?(user, targets)
    return true if !user.pbCanRaiseStatStage?(@statUp[0], user, self, true)
    return true if !user.pbCanRaiseStatStage?(@statUp[1], user, self, true)
    return false
  end

  def pbEffectGeneral(user)
    if user.hasActiveAbility?(:CONTRARY)
      user.stages[@statUp[0]] = -Battle::Battler::STAT_STAGE_MAXIMUM
      user.stages[@statUp[1]] = -Battle::Battler::STAT_STAGE_MAXIMUM
      user.statsLoweredThisRound = true
      user.statsDropped = true
      @battle.pbCommonAnimation("StatDown", user)
      @battle.pbDisplay(_INTL("{1} minimized its defenses!",
         user.pbThis))
    else
      user.stages[@statUp[0]] = Battle::Battler::STAT_STAGE_MAXIMUM
      user.stages[@statUp[1]] = Battle::Battler::STAT_STAGE_MAXIMUM
      user.statsRaisedThisRound = true
      @battle.pbCommonAnimation("StatUp", user)
      @battle.pbDisplay(_INTL("{1} maximized its defenses!",
         user.pbThis))
    end
  end
end

#===============================================================================
# User sets its its Attack to maximum. (Courage)
#===============================================================================
class Battle::Move::MaxUserAttack < Battle::Move
  attr_reader :statUp

  def canSnatch?; return true; end

  def initialize(battle, move)
    super
    @statUp = [:ATTACK, 12]
  end

  def pbMoveFailed?(user, targets)
    return true if !user.pbCanRaiseStatStage?(@statUp[0], user, self, true)
    return false
  end

  def pbEffectGeneral(user)
    if user.hasActiveAbility?(:CONTRARY)
      user.stages[@statUp[0]] = -Battle::Battler::STAT_STAGE_MAXIMUM
      user.statsLoweredThisRound = true
      user.statsDropped = true
      @battle.pbCommonAnimation("StatDown", user)
      @battle.pbDisplay(_INTL("{1} minimized its {2}!",
         user.pbThis, GameData::Stat.get(@statUp[0]).name))
    else
      user.stages[@statUp[0]] = Battle::Battler::STAT_STAGE_MAXIMUM
      user.statsRaisedThisRound = true
      @battle.pbCommonAnimation("StatUp", user)
      @battle.pbDisplay(_INTL("{1} maximized its {2}!",
         user.pbThis, GameData::Stat.get(@statUp[0]).name))
    end
  end
end

#===============================================================================
# User sets its Speed to maximum. (Aero Dynamic)
#===============================================================================
class Battle::Move::MaxUserSpeed < Battle::Move
  attr_reader :statUp

  def canSnatch?; return true; end

  def initialize(battle, move)
    super
    @statUp = [:SPEED, 12]
  end

  def pbMoveFailed?(user, targets)
    return true if !user.pbCanRaiseStatStage?(@statUp[0], user, self, true)
    return false
  end

  def pbEffectGeneral(user)
    if user.hasActiveAbility?(:CONTRARY)
      user.stages[@statUp[0]] = -Battle::Battler::STAT_STAGE_MAXIMUM
      user.statsLoweredThisRound = true
      user.statsDropped = true
      @battle.pbCommonAnimation("StatDown", user)
      @battle.pbDisplay(_INTL("{1} minimized its {2}!",
         user.pbThis, GameData::Stat.get(@statUp[0]).name))
    else
      user.stages[@statUp[0]] = Battle::Battler::STAT_STAGE_MAXIMUM
      user.statsRaisedThisRound = true
      @battle.pbCommonAnimation("StatUp", user)
      @battle.pbDisplay(_INTL("{1} maximized its {2}!",
         user.pbThis, GameData::Stat.get(@statUp[0]).name))
    end
  end
end

#===============================================================================
# User sets its Evasion to maximum. (Illusion)
#===============================================================================
class Battle::Move::MaxUserEvasion < Battle::Move
  attr_reader :statUp

  def canSnatch?; return true; end

  def initialize(battle, move)
    super
    @statUp = [:EVASION, 12]
  end

  def pbMoveFailed?(user, targets)
    return true if !user.pbCanRaiseStatStage?(@statUp[0], user, self, true)
    return false
  end

  def pbEffectGeneral(user)
    if user.hasActiveAbility?(:CONTRARY)
      user.stages[@statUp[0]] = -Battle::Battler::STAT_STAGE_MAXIMUM
      user.statsLoweredThisRound = true
      user.statsDropped = true
      @battle.pbCommonAnimation("StatDown", user)
      @battle.pbDisplay(_INTL("{1} minimized its {2}!",
         user.pbThis, GameData::Stat.get(@statUp[0]).name))
    else
      user.stages[@statUp[0]] = Battle::Battler::STAT_STAGE_MAXIMUM
      user.statsRaisedThisRound = true
      @battle.pbCommonAnimation("StatUp", user)
      @battle.pbDisplay(_INTL("{1} maximized its {2}!",
         user.pbThis, GameData::Stat.get(@statUp[0]).name))
    end
  end
end
  
#===============================================================================
# User sets its Special Attack to maximum. (Deep Thoughts)
#===============================================================================
class Battle::Move::MaxUserSpAtk < Battle::Move
  attr_reader :statUp

  def canSnatch?; return true; end

  def initialize(battle, move)
    super
    @statUp = [:SPECIAL_ATTACK, 12]
  end

  def pbMoveFailed?(user, targets)
    return true if !user.pbCanRaiseStatStage?(@statUp[0], user, self, true)
    return false
  end

  def pbEffectGeneral(user)
    if user.hasActiveAbility?(:CONTRARY)
      user.stages[@statUp[0]] = -Battle::Battler::STAT_STAGE_MAXIMUM
      user.statsLoweredThisRound = true
      user.statsDropped = true
      @battle.pbCommonAnimation("StatDown", user)
      @battle.pbDisplay(_INTL("{1} minimized its {2}!",
         user.pbThis, GameData::Stat.get(@statUp[0]).name))
    else
      user.stages[@statUp[0]] = Battle::Battler::STAT_STAGE_MAXIMUM
      user.statsRaisedThisRound = true
      @battle.pbCommonAnimation("StatUp", user)
      @battle.pbDisplay(_INTL("{1} maximized its {2}!",
         user.pbThis, GameData::Stat.get(@statUp[0]).name))
    end
  end
end
  
#===============================================================================
# Decreases the target's Attack and Special Attack by 2 stages.
#===============================================================================
class Battle::Move::LowerTargetAtkSpAtk2 < Battle::Move::TargetStatDownMove
  def initialize(battle, move)
    super
    @statDown = [:ATTACK, 2, :SPECIAL_ATTACK, 2]
  end
end

#===============================================================================
# Inflicts a fixed 150HP damage. (Light Wave)
#===============================================================================
class Battle::Move::FixedDamage150 < Battle::Move::FixedDamageMove
  def pbFixedDamage(user, target)
    return 150
  end
end

#===============================================================================
# Inflicts a fixed 200HP damage. (Hell's Rage)
#===============================================================================
class Battle::Move::FixedDamage200 < Battle::Move::FixedDamageMove
  def pbFixedDamage(user, target)
    return 200
  end
end

#===============================================================================
# Increase Base Power while Misty Terrain (Magic Swipe)
#===============================================================================
class Battle::Move::BPRaiseWhileMistyTerrain < Battle::Move
  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 1.5 if @battle.field.terrain == :Misty
    return baseDmg
  end
end

#===============================================================================
# Increase Base Power while Rainy (Mist Flare)
#===============================================================================
class Battle::Move::BPRaiseWhileRainy < Battle::Move
  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 1.5 if [:Rain, :HeavyRain].include?(user.effectiveWeather)
    return baseDmg
  end
end

#===============================================================================
# Randomly uses Fire, Ice or Electric type (Tri Beam, Tri Punch)
#===============================================================================
class Battle::Move::RandomIceElectricFire < Battle::Move
def pbBaseType(user)
    @vtype = [:ELECTRIC, :FIRE, :ICE]
    @rtype = @vtype[@battle.pbRandom(@vtype.length)]
    ret = @rtype
    return ret
  end
end

#===============================================================================
# Randomly uses types (Extreme Wave)
#===============================================================================
class Battle::Move::SpecialRandomTypes < Battle::Move
def pbBaseType(user)
    @types = [:NORMAL, :FIGHTING, :FLYING, :POISON, :GROUND, :ROCK,
	          :BUG, :GHOST, :STEEL, :FIRE, :WATER, :GRASS, :ELECTRIC,
			  :ICE, :PSYCHIC, :DRAGON, :DARK, :FAIRY]
    @ztype = @types[@battle.pbRandom(@types.length)]
    ret = @ztype
    return ret
  end
end

#===============================================================================
# Increases the user's Attack, Defense, Speed, Special Attack and Special Defense
# by 2 stages each. (Exo Boost)
#===============================================================================
class Battle::Move::RaiseUserMainStats2 < Battle::Move::MultiStatUpMove
  def initialize(battle, move)
    super
    @statUp = [
      :ATTACK, 2,
      :DEFENSE, 2,
      :SPECIAL_ATTACK, 2,
      :SPECIAL_DEFENSE, 2,
      :SPEED, 2
    ]
  end
end

#===============================================================================
# Increases the user's Attack, Defense, Speed, Special Attack and Special Defense
# by 3 stages each. (Ultramancer)
#===============================================================================
class Battle::Move::RaiseUserMainStats3 < Battle::Move::MultiStatUpMove
  def initialize(battle, move)
    super
    @statUp = [
      :ATTACK, 3,
      :DEFENSE, 3,
      :SPECIAL_ATTACK, 3,
      :SPECIAL_DEFENSE, 3,
      :SPEED, 3
    ]
  end
end

#===============================================================================

#===============================================================================
# Disorients the target.
#===============================================================================
class Battle::Move::DisorientTarget < Battle::Move
  def canMagicCoat?; return true; end

  def pbFailsAgainstTarget?(user, target, show_message)
    return false if damagingMove?
    return !target.pbCanDisorient?(user, show_message, self)
  end

  def pbEffectAgainstTarget(user, target)
    return if damagingMove?
    target.pbDisorient
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    return if !target.pbCanDisorient?(user, false, self)
    target.pbDisorient
  end
end


#===============================================================================
# Decreases the user's Special Attack by 3 stages.
#===============================================================================
class Battle::Move::LowerUserSpAtk3 < Battle::Move::StatDownMove
  def initialize(battle, move)
    super
    @statDown = [:SPECIAL_ATTACK, 3]
  end
end

#===============================================================================
# 20% Chance to change the move's effectiveness to 2x. (Tesseract)
#===============================================================================
class Battle::Move::SuperEffectiveChance < Battle::Move
  def pbCalcTypeModSingle(moveType, defType, user, target)
    if @battle.pbRandom(100) < 20
    return Effectiveness::SUPER_EFFECTIVE_MULTIPLIER
	else
    return Effectiveness::NORMAL_EFFECTIVE_MULTIPLIER
    end
    return super
  end
end

#===============================================================================
# Expunged. Does Double Damage to Nuclear-types.
# Nuclear-types makes Expunged never miss.
#===============================================================================
class Battle::Move::DoesDoubleDamagetoNuclearTypes < Battle::Move
  def pbBaseDamage(baseDmg, user, target)
    targetSide = target.pbOwnSide
    baseDmg *= 2 if target.pbHasType?(:NUCLEAR)
    return baseDmg
  end
  
  def pbOverrideSuccessCheckPerHit(user, target)
    return user.pbHasType?(:NUCLEAR)
  end
end


#===============================================================================
# Astral Spin
#===============================================================================
# Removes terrain, weather, trapping moves, entry hazards and Leech Seed on user/user's side.
# Disorients the target.
#-------------------------------------------------------------------------------
class Battle::Move::RemoveUserTerrainWeatherBindingAndEntryHazardsDisorientTarget < Battle::Move::DisorientTarget
  def pbEffectAfterAllHits(user, target)
    return if user.fainted? || target.damageState.unaffected
    return if @battle.field.terrain == :None
    case @battle.field.terrain
    when :Electric
      @battle.pbDisplay(_INTL("The electricity disappeared from the battlefield."))
    when :Grassy
      @battle.pbDisplay(_INTL("The grass disappeared from the battlefield."))
    when :Misty
      @battle.pbDisplay(_INTL("The mist disappeared from the battlefield."))
    when :Psychic
      @battle.pbDisplay(_INTL("The weirdness disappeared from the battlefield."))
    end
    @battle.field.terrain = :None
    @battle.allBattlers.each { |battler| battler.pbAbilityOnTerrainChange }
#Weather
    return if @battle.field.defaultWeather == :None
    case @battle.field.weather
    when :Sun
      @battle.pbDisplay(_INTL("The sunlight faded."))
    when :Rain
      @battle.pbDisplay(_INTL("The rain stopped."))
    when :Sandstorm
      @battle.pbDisplay(_INTL("The sandstorm subsided."))
    when :Hail
      case Settings::HAIL_WEATHER_TYPE
	  when 0
      @battle.pbDisplay(_INTL("The hail stopped."))
	  when 1
      @battle.pbDisplay(_INTL("The snow stopped."))
	  when 2
      @battle.pbDisplay(_INTL("The hailstorm ended."))
    end
    when :HarshSun
      @battle.pbDisplay(_INTL("The harsh sunlight faded!"))
    when :HeavyRain
      @battle.pbDisplay(_INTL("The heavy rain has lifted!"))
    when :StrongWinds
      @battle.pbDisplay(_INTL("The mysterious air current has dissipated!"))	  
    end
    @battle.field.weather = :None
    @battle.field.weatherDuration = 0
    @battle.allBattlers.each { |battler| battler.pbCheckFormOnWeatherChange }
#Other	
    if user.effects[PBEffects::Trapping] > 0
      trapMove = GameData::Move.get(user.effects[PBEffects::TrappingMove]).name
      trapUser = @battle.battlers[user.effects[PBEffects::TrappingUser]]
      @battle.pbDisplay(_INTL("{1} got free of {2}'s {3}!", user.pbThis, trapUser.pbThis(true), trapMove))
      user.effects[PBEffects::Trapping]     = 0
      user.effects[PBEffects::TrappingMove] = nil
      user.effects[PBEffects::TrappingUser] = -1
    end
    if user.effects[PBEffects::LeechSeed] >= 0
      user.effects[PBEffects::LeechSeed] = -1
      @battle.pbDisplay(_INTL("{1} shed Leech Seed!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::StealthRock]
      user.pbOwnSide.effects[PBEffects::StealthRock] = false
      @battle.pbDisplay(_INTL("{1} blew away stealth rocks!", user.pbThis))
    end
    if defined?(PBEffects::Steelsurge) && user.pbOwnSide.effects[PBEffects::Steelsurge]
      user.pbOwnSide.effects[PBEffects::Steelsurge] = false
      @battle.pbDisplay(_INTL("{1} blew away the pointed steel!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::Spikes] > 0
      user.pbOwnSide.effects[PBEffects::Spikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::ToxicSpikes] > 0
      user.pbOwnSide.effects[PBEffects::ToxicSpikes] = 0
      @battle.pbDisplay(_INTL("{1} blew away poison spikes!", user.pbThis))
    end
    if user.pbOwnSide.effects[PBEffects::StickyWeb]
      user.pbOwnSide.effects[PBEffects::StickyWeb] = false
      @battle.pbDisplay(_INTL("{1} blew away sticky webs!", user.pbThis))
    end
  end
end

#===============================================================================
# Power and type depends on the user's desire.
# Ignores abilities.
# Deals damage based on the user's higest stat. (Hidden Power 2)
#===============================================================================
class Battle::Move::TypeandPowerDependsOnPokemon < Battle::Move
  def initialize(battle, move)
    super
    @calcCategory = 1
  end

  def pbOnStartUse(user, targets)
    # Calculate user's effective attacking value
    @calcCategory = pbBaseCategory(user)
  end

  def physicalMove?(thisType = nil); return (@calcCategory == 0); end
  def specialMove?(thisType = nil);  return (@calcCategory == 1); end

  def pbBaseCategory(user)
return user.pokemon.hiddenPowerCategory
  end

  def pbBaseType(user)
    return user.pokemon.hiddenPowerType
  end

  def pbBaseDamage(baseDmg, user, target)
    return user.pokemon.hiddenPowerBase
  end
  
def pbBaseAccuracy(user, target)
    return user.pokemon.hiddenPowerAccuracy
  end
  
  def pbChangeUsageCounters(user, specialUsage)
    super
    @battle.moldBreaker = true if !specialUsage
  end
  
  def display_category(battler)
    return pbBaseCategory(battler)
  end
  
  
    def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    t = pbBaseType(user)
    id = :HYPERBEAM   # Specific anim
	#Normal
    id = :TACKLE if GameData::Move.exists?(:TACKLE) && physicalMove? && t == :NORMAL
    id = :HYPERBEAM if GameData::Move.exists?(:HYPERBEAM) && specialMove? && t == :NORMAL
    #Fighting
	id = :MACHPUNCH if GameData::Move.exists?(:MACHPUNCH) && physicalMove? && t == :FIGHTING
    id = :AURASPHERE if GameData::Move.exists?(:AURASPHERE) && specialMove? && t == :FIGHTING
    #Flying
	id = :WINGATTACK if GameData::Move.exists?(:WINGATTACK) && physicalMove? && t == :FLYING
    id = :AIRCUTTER if GameData::Move.exists?(:AIRCUTTER) && specialMove? && t == :FLYING
    #Poison
	id = :POISONSTING if GameData::Move.exists?(:POISONSTING) && physicalMove? && t == :POISON
    id = :ACID if GameData::Move.exists?(:ACID) && specialMove? && t == :POISON
    #Ground
	id = :EARTHQUAKE if GameData::Move.exists?(:EARTHQUAKE) && physicalMove? && t == :GROUND
    id = :EARTHPOWER if GameData::Move.exists?(:EARTHPOWER) && specialMove? && t == :GROUND
    #Rock
	id = :ROCKSLIDE if GameData::Move.exists?(:ROCKSLIDE) && physicalMove? && t == :ROCK
    id = :POWERGEM if GameData::Move.exists?(:POWERGEM) && specialMove? && t == :ROCK
    #Bug
	id = :TWINNEEDLE if GameData::Move.exists?(:TWINNEEDLE) && physicalMove? && t == :BUG
    id = :STRUGGLEBUG if GameData::Move.exists?(:STRUGGLEBUG) && specialMove? && t == :BUG
    #Ghost
	id = :LICK if GameData::Move.exists?(:LICK) && physicalMove? && t == :GHOST
    id = :SHADOWBALL if GameData::Move.exists?(:SHADOWBALL) && specialMove? && t == :GHOST
    #Steel
	id = :IRONHEAD if GameData::Move.exists?(:IRONHEAD) && physicalMove? && t == :STEEL
    id = :MIRRORSHOT if GameData::Move.exists?(:MIRRORSHOT) && specialMove? && t == :STEEL
    #???
	id = :TACKLE if GameData::Move.exists?(:TACKLE) && physicalMove? && t == :QMARKS
    id = :EARTHPOWER if GameData::Move.exists?(:EARTHPOWER) && specialMove? && t == :QMARKS
    #Fire
	id = :FIREPUNCH if GameData::Move.exists?(:FIREPUNCH) && physicalMove? && t == :FIRE
    id = :INCINERATE if GameData::Move.exists?(:INCINERATE) && specialMove? && t == :FIRE
    #Water
	id = :CRABHAMMER if GameData::Move.exists?(:CRABHAMMER) && physicalMove? && t == :WATER
    id = :SURF if GameData::Move.exists?(:SURF) && specialMove? && t == :WATER
    #Grass
	id = :RAZORLEAF if GameData::Move.exists?(:RAZORLEAF) && physicalMove? && t == :GRASS
    id = :MEGADRAIN if GameData::Move.exists?(:MEGADRAIN) && specialMove? && t == :GRASS
    #Electric
	id = :THUNDERPUNCH if GameData::Move.exists?(:THUNDERPUNCH) && physicalMove? && t == :ELECTRIC
    id = :DISCHARGE if GameData::Move.exists?(:DISCHARGE) && specialMove? && t == :ELECTRIC
    #Psychic
	id = :ZENHEADBUTT if GameData::Move.exists?(:ZENHEADBUTT) && physicalMove? && t == :PSYCHIC
    id = :SYNCHRONOISE if GameData::Move.exists?(:SYNCHRONOISE) && specialMove? && t == :PSYCHIC
    #Ice
	id = :ICEPUNCH if GameData::Move.exists?(:ICEPUNCH) && physicalMove? && t == :ICE
    id = :POWDERSNOW if GameData::Move.exists?(:POWDERSNOW) && specialMove? && t == :ICE
    #Dragon
	id = :DRAGONCLAW if GameData::Move.exists?(:DRAGONCLAW) && physicalMove? && t == :DRAGON
    id = :TWISTER if GameData::Move.exists?(:TWISTER) && specialMove? && t == :DRAGON
    #Dark
	id = :PURSUIT if GameData::Move.exists?(:PURSUIT) && physicalMove? && t == :DARK
    id = :SNARL if GameData::Move.exists?(:SNARL) && specialMove? && t == :DARK
    #Fairy
	id = :PLAYROUGH if GameData::Move.exists?(:PLAYROUGH) && physicalMove? && t == :FAIRY
    id = :FAIRYWIND if GameData::Move.exists?(:FAIRY) && specialMove? && t == :FAIRY
    #Stellar
	id = :EXPLOSION if GameData::Move.exists?(:EXPLOSION) && physicalMove? && t == :STELLAR
    id = :SWIFT if GameData::Move.exists?(:SWIFT) && specialMove? && t == :STELLAR
    #Shadow
	id = :SHADOWRUSH if GameData::Move.exists?(:SHADOWRUSH) && physicalMove? && t == :SHADOW
    id = :SHADOWBLAST if GameData::Move.exists?(:SHADOWBLAST) && specialMove? && t == :SHADOW
    #Cosmic
	id = :ZENHEADBUTT if GameData::Move.exists?(:ZENHEADBUTT) && physicalMove? && t == :COSMIC
    id = :SWIFT if GameData::Move.exists?(:SWIFT) && specialMove? && t == :COSMIC
    #Nuclear
	id = :POISONSTING if GameData::Move.exists?(:POISONSTING) && physicalMove? && t == :POISON
    id = :ACID if GameData::Move.exists?(:ACID) && specialMove? && t == :POISON
    #??? (Number 2)
	id = :TACKLE if GameData::Move.exists?(:TACKLE) && physicalMove? && t == :QMARKS2
    id = :EARTHPOWER if GameData::Move.exists?(:EARTHPOWER) && specialMove? && t == :QMARKS2
    super
  end
  
end

#===============================================================================
# Player-defined Damaging Move
# [ type, category, base damage, accuracy, effect, name ]
#===============================================================================
class Battle::Move::CustomizedMove < Battle::Move
  def initialize(battle, move)
    super
    @calcCategory = 0
  end

  def pbOnStartUse(user, targets)
    # Calculate user's effective attacking value
    @calcCategory = pbBaseCategory(user)
  end

  def physicalMove?(thisType = nil); return (@calcCategory == 0); end
  def specialMove?(thisType = nil);  return (@calcCategory == 1); end
  def contactMove?;                  return physicalMove?;        end

  
  def pbChangeUsageCounters(user, specialUsage)
    super
    @battle.moldBreaker = true if !specialUsage
  end
    
  def pbBaseName(user)
    return $player.custommove[0]
  end
  
  def display_name(battler)
    return pbBaseName(battler)
  end

  def pbBaseType(user)
    return $player.custommove[1]
  end

  def display_type(battler)
    return pbBaseType(battler)
  end

  def pbBaseCategory(user)
  return $player.custommove[3]
  end

  def pbBaseDamage(baseDmg, user, target)
    return $player.custommove[2]
  end

def pbBaseAccuracy(user, target)
    return $player.custommove[4]
  end
  
  def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    id = :HIDDENPOWER if GameData::Move.exists?(:HIDDENPOWER) && specialMove?   # Uses Hidden Power's animation
    id = :TAKEDOWN if GameData::Move.exists?(:TAKEDOWN) && physicalMove?
    super
  end
end


#===============================================================================
# Target becomes Cosmic type. (Astral Wand)
#===============================================================================
class Battle::Move::SetTargetTypesToCosmic < Battle::Move
  def canMagicCoat?; return true; end

  def pbFailsAgainstTarget?(user, target, show_message)
    if !target.canChangeType? || !GameData::Type.exists?(:COSMIC) ||
       !target.pbHasOtherType?(:COSMIC)
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.pbChangeTypes(:COSMIC)
    typeName = GameData::Type.get(:COSMIC).name
    @battle.pbDisplay(_INTL("{1}'s type changed to {2}!", target.pbThis, typeName))
  end
end

#===============================================================================
# Increases the user's Attack and Defense by 1 stage. User powers itself up. (Power Crouch)
#===============================================================================
class Battle::Move::PowerCrouchRaisesAttackSpeed1 < Battle::Move::MultiStatUpMove
  def initialize(battle, move)
    super
    @statUp = [:ATTACK, 1, :SPEED, 1]
  end

  def pbEffectGeneral(user)
    user.effects[PBEffects::PowerCrouch] = true
    super
  end
end

#===============================================================================
# Doubles the damage after using Power Crouch. (Super Spring Jump)
#===============================================================================
class Battle::Move::ExtraDamageAfterPowerCrouch < Battle::Move
  def pbBaseDamage(baseDmg, user, target)
    baseDmg *= 2 if user.effects[PBEffects::PowerCrouch]
    return baseDmg
  end
end


#===============================================================================
# Move fails if the target's HP is not down to 1/3 or less. (Free-For-All Finish)
#===============================================================================
class Battle::Move::DamageWeakenedOpponent < Battle::Move
  def pbMoveFailed?(user, targets)
    if target.hp >= target.totalhp / 3
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end
end

#===============================================================================
# Element Blow
#===============================================================================
# The type of the move changes to reflect Plusle and Minun's second type.
#-------------------------------------------------------------------------------
class Battle::Move::CategoryHighDamageTypeIsUserSecondType < Battle::Move
  def initialize(battle, move)
    super
    @calcCategory = 1
  end

  def physicalMove?(thisType = nil); return (@calcCategory == 0); end
  def specialMove?(thisType = nil);  return (@calcCategory == 1); end

  def pbOnStartUse(user, targets)
    # Calculate user's effective attacking value
    max_stage = Battle::Battler::STAT_STAGE_MAXIMUM
    stageMul = Battle::Battler::STAT_STAGE_MULTIPLIERS
    stageDiv = Battle::Battler::STAT_STAGE_DIVISORS
    atk        = user.attack
    atkStage   = user.stages[:ATTACK] + max_stage
    realAtk    = (atk.to_f * stageMul[atkStage] / stageDiv[atkStage]).floor
    spAtk      = user.spatk
    spAtkStage = user.stages[:SPECIAL_ATTACK] + max_stage
    realSpAtk  = (spAtk.to_f * stageMul[spAtkStage] / stageDiv[spAtkStage]).floor
    # Determine move's category
    @calcCategory = (realAtk > realSpAtk) ? 0 : 1
  end

  def pbBaseType(user)
    userTypes = user.pokemon.types
    return userTypes[1] || userTypes[0] || @type
  end
  
  def display_type(battler)
    return pbBaseType(battler)
  end
  
    def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    t = pbBaseType(user)
	#Electric/Default
    id = :THUNDERPUNCH if GameData::Move.exists?(:THUNDERPUNCH) && physicalMove?
    id = :THUNDERBOLT if GameData::Move.exists?(:THUNDERBOLT) && specialMove?
    #Fire
	id = :FIREPUNCH if GameData::Move.exists?(:FIREPUNCH) && physicalMove? && t == :FIRE
    id = :FLAMETHROWER if GameData::Move.exists?(:FLAMETHROWER) && specialMove? && t == :FIRE
    #Water
	id = :AQUATAIL if GameData::Move.exists?(:AQUATAIL) && physicalMove? && t == :WATER
    id = :SURF if GameData::Move.exists?(:SURF) && specialMove? && t == :WATER
    super
  end

end


#===============================================================================
# Neo Blast
#===============================================================================
# Deals damage based on user's highest stat.
# Type based on user's first type.
# Makes contact if it is a physical move.
# Ignores abilities.
#-------------------------------------------------------------------------------
class Battle::Move::RaiseUserMainStatsCategoryDependsOnHigherDamageIgnoreTargetAbilitySpecialTypeIsUserFirstType < Battle::Move
  def initialize(battle, move)
    super
    @calcCategory = 1
  end

  def physicalMove?(thisType = nil); return (@calcCategory == 0); end
  def specialMove?(thisType = nil);  return (@calcCategory == 1); end
  def contactMove?;                  return physicalMove?;        end

  def pbOnStartUse(user, targets)
    # Calculate user's effective attacking value
    max_stage = Battle::Battler::STAT_STAGE_MAXIMUM
    stageMul = Battle::Battler::STAT_STAGE_MULTIPLIERS
    stageDiv = Battle::Battler::STAT_STAGE_DIVISORS
    atk        = user.attack
    atkStage   = user.stages[:ATTACK] + max_stage
    realAtk    = (atk.to_f * stageMul[atkStage] / stageDiv[atkStage]).floor
    spAtk      = user.spatk
    spAtkStage = user.stages[:SPECIAL_ATTACK] + max_stage
    realSpAtk  = (spAtk.to_f * stageMul[spAtkStage] / stageDiv[spAtkStage]).floor
    # Determine move's category
    @calcCategory = (realAtk > realSpAtk) ? 0 : 1
  end
  
  def pbChangeUsageCounters(user, specialUsage)
    super
    @battle.moldBreaker = true if !specialUsage
  end
      
  def pbBaseType(user)
    userTypes = user.pbTypes(true)
    return userTypes[0] || @type
  end
  
    def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    t = pbBaseType(user)
    id = :HYPERBEAM   # Specific anim
	#Normal
    id = :TACKLE if GameData::Move.exists?(:TACKLE) && physicalMove? && t == :NORMAL
    id = :HYPERBEAM if GameData::Move.exists?(:HYPERBEAM) && specialMove? && t == :NORMAL
    #Fighting
	id = :MACHPUNCH if GameData::Move.exists?(:MACHPUNCH) && physicalMove? && t == :FIGHTING
    id = :AURASPHERE if GameData::Move.exists?(:AURASPHERE) && specialMove? && t == :FIGHTING
    #Flying
	id = :WINGATTACK if GameData::Move.exists?(:WINGATTACK) && physicalMove? && t == :FLYING
    id = :AIRCUTTER if GameData::Move.exists?(:AIRCUTTER) && specialMove? && t == :FLYING
    #Poison
	id = :POISONSTING if GameData::Move.exists?(:POISONSTING) && physicalMove? && t == :POISON
    id = :ACID if GameData::Move.exists?(:ACID) && specialMove? && t == :POISON
    #Ground
	id = :EARTHQUAKE if GameData::Move.exists?(:EARTHQUAKE) && physicalMove? && t == :GROUND
    id = :EARTHPOWER if GameData::Move.exists?(:EARTHPOWER) && specialMove? && t == :GROUND
    #Rock
	id = :ROCKSLIDE if GameData::Move.exists?(:ROCKSLIDE) && physicalMove? && t == :ROCK
    id = :POWERGEM if GameData::Move.exists?(:POWERGEM) && specialMove? && t == :ROCK
    #Bug
	id = :TWINNEEDLE if GameData::Move.exists?(:TWINNEEDLE) && physicalMove? && t == :BUG
    id = :STRUGGLEBUG if GameData::Move.exists?(:STRUGGLEBUG) && specialMove? && t == :BUG
    #Ghost
	id = :LICK if GameData::Move.exists?(:LICK) && physicalMove? && t == :GHOST
    id = :SHADOWBALL if GameData::Move.exists?(:SHADOWBALL) && specialMove? && t == :GHOST
    #Steel
	id = :IRONHEAD if GameData::Move.exists?(:IRONHEAD) && physicalMove? && t == :STEEL
    id = :MIRRORSHOT if GameData::Move.exists?(:MIRRORSHOT) && specialMove? && t == :STEEL
    #???
	id = :TACKLE if GameData::Move.exists?(:TACKLE) && physicalMove? && t == :QMARKS
    id = :EARTHPOWER if GameData::Move.exists?(:EARTHPOWER) && specialMove? && t == :QMARKS
    #Fire
	id = :FIREPUNCH if GameData::Move.exists?(:FIREPUNCH) && physicalMove? && t == :FIRE
    id = :INCINERATE if GameData::Move.exists?(:INCINERATE) && specialMove? && t == :FIRE
    #Water
	id = :CRABHAMMER if GameData::Move.exists?(:CRABHAMMER) && physicalMove? && t == :WATER
    id = :SURF if GameData::Move.exists?(:SURF) && specialMove? && t == :WATER
    #Grass
	id = :RAZORLEAF if GameData::Move.exists?(:RAZORLEAF) && physicalMove? && t == :GRASS
    id = :MEGADRAIN if GameData::Move.exists?(:MEGADRAIN) && specialMove? && t == :GRASS
    #Electric
	id = :THUNDERPUNCH if GameData::Move.exists?(:THUNDERPUNCH) && physicalMove? && t == :ELECTRIC
    id = :DISCHARGE if GameData::Move.exists?(:DISCHARGE) && specialMove? && t == :ELECTRIC
    #Psychic
	id = :ZENHEADBUTT if GameData::Move.exists?(:ZENHEADBUTT) && physicalMove? && t == :PSYCHIC
    id = :SYNCHRONOISE if GameData::Move.exists?(:SYNCHRONOISE) && specialMove? && t == :PSYCHIC
    #Ice
	id = :ICEPUNCH if GameData::Move.exists?(:ICEPUNCH) && physicalMove? && t == :ICE
    id = :POWDERSNOW if GameData::Move.exists?(:POWDERSNOW) && specialMove? && t == :ICE
    #Dragon
	id = :DRAGONCLAW if GameData::Move.exists?(:DRAGONCLAW) && physicalMove? && t == :DRAGON
    id = :TWISTER if GameData::Move.exists?(:TWISTER) && specialMove? && t == :DRAGON
    #Dark
	id = :PURSUIT if GameData::Move.exists?(:PURSUIT) && physicalMove? && t == :DARK
    id = :SNARL if GameData::Move.exists?(:SNARL) && specialMove? && t == :DARK
    #Fairy
	id = :PLAYROUGH if GameData::Move.exists?(:PLAYROUGH) && physicalMove? && t == :FAIRY
    id = :FAIRYWIND if GameData::Move.exists?(:FAIRY) && specialMove? && t == :FAIRY
    #Stellar
	id = :EXPLOSION if GameData::Move.exists?(:EXPLOSION) && physicalMove? && t == :STELLAR
    id = :SWIFT if GameData::Move.exists?(:SWIFT) && specialMove? && t == :STELLAR
    #Shadow
	id = :SHADOWRUSH if GameData::Move.exists?(:SHADOWRUSH) && physicalMove? && t == :SHADOW
    id = :SHADOWBLAST if GameData::Move.exists?(:SHADOWBLAST) && specialMove? && t == :SHADOW
    #Cosmic
	id = :ZENHEADBUTT if GameData::Move.exists?(:ZENHEADBUTT) && physicalMove? && t == :COSMIC
    id = :SWIFT if GameData::Move.exists?(:SWIFT) && specialMove? && t == :COSMIC
    #Nuclear
	id = :POISONSTING if GameData::Move.exists?(:POISONSTING) && physicalMove? && t == :POISON
    id = :ACID if GameData::Move.exists?(:ACID) && specialMove? && t == :POISON
    #??? (Number 2)
	id = :TACKLE if GameData::Move.exists?(:TACKLE) && physicalMove? && t == :QMARKS2
    id = :EARTHPOWER if GameData::Move.exists?(:EARTHPOWER) && specialMove? && t == :QMARKS2
    super
  end
  
end


#===============================================================================
# Deals damage based on user's highest stat.
# Target's Defense and Special Defense are both used for this move's
# calculations.
# Omni Cannon/Zeo Strike
#-------------------------------------------------------------------------------
class Battle::Move::CategoryDependsOnHigherDamageIgnoreTargetAbilitySuperEffective < Battle::Move
  def initialize(battle, move)
    super
    @calcCategory = 1
  end

  def physicalMove?(thisType = nil); return (@calcCategory == 0); end
  def specialMove?(thisType = nil);  return (@calcCategory == 1); end

  def pbOnStartUse(user, targets)
    # Calculate user's effective attacking value
    max_stage = Battle::Battler::STAT_STAGE_MAXIMUM
    stageMul = Battle::Battler::STAT_STAGE_MULTIPLIERS
    stageDiv = Battle::Battler::STAT_STAGE_DIVISORS
    atk        = user.attack
    atkStage   = user.stages[:ATTACK] + max_stage
    realAtk    = (atk.to_f * stageMul[atkStage] / stageDiv[atkStage]).floor
    spAtk      = user.spatk
    spAtkStage = user.stages[:SPECIAL_ATTACK] + max_stage
    realSpAtk  = (spAtk.to_f * stageMul[spAtkStage] / stageDiv[spAtkStage]).floor
    # Determine move's category
    @calcCategory = (realAtk > realSpAtk) ? 0 : 1
  end
  
  def pbChangeUsageCounters(user, specialUsage)
    super
    @battle.moldBreaker = true if !specialUsage
  end
  
  def pbGetDefenseStats(user, target)
    return target.defense, target.stages[:DEFENSE] + Battle::Battler::STAT_STAGE_MAXIMUM
    return target.defense, target.stages[:SPECIAL_DEFENSE] + Battle::Battler::STAT_STAGE_MAXIMUM
  end
          
  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::SUPER_EFFECTIVE_MULTIPLIER
    return super
  end
  
end

#===============================================================================
# Effectiveness against Ghost-type. (Cruise Elroy)
#===============================================================================
class Battle::Move::EffectiveAgainstGhost < Battle::Move
  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::NORMAL_EFFECTIVE_MULTIPLIER if (moveType == :FIGHTING ||
	moveType == :NORMAL) &&
	defType == :GHOST
    return super
  end
end

#===============================================================================
# Uses highest attacking stat and user primary type (Ruin Power)
#===============================================================================
class Battle::Move::CategoryAndTypeDependsOnUser < Battle::Move
  def pbOnStartUse(user, targets)
    # Calculate user's effective attacking value
    @calcCategory = pbBaseCategory(user)
  end

  def pbBaseType(user)
    userTypes = user.pbTypes(true)
    return userTypes[0] || @type
  end

  def pbBaseCategory(user)
    max_stage = Battle::Battler::STAT_STAGE_MAXIMUM
    stageMul = Battle::Battler::STAT_STAGE_MULTIPLIERS
    stageDiv = Battle::Battler::STAT_STAGE_DIVISORS
    atk        = user.attack
    atkStage   = user.stages[:ATTACK] + max_stage
    realAtk    = (atk.to_f * stageMul[atkStage] / stageDiv[atkStage]).floor
    spAtk      = user.spatk
    spAtkStage = user.stages[:SPECIAL_ATTACK] + max_stage
    realSpAtk  = (spAtk.to_f * stageMul[spAtkStage] / stageDiv[spAtkStage]).floor
    return (realAtk > realSpAtk) ? 0 : 1
  end

  def display_type(battler)
    return pbBaseType(battler)
  end

  def display_category(battler)
    return pbBaseCategory(battler)
  end

  def physicalMove?(thisType = nil); return (@calcCategory == 0); end
  def specialMove?(thisType = nil);  return (@calcCategory == 1); end

  def initialize(battle, move)
    super
    @calcCategory = 1
  end
end

#===============================================================================
# Effectiveness against Ground-type. (Omega Storm)
#===============================================================================
class Battle::Move::EffectiveAgainstGround < Battle::Move
  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::NORMAL_EFFECTIVE_MULTIPLIER if moveType == :ELECTRIC && defType == :GROUND
    return super
  end
end

#===============================================================================
# Destiny of Wonders
#===============================================================================
# Revive one fainted Pokemon from party with full health in exhange for HP.
#-------------------------------------------------------------------------------
class Battle::Move::RevivePokemonFullHealReduceHP < Battle::Move
  def healingMove?; return true; end
  
  def pbMoveFailed?(user, targets)
    @numFainted = 0
    user.battle.pbParty(user.idxOwnSide).each { |b| @numFainted += 1 if b.fainted? }
    if @numFainted == 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    if user.hp <= [user.totalhp / 2, 1].max
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end
  
  def pbEndOfMoveUsageEffect(user, targets, numHits, switchedBattlers)
    return if user.fainted? || @numFainted == 0
    @battle.pbReviveInPartyFull(user.index)
  end
  
  def pbEffectGeneral(user)
    super
    user.pbReduceHP([user.totalhp / 2, 1].max, false)
    user.pbItemHPHealCheck
  end
end

#===============================================================================
# Illumination Wings/Blast
#===============================================================================
class Battle::Move::IlluminationChange < Battle::Move
  def pbBaseType(user)
    return :DARK if user.form == 2 && GameData::Type.exists?(:DARK) && (user.isSpecies?(:ECLIPSINIX) || user.effects[PBEffects::TransformSpecies] == :ECLIPSINIX) && user.hasActiveAbility?(:CIRCADIANRHYTHM)
    return :FAIRY if user.form == 1 && GameData::Type.exists?(:FAIRY) && (user.isSpecies?(:ECLIPSINIX) || user.effects[PBEffects::TransformSpecies] == :ECLIPSINIX) && user.hasActiveAbility?(:CIRCADIANRHYTHM)
    return @type
  end

  def pbCalcTypeModSingle(moveType, defType, user, target)
    ret = super
if (user.isSpecies?(:ECLIPSINIX) || user.effects[PBEffects::TransformSpecies] == :ECLIPSINIX) && user.hasActiveAbility?(:TOTALECLIPSE)
    if GameData::Type.exists?(:DARK)
      ret *= Effectiveness.calculate(:DARK, defType)
    end
end
    return ret
  end
end

#===============================================================================
Battle::AI::Handlers::MoveBasePower.add("IlluminationChange",
  proc { |power, move, user, target, ai, battle|
    if GameData::Type.exists?(:DARK) && (user.isSpecies?(:ECLIPSINIX) || user.effects[PBEffects::TransformSpecies] == :ECLIPSINIX) && user.hasActiveAbility?(:TOTALECLIPSE)
      targetTypes = target.pbTypes(true)
      mult = Effectiveness.calculate(:DARK, *targetTypes)
      power = (power * mult).round
    end
    next power
  }
)

#===============================================================================
# Swaps types (Element Swap)
#===============================================================================
class Battle::Move::UserTargetSwapTypes < Battle::Move
  def pbFailsAgainstTarget?(user, target, show_message)
    if !target.canChangeType?
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
     user.pbChangeTypes(target)
     target.pbChangeTypes(user)
    @battle.pbDisplay(_INTL("{1} swapped its own types with the opponent's!", user.pbThis))
  end
end

#===============================================================================
# The user and its allies gain 50% of their total HP and are cured of their
# permanent status problems, attractions and confusions. (Regeneration)
#===============================================================================
class Battle::Move::HealUserAndAlliesLotOfTotalHPCureStatusCureAttractions < Battle::Move
  def healingMove?; return true; end

  def pbMoveFailed?(user, targets)
    if @battle.allSameSideBattlers(user).none? { |b| b.canHeal? || b.status != :NONE }
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target, show_message)
    return target.status == :NONE && !target.canHeal?
  end

  def pbEffectAgainstTarget(user, target)

    if target.canHeal?
      target.pbRecoverHP(target.totalhp / 2)
      @battle.pbDisplay(_INTL("{1}'s HP was restored.", target.pbThis))
    end
#cure statuses
    if target.status != :NONE
      old_status = target.status
      oldConfusion = target.effects[PBEffects::Confusion] > 0
      oldAttract = target.effects[PBEffects::Attract] > 0
      oldDisorient = target.effects[PBEffects::Disorient] > 0
      target.pbCureStatus(false)
      target.pbCureConfusion
      target.pbCureDisorient
      target.pbCureAttract
	  @battle.pbDisplay(_INTL("{1} got over its infatuation.", target.pbThis)) if oldAttract
	  @battle.pbDisplay(_INTL("{1} snapped out of its confusion.", target.pbThis)) if oldConfusion
	  @battle.pbDisplay(_INTL("{1} snapped out of disorientation.", target.pbThis)) if oldDisorient
      case old_status
      when :SLEEP
        @battle.pbDisplay(_INTL("{1} was woken from sleep.", target.pbThis))
      when :POISON
        @battle.pbDisplay(_INTL("{1} was cured of its poisoning.", target.pbThis))
      when :BURN
        @battle.pbDisplay(_INTL("{1}'s burn was healed.", target.pbThis))
      when :PARALYSIS
        @battle.pbDisplay(_INTL("{1} was cured of paralysis.", target.pbThis))
      when :FROZEN
        @battle.pbDisplay(_INTL("{1} was thawed out.", target.pbThis))
		#PLA Statuses
      when :DROWSY
        @battle.pbDisplay(_INTL("{1} became alert again.", target.pbThis))
      when :FROSTBITE
        @battle.pbDisplay(_INTL("{1}'s frostbite was healed.", target.pbThis))
		#MAG Statuses
      when :FRATIGUE
        @battle.pbDisplay(_INTL("{1}'s fatigue has worn off!", target.pbThis))
      when :WINDED
        @battle.pbDisplay(_INTL("{1} got its breath back.", target.pbThis))
      when :VERTIGO
        @battle.pbDisplay(_INTL("{1} got its balance!", target.pbThis))
      when :SPLINTER
        @battle.pbDisplay(_INTL("{1} removed its splinters.", target.pbThis))
      when :PESTER
        @battle.pbDisplay(_INTL("{1} is no longer itchy.", target.pbThis))
      when :SCARED
        @battle.pbDisplay(_INTL("{1} is no longer scared!", target.pbThis))
      when :BRITTLE
        @battle.pbDisplay(_INTL("{1} feels strong again!", target.pbThis))
      when :DRENCHED
        @battle.pbDisplay(_INTL("{1} has finally dried off!", target.pbThis))
      when :ALLERGIES
        @battle.pbDisplay(_INTL("{1} got over its allergies!", target.pbThis))
      when :MIGRAINE
        @battle.pbDisplay(_INTL("{1} recovered from its migraine.", target.pbThis))
      when :OPULENT
        @battle.pbDisplay(_INTL("{1} got over its greed.", target.pbThis))
      when :BLINDED
        @battle.pbDisplay(_INTL("{1} can see again!", target.pbThis))
      when :IDOLIZE
        @battle.pbDisplay(_INTL("{1} got over the other team!", target.pbThis))
      end
    end
 end
end

#===============================================================================
# This move permanently replaces the user'a ability into the target's. (Paint)
#===============================================================================
class Battle::Move::ReplaceAbilityWithTargetsAbilityPermanently < Battle::Move
  def ignoresSubstitute?(user); return true; end

  def pbMoveFailed?(user, targets)
    if user.unstoppableAbility?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end
  

  def pbFailsAgainstTarget?(user, target, show_message)
    if !target.ability || user.ability == target.ability
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    if target.ungainableAbility? ||
       [:POWEROFALCHEMY, :RECEIVER, :TRACE, :WONDERGUARD, :MIRACLEGUARD].include?(target.ability_id)
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return false
  end
  
  def pbEffectAgainstTarget(user, target)
     if target.hasActiveItem?(:ABILITYSHIELD)
      @battle.pbDisplay(_INTL("{1}'s Ability is protected by the effects of its Ability Shield!", target.pbThis))
	  else
    @battle.pbShowAbilitySplash(user, true, false)
    oldAbil = user.ability
    oldAbil2 = user.pokemon.ability
    user.pokemon.ability = target.pokemon.ability
    user.ability = target.ability
    @battle.pbReplaceAbilitySplash(user)
    @battle.pbDisplay(_INTL("{1} acquired {2}'s {3}!",
                            user.pbThis, target.pbThis(true), target.abilityName))
    @battle.pbHideAbilitySplash(user)
    user.pbOnLosingAbility(oldAbil)
    user.pbTriggerAbilityOnGainingIt
    end
  end
end

#===============================================================================
# Target transforms into the user. (Polymorph Beam)
#===============================================================================
class Battle::Move::TransformsTargetIntoUser< Battle::Move
  def pbMoveFailed?(user, targets)
    if user.effects[PBEffects::Transform] || user.effects[PBEffects::Illusion]
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target, show_message)
    if target.effects[PBEffects::Transform] ||
       target.effects[PBEffects::Illusion]
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    @battle.pbAnimation(:TRANSFORM, target, user)
    @battle.scene.pbChangePokemon(target, user.pokemon)
    target.pbTransform(user)
  end
end
#===============================================================================
# Sphere of Light
#===============================================================================
# User gains half the HP it inflicts as damage.
# Lower the target's Sp.Def by 1 stage.
#-------------------------------------------------------------------------------
class Battle::Move::HealUserByHalfOfDamageLowerTargetSpDef1 < Battle::Move::TargetStatDownMove
  attr_reader :statDown

def healingMove?; return Settings::MECHANICS_GENERATION >= 6; end
 
  def initialize(battle, move)
    super
    @statDown = [:SPECIAL_DEFENSE, 1]
  end
  
  def pbEffectAgainstTarget(user, target)
    return if target.damageState.hpLost <= 0
    hpGain = (target.damageState.hpLost / 2.0).round
    user.pbRecoverHPFromDrain(hpGain, target)
    super
  end
end
  
  
#===============================================================================
# Target's Special Defense is used instead of its Defense for this move's
# calculations. (Hidden Fist, Overflow Kick)
#===============================================================================
class Battle::Move::UseTargetSpDefInsteadOfTargetDef < Battle::Move
  def pbGetDefenseStats(user, target)
    return target.defense, target.stages[:SPECIAL_DEFENSE] + Battle::Battler::STAT_STAGE_MAXIMUM
  end
end

#===============================================================================
# Effectiveness against Dark-type is 2x. (Infinity Burst)
#===============================================================================
class Battle::Move::SuperEffectiveAgainstDark < Battle::Move
  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::SUPER_EFFECTIVE_MULTIPLIER if moveType == :PSYCHIC && defType == :DARK
    return super
  end
end

#===============================================================================
# Decreases the target's Attack by 2 stages. Power is mutliplied by 1.5 if
# Trick Room is in effect. (Hell's Will)
#===============================================================================
class Battle::Move::LowerTargetAttack2PowersUpInTrickRoom < Battle::Move::LowerTargetAttack2
  def pbBaseDamage(baseDmg, user, target)
    baseDmg = baseDmg * 3 / 2 if @battle.field.effects[PBEffects::TrickRoom] > 0
    return baseDmg
  end
end

#===============================================================================
# Lumious Flash
#===============================================================================
class Battle::Move::DisableDarkMoves < Battle::Move
  def ignoresSubstitute?(user); return true; end
  def canMagicCoat?;            return true; end

  def pbFailsAgainstTarget?(user, target, show_message)
    if target.effects[PBEffects::LuminousFlash] > 0
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return true if pbMoveFailedAromaVeil?(user, target, show_message)
    if target.hasActiveAbility?(:OBLIVIOUS) &&
       !@battle.moldBreaker
      if show_message
        @battle.pbShowAbilitySplash(target)
        if Battle::Scene::USE_ABILITY_SPLASH
          @battle.pbDisplay(_INTL("But it failed!"))
        else
          @battle.pbDisplay(_INTL("But it failed because of {1}'s {2}!",
                                  target.pbThis(true), target.abilityName))
        end
        @battle.pbHideAbilitySplash(target)
      end
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::LuminousFlash] = 4
    @battle.pbDisplay(_INTL("{1} had its dark powers disabled!", target.pbThis))
    target.pbItemStatusCureCheck
  end
end

#===============================================================================
# Target's moves become Normal-type for the rest of the round. (Purity Coat)
#===============================================================================
class Battle::Move::TargetMovesBecomeNormal < Battle::Move
  def pbFailsAgainstTarget?(user, target, show_message)
    if target.effects[PBEffects::PurityCoat]
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return true if pbMoveFailedTargetAlreadyMoved?(target, show_message)
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::PurityCoat] = true
    @battle.pbDisplay(_INTL("{1}'s moves have been purified!", target.pbThis))
  end
end

#===============================================================================
# Ultima Wave.
#===============================================================================
class Battle::Move::UltimaWave < Battle::Move
  def initialize(battle, move)
    @battle        = battle
    @realMove      = nil                     # Not associated with a move
    @id            = :ULTIMAWAVE
    @name          = _INTL("Ultima Wave")
    @function_code = "UltimaFunction"
    @power         = 130
    @type          = nil
    @category      = 0
    @accuracy      = 0
    @pp            = -1
    @target        = :AllFoes
    @priority      = 0
    @flags         = nil
    @addlEffect    = 0
    @powerBoost    = false
    @snatched      = false
  end

  def physicalMove?(thisType = nil); return true;  end
  def specialMove?(thisType = nil);  return false; end

  def pbChangeUsageCounters(user, specialUsage)
    super
    @battle.moldBreaker = true if !specialUsage
  end
  
  def pbCalcTypeModSingle(moveType, defType, user, target)
    return Effectiveness::SUPER_EFFECTIVE_MULTIPLIER
    return super
  end
end

#===============================================================================
# Causes Short Gravity (Gravity Hold).
#===============================================================================
class Battle::Move::StartShortGravity < Battle::Move
  def hitsFlyingTargets?; return true; end

  def pbEffectAgainstTarget(user, target)
    return if @battle.field.effects[PBEffects::Gravity] >= 3
    @battle.field.effects[PBEffects::Gravity] = 3
    @battle.pbDisplay(_INTL("Gravity intensified!"))
    @battle.allBattlers.each do |b|
      showMessage = false
      if b.inTwoTurnAttack?("TwoTurnAttackInvulnerableInSky",
                            "TwoTurnAttackInvulnerableInSkyParalyzeTarget",
                            "TwoTurnAttackInvulnerableInSkyTargetCannotAct")
        b.effects[PBEffects::TwoTurnAttack] = nil
        @battle.pbClearChoice(b.index) if !b.movedThisRound?
        showMessage = true
      end
      if b.effects[PBEffects::MagnetRise] > 0 ||
         b.effects[PBEffects::Telekinesis] > 0 ||
         b.effects[PBEffects::SkyDrop] >= 0
        b.effects[PBEffects::MagnetRise]  = 0
        b.effects[PBEffects::Telekinesis] = 0
        b.effects[PBEffects::SkyDrop]     = -1
        showMessage = true
      end
      if showMessage
        @battle.pbDisplay(_INTL("{1} couldn't stay airborne because of gravity!", b.pbThis))
      end
    end
  end

  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    return if @battle.field.effects[PBEffects::Gravity] >= 3
    @battle.field.effects[PBEffects::Gravity] = 3
    @battle.pbDisplay(_INTL("Gravity intensified!"))
    @battle.allBattlers.each do |b|
      showMessage = false
      if b.inTwoTurnAttack?("TwoTurnAttackInvulnerableInSky",
                            "TwoTurnAttackInvulnerableInSkyParalyzeTarget",
                            "TwoTurnAttackInvulnerableInSkyTargetCannotAct")
        b.effects[PBEffects::TwoTurnAttack] = nil
        @battle.pbClearChoice(b.index) if !b.movedThisRound?
        showMessage = true
      end
      if b.effects[PBEffects::MagnetRise] > 0 ||
         b.effects[PBEffects::Telekinesis] > 0 ||
         b.effects[PBEffects::SkyDrop] >= 0
        b.effects[PBEffects::MagnetRise]  = 0
        b.effects[PBEffects::Telekinesis] = 0
        b.effects[PBEffects::SkyDrop]     = -1
        showMessage = true
      end
      if showMessage
        @battle.pbDisplay(_INTL("{1} couldn't stay airborne because of gravity!", b.pbThis))
      end
    end
  end
end

#===============================================================================
# Does many things.
# 15% chance for the user to heal itself. (Super Hax)
#===============================================================================
class Battle::Move::MultiFunction1 < Battle::Move
  def ignoresSubstitute?(user); return true; end
  
  def initialize(battle, move)
    super
    @calcCategory = 1
  end

  def physicalMove?(thisType = nil); return (@calcCategory == 0); end
  def specialMove?(thisType = nil);  return (@calcCategory == 1); end

  def pbOnStartUse(user, targets)
    # Calculate user's effective attacking value
    max_stage = Battle::Battler::STAT_STAGE_MAXIMUM
    stageMul = Battle::Battler::STAT_STAGE_MULTIPLIERS
    stageDiv = Battle::Battler::STAT_STAGE_DIVISORS
    atk        = user.attack
    atkStage   = user.stages[:ATTACK] + max_stage
    realAtk    = (atk.to_f * stageMul[atkStage] / stageDiv[atkStage]).floor
    spAtk      = user.spatk
    spAtkStage = user.stages[:SPECIAL_ATTACK] + max_stage
    realSpAtk  = (spAtk.to_f * stageMul[spAtkStage] / stageDiv[spAtkStage]).floor
    # Determine move's category
    @calcCategory = (realAtk > realSpAtk) ? 0 : 1
  end
  
  def pbEffectWhenDealingDamage(user, target)
    hitAlly = []
    target.allAllies.each do |b|
      next if !b.near?(target.index)
      next if !b.takesIndirectDamage?
      hitAlly.push([b.index, b.hp])
      b.pbReduceHP(b.totalhp / 16, false)
    end
    if hitAlly.length == 2
      @battle.pbDisplay(_INTL("Parts of dimensional forces hit {1} and {2}!",
                              @battle.battlers[hitAlly[0][0]].pbThis(true),
                              @battle.battlers[hitAlly[1][0]].pbThis(true)))
    elsif hitAlly.length > 0
      hitAlly.each do |b|
        @battle.pbDisplay(_INTL("A part of a dimensional force hit {1}!",
                                @battle.battlers[b[0]].pbThis(true)))
      end
    end
    hitAlly.each { |b| @battle.battlers[b[0]].pbItemHPHealCheck }
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::GastroAcid] = true
    target.effects[PBEffects::Truant]     = false
    @battle.pbDisplay(_INTL("{1}'s Ability was suppressed!", target.pbThis))
    target.pbOnLosingAbility(target.ability, true)
  end

  def pbBaseDamage(baseDmg, user, target)
    if target.pbHasAnyStatus? &&
       (target.effects[PBEffects::Substitute] == 0 || ignoresSubstitute?(user))
      baseDmg *= 2
    end
    return baseDmg
  end
  
  def pbChangeUsageCounters(user, specialUsage)
    super
    @battle.moldBreaker = true if !specialUsage
  end

  def pbAdditionalEffect(user, target)
        @battle.pbCommonAnimation("LunarDance", user)
        @battle.pbDisplay(_INTL("{1} became cloaked in a mystical light!", user.pbThis))
        user.pbRecoverHP(user.totalhp)
        user.pbCureStatus(false)
        user.eachMove { |m| user.pbSetPP(m, m.total_pp) }  
  end
  
    def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    id = :SWIFT   # Uses Swift's animation
    super
  end
  
end


#===============================================================================
# Ignores all abilities that alter this move's success or damage.
# Ignores typing.
# Hits semi-invulnerable targets.
# This move is used even when the user is asleep.
# Burn's halving of Attack is negated.
# Unaffected by moves and abilities that would redirect this move.
# This move ignores target's Defense, Special Defense and evasion stat changes.
# This move is physical if user's Attack is higher than its Special Attack (after applying
# stat stages), and special otherwise. (Holon Light)
#===============================================================================
class Battle::Move::HolonLight < Battle::Move::IgnoreTargetAbility
  def hitsFlyingTargets?; return true; end
  def hitsDiggingTargets?; return true; end
  def hitsDivingTargets?; return true; end
  def ignoresSubstitute?(user); return true; end
 def cannotRedirect?; return true; end
 def damageReducedByBurn?; return false; end
  def usableWhenAsleep?; return true; end

  def initialize(battle, move)
    super
    @calcCategory = 1
  end

  def physicalMove?(thisType = nil); return (@calcCategory == 0); end
  def specialMove?(thisType = nil);  return (@calcCategory == 1); end

  def pbOnStartUse(user, targets)
    # Calculate user's effective attacking value
    max_stage = Battle::Battler::STAT_STAGE_MAXIMUM
    stageMul = Battle::Battler::STAT_STAGE_MULTIPLIERS
    stageDiv = Battle::Battler::STAT_STAGE_DIVISORS
    atk        = user.attack
    atkStage   = user.stages[:ATTACK] + max_stage
    realAtk    = (atk.to_f * stageMul[atkStage] / stageDiv[atkStage]).floor
    spAtk      = user.spatk
    spAtkStage = user.stages[:SPECIAL_ATTACK] + max_stage
    realSpAtk  = (spAtk.to_f * stageMul[spAtkStage] / stageDiv[spAtkStage]).floor
    # Determine move's category
    @calcCategory = (realAtk > realSpAtk) ? 0 : 1
  end
  
  def pbChangeUsageCounters(user, specialUsage)
    super
    @battle.moldBreaker = true if !specialUsage
  end
  
  def pbBaseType(user)
    ret = :QMARKS
    return ret
  end

  def pbCalcAccuracyModifiers(user, target, modifiers)
    super
    modifiers[:evasion_stage] = 0
  end

  def pbGetDefenseStats(user, target)
    ret1, _ret2 = super
    return ret1, Battle::Battler::STAT_STAGE_MAXIMUM   # Def/SpDef stat stage
  end

    def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    id = :HYPERBEAM if GameData::Move.exists?(:HYPERBEAM) # Uses Hyper Beam's animation
    id = :DOUBLEEDGE if GameData::Move.exists?(:DOUBLEEDGE) && physicalMove?
    super
  end
end

#===============================================================================
# Causes certain statsues or lowering statuses. (Sacred Fury)
#===============================================================================
class Battle::Move::StatusesLowerStatsRandom < Battle::Move
  def pbAdditionalEffect(user, target)
    return if target.damageState.substitute
    case @battle.pbRandom(35)
    when 0 then target.pbBurn(user) if target.pbCanBurn?(user, false, self)
    when 1 then target.pbFreeze if target.pbCanFreeze?(user, false, self)
    when 2 then target.pbParalyze(user) if target.pbCanParalyze?(user, false, self)
    when 3 then target.pbSleep(user) if target.pbCanSleep?(user, false, self)
    when 4 then target.pbPoison(user) if target.pbCanPoison?(user, false, self)
    when 5 then target.pbFlinch(user)
    when 6 then target.pbLowerStatStage(:ATTACK, 1, user) if target.pbCanLowerStatStage?(:ATTACK, user, self)
    when 7 then target.pbLowerStatStage(:DEFENSE, 1, user) if target.pbCanLowerStatStage?(:DEFENSE, user, self)
    when 8 then target.pbLowerStatStage(:SPECIAL_ATTACK, 1, user) if target.pbCanLowerStatStage?(:SPECIAL_ATTACK, user, self)
    when 9 then target.pbLowerStatStage(:SPECIAL_DEFENSE, 1, user) if target.pbCanLowerStatStage?(:SPECIAL_DEFENSE, user, self)
    when 10 then target.pbLowerStatStage(:SPEED, 1, user) if target.pbCanLowerStatStage?(:SPEED, user, self)
    when 11 then target.pbLowerStatStage(:ACCURACY, 1, user) if target.pbCanLowerStatStage?(:ACCURACY, user, self)
    when 12 then target.pbLowerStatStage(:EVASION, 1, user) if target.pbCanLowerStatStage?(:EVASION, user, self)
    when 13 then target.pbConfuse if target.pbCanConfuse?(user, false, self)
	#PLA Status
    when 14 then target.pbFrostbite if target.pbCanFrostbite?(user, false, self)
    when 15 then target.pbDrowse if target.pbCanDrowse?(user, false, self)
	#MAG Status
    when 16 then target.pbFatigue(user) if target.pbCanFatigue?(user, false, self)
    when 17 then target.pbWinded(user) if target.pbCanWinded?(user, false, self)
    when 18 then target.pbVertigo(user) if target.pbCanVertigo?(user, false, self)
    when 19 then target.pbSplinter(user) if target.pbCanSplinter?(user, false, self)
    when 20 then target.pbPester(user) if target.pbCanPester?(user, false, self)
    when 21 then target.pbScared(user) if target.pbCanScared?(user, false, self)
    when 22 then target.pbBrittle(user) if target.pbCanBrittle?(user, false, self)
    when 23 then target.pbDrenched(user) if target.pbCanDrenched?(user, false, self)
    when 24 then target.pbAllergies(user) if target.pbCanAllergies?(user, false, self)
    when 25 then target.pbIdolize(user) if target.pbCanIdolize?(user, false, self)
    when 26 then target.pbMigraine(user) if target.pbCanMigraine?(user, false, self)
    when 27 then target.pbBlinded(user) if target.pbCanBlinded?(user, false, self)
    when 28 then target.pbAttract(user) if target.pbCanAttract?(user, false)
#One things too
    when 29 then user.pbRaiseStatStage(:ATTACK, 1, user) if user.pbCanRaiseStatStage?(:ATTACK, user, self)
    when 30 then user.pbRaiseStatStage(:DEFENSE, 1, user) if user.pbCanRaiseStatStage?(:DEFENSE, user, self)
    when 31 then user.pbRaiseStatStage(:SPECIAL_ATTACK, 1, user) if user.pbCanRaiseStatStage?(:SPECIAL_ATTACK, user, self)
    when 32 then user.pbRaiseStatStage(:SPECIAL_DEFENSE, 1, user) if user.pbCanRaiseStatStage?(:SPECIAL_DEFENSE, user, self)
    when 33 then user.pbRaiseStatStage(:SPEED, 1, user) if user.pbCanRaiseStatStage?(:SPEED, user, self)
    when 34 then user.pbRaiseStatStage(:ACCURACY, 1, user) if user.pbCanRaiseStatStage?(:ACCURACY, user, self)
    when 35 then user.pbRaiseStatStage(:EVASION, 1, user) if user.pbCanRaiseStatStage?(:EVASION, user, self)
    end
  end
end

