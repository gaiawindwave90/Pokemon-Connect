#===============================================================================
#===============================================================================
# Does absolutely nothing. Shows a special message. (Celebrate)
#===============================================================================
class Battle::Move::DoesNothingCongratulations < Battle::Move
  def pbEffectGeneral(user)
##########  
    if user.wild?
	  if $player.is_anniversary? && PluginManager.installed?("[MUI] Improved Mementos")
       @battle.pbDisplay(_INTL("Happy birthday from {1}!", user.pbThis(true)))
      else
       @battle.pbDisplay(_INTL("Congratulations from {1}!", user.pbThis(true)))
     end	
    else
     if $player.is_anniversary? && PluginManager.installed?("[MUI] Improved Mementos")
      @battle.pbDisplay(_INTL("Happy birthday, {1}!", @battle.pbGetOwnerName(user.index)))
     else
      @battle.pbDisplay(_INTL("Congratulations, {1}!", @battle.pbGetOwnerName(user.index)))
      end	
    end
######
  end
end

#===============================================================================
# Judgment
#===============================================================================
# Adds Legend Plate functionality.
#-------------------------------------------------------------------------------
class Battle::Move::TypeDependsOnUserPlate < Battle::Move
  def pbOnStartUse(user, targets)
    if user.hasLegendPlateJudgment? && !targets.empty?
      target = nil
      targets.each do |b|
        next if !b || b.fainted? || b.isCommander?
        target = b
      end
      newType   = @battle.pbGetBestTypeJudgment(user, target, self, user.legendPlateType)
      newForm   = GameData::Type.get(newType).icon_position
      typeName  = GameData::Type.get(newType).name
      @calcType = newType
      if user.form != newForm
        @battle.scene.pbArceusTransform(user.index, newType)
        user.pbChangeForm(newForm,
        _INTL("{1} transformed into the {2} type!", user.pbThis, typeName))
      end
    end
  end

  alias custom_pbBaseType pbBaseType
  def pbBaseType(user)
    if user.hasLegendPlateJudgment?
      return user.legendPlateType
    else
      return custom_pbBaseType(user)
    end
  end
end

#===============================================================================
# This move turns into the last move used by the target, until user switches
# out. (Mimic)
# Added custom moves to blacklist.
#===============================================================================
class Battle::Move::ReplaceMoveThisBattleWithTargetLastMoveUsed < Battle::Move
  attr_reader :moveBlacklist

  def ignoresSubstitute?(user); return true; end

  alias custom_initialize initialize
  def initialize(battle, move)
    custom_initialize(battle, move)
    super
    @moveBlacklist = [
      "ReplaceAbilityWithTargetsAbilityPermanently",       # Paint
      "TransformsTargetIntoUser",       # Polymorph Beam
      "CopyBaseStats",       # Power Play
      "SetUserTypesToTargetTypesPermanent",       # Color Effect
    ]
  end

  def pbMoveFailed?(user, targets)
    if user.effects[PBEffects::Transform] || !user.pbHasMove?(@id)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target, show_message)
    lastMoveData = GameData::Move.try_get(target.lastRegularMoveUsed)
    if !lastMoveData ||
       user.pbHasMove?(target.lastRegularMoveUsed) ||
       @moveBlacklist.include?(lastMoveData.function_code) ||
       lastMoveData.type == :SHADOW
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    user.eachMoveWithIndex do |m, i|
      next if m.id != @id
      newMove = Pokemon::Move.new(target.lastRegularMoveUsed)
      user.moves[i] = Battle::Move.from_pokemon_move(@battle, newMove)
      @battle.pbDisplay(_INTL("{1} learned {2}!", user.pbThis, newMove.name))
      user.pbCheckFormOnMovesetChange
      break
    end
  end
end
#===============================================================================
# Uses a random move that exists. (Metronome)
# Added custom moves to blacklist.
#===============================================================================
class Battle::Move::UseRandomMove < Battle::Move
  attr_reader :moveBlacklist

  def callsAnotherMove?; return true; end

  alias custom_initialize initialize

  def initialize(battle, move)
    custom_initialize(battle, move)
    super
    @moveBlacklist = [
      "ReplaceAbilityWithTargetsAbilityPermanently",       # Paint
      "TransformsTargetIntoUser",       # Polymorph Beam
      "CopyBaseStats",       # Power Play
      "SetUserTypesToTargetTypesPermanent",       # Color Effect
    ]
  end

  def pbMoveFailed?(user, targets)
    @metronomeMove = nil
    move_keys = GameData::Move.keys
    # NOTE: You could be really unlucky and roll blacklisted moves 1000 times in
    #       a row. This is too unlikely to care about, though.
    1000.times do
      move_id = move_keys[@battle.pbRandom(move_keys.length)]
      move_data = GameData::Move.get(move_id)
      next if @moveBlacklist.include?(move_data.function_code)
      next if move_data.has_flag?("CannotMetronome")
      next if move_data.type == :SHADOW
      @metronomeMove = move_data.id
      break
    end
    if !@metronomeMove
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    user.pbUseMoveSimple(@metronomeMove)
  end
end

#===============================================================================
# Uses a random move known by any non-user Pokémon in the user's party. (Assist)
# Added custom moves to blacklist.
#===============================================================================
class Battle::Move::UseRandomMoveFromUserParty < Battle::Move
  attr_reader :moveBlacklist

  def callsAnotherMove?; return true; end

  alias custom_initialize initialize

  def initialize(battle, move)
    custom_initialize(battle, move)
    super
    @moveBlacklist = [
      "ReplaceAbilityWithTargetsAbilityPermanently",       # Paint
      "TransformsTargetIntoUser",       # Polymorph Beam
      "CopyBaseStats",       # Power Play
      "SetUserTypesToTargetTypesPermanent",       # Color Effect
    ]
  end

  def pbMoveFailed?(user, targets)
    @assistMoves = []
    # NOTE: This includes the Pokémon of ally trainers in multi battles.
    @battle.pbParty(user.index).each_with_index do |pkmn, i|
      next if !pkmn || i == user.pokemonIndex
      next if Settings::MECHANICS_GENERATION >= 6 && pkmn.egg?
      pkmn.moves.each do |move|
        next if @moveBlacklist.include?(move.function_code)
        next if move.type == :SHADOW
        @assistMoves.push(move.id)
      end
    end
    if @assistMoves.length == 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    move = @assistMoves[@battle.pbRandom(@assistMoves.length)]
    user.pbUseMoveSimple(move)
  end
end

#===============================================================================
# Uses a random move the user knows. Fails if user is not asleep. (Sleep Talk)
# Added custom moves to blacklist.
#===============================================================================
class Battle::Move::UseRandomUserMoveIfAsleep < Battle::Move
  attr_reader :moveBlacklist

  def usableWhenAsleep?; return true; end
  def callsAnotherMove?; return true; end

  alias custom_initialize initialize

  def initialize(battle, move)
    custom_initialize(battle, move)
    super
    @moveBlacklist = [
      "ReplaceAbilityWithTargetsAbilityPermanently",       # Paint
      "TransformsTargetIntoUser",       # Polymorph Beam
      "CopyBaseStats",       # Power Play
      "SetUserTypesToTargetTypesPermanent",       # Color Effect
    ]
  end

  def pbMoveFailed?(user, targets)
    @sleepTalkMoves = []
    user.eachMoveWithIndex do |m, i|
      next if @moveBlacklist.include?(m.function_code)
      next if !@battle.pbCanChooseMove?(user.index, i, false, true)
      @sleepTalkMoves.push(i)
    end
    if !user.asleep? || @sleepTalkMoves.length == 0
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    choice = @sleepTalkMoves[@battle.pbRandom(@sleepTalkMoves.length)]
    user.pbUseMoveSimple(user.moves[choice].id, user.pbDirectOpposing.index)
  end
end
#===============================================================================
# Uses the last move that was used. (Copycat)
# Added custom moves to blacklist.
#===============================================================================
class Battle::Move::UseLastMoveUsed < Battle::Move
  attr_reader :moveBlacklist

  def callsAnotherMove?; return true; end

  alias custom_initialize initialize

  def initialize(battle, move)
    custom_initialize(battle, move)
    super
    @moveBlacklist = [
      "ReplaceAbilityWithTargetsAbilityPermanently",       # Paint
      "TransformsTargetIntoUser",       # Polymorph Beam
      "CopyBaseStats",       # Power Play
      "SetUserTypesToTargetTypesPermanent",       # Color Effect
    ]
  end
  
  def pbChangeUsageCounters(user, specialUsage)
    super
    @copied_move = @battle.lastMoveUsed
  end

  def pbMoveFailed?(user, targets)
    if !@copied_move ||
       !GameData::Move.exists?(@copied_move) ||
       @moveBlacklist.include?(GameData::Move.get(@copied_move).function_code)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    user.pbUseMoveSimple(@copied_move)
  end
end
#===============================================================================
# The target uses its most recent move again. (Instruct)
# Added custom moves to blacklist.
#===============================================================================
class Battle::Move::TargetUsesItsLastUsedMoveAgain < Battle::Move
  attr_reader :moveBlacklist

  def ignoresSubstitute?(user); return true; end

  alias custom_initialize initialize

  def initialize(battle, move)
    custom_initialize(battle, move)
    super
    @moveBlacklist = [
      "ReplaceAbilityWithTargetsAbilityPermanently",       # Paint
      "TransformsTargetIntoUser",       # Polymorph Beam
      "CopyBaseStats",       # Power Play
      "SetUserTypesToTargetTypesPermanent",       # Color Effect
    ]
  end

  def pbFailsAgainstTarget?(user, target, show_message)
    if !target.lastRegularMoveUsed || !target.pbHasMove?(target.lastRegularMoveUsed) ||
       !GameData::Move.exists?(target.lastRegularMoveUsed)
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    if target.usingMultiTurnAttack?
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    targetMove = @battle.choices[target.index][2]
    if targetMove && (targetMove.function_code == "FailsIfUserDamagedThisTurn" ||   # Focus Punch
                      targetMove.function_code == "UsedAfterUserTakesPhysicalDamage" ||   # Shell Trap
                      targetMove.function_code == "BurnAttackerBeforeUserActs")    # Beak Blast
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    if @moveBlacklist.include?(GameData::Move.get(target.lastRegularMoveUsed).function_code)
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    idxMove = -1
    target.eachMoveWithIndex do |m, i|
      idxMove = i if m.id == target.lastRegularMoveUsed
    end
    if target.moves[idxMove].pp == 0 && target.moves[idxMove].total_pp > 0
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::Instruct] = true
  end
end
#===============================================================================
# For 4 rounds, the target must use the same move each round. (Encore)
# Added custom moves to blacklist.
#===============================================================================
class Battle::Move::DisableTargetUsingDifferentMove < Battle::Move
  attr_reader :moveBlacklist

  def ignoresSubstitute?(user); return true; end
  def canMagicCoat?;            return true; end

  alias custom_initialize initialize

  def initialize(battle, move)
    custom_initialize(battle, move)
    super
    @moveBlacklist = [
      "ReplaceAbilityWithTargetsAbilityPermanently",       # Paint
      "TransformsTargetIntoUser",       # Polymorph Beam
      "CopyBaseStats",       # Power Play
      "SetUserTypesToTargetTypesPermanent",       # Color Effect
    ]
  end

  def pbFailsAgainstTarget?(user, target, show_message)
    if target.effects[PBEffects::Encore] > 0
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    if !target.lastRegularMoveUsed ||
       !GameData::Move.exists?(target.lastRegularMoveUsed) ||
       @moveBlacklist.include?(GameData::Move.get(target.lastRegularMoveUsed).function_code)
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    if target.effects[PBEffects::ShellTrap]
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return true if pbMoveFailedAromaVeil?(user, target, show_message)
    canEncore = false
    target.eachMove do |m|
      next if m.id != target.lastRegularMoveUsed
      next if m.pp == 0 && m.total_pp > 0
      canEncore = true
      break
    end
    if !canEncore
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    target.effects[PBEffects::Encore]     = 4
    target.effects[PBEffects::EncoreMove] = target.lastRegularMoveUsed
    @battle.pbDisplay(_INTL("{1} received an encore!", target.pbThis))
    target.pbItemStatusCureCheck
  end
end
#===============================================================================
#===============================================================================
# User gains stat stages equal to each of the target's positive stat stages,
# and target's positive stat stages become 0, before damage calculation.
# (Spectral Thief)
#===============================================================================
class Battle::Move::UserStealTargetPositiveStatStages < Battle::Move
  def ignoresSubstitute?(user); return true; end

  def pbCalcDamage(user, target, numTargets = 1)
    if target.hasRaisedStatStages?
      pbShowAnimation(@id, user, target, 1)   # Stat stage-draining animation
      @battle.pbDisplay(_INTL("{1} stole the target's boosted stats!", user.pbThis))
      showAnim = true
      GameData::Stat.each_battle do |s|
        next if target.stages[s.id] <= 0
        if user.pbCanRaiseStatStage?(s.id, user, self)
          showAnim = false if user.pbRaiseStatStage(s.id, target.stages[s.id], user, showAnim)
        end
        target.statsLoweredThisRound = true
        target.statsDropped = true
        target.stages[s.id] = 0
      end
    end
    super
  end
  
  def pbEndOfMoveUsageEffect(user, targets, numHits, switchedBattlers)
    return if numHits == 0
    return if user.fainted? || user.effects[PBEffects::Transform]
    return if !user.isSpecies?(:MARSHADOW)
    return if user.hasActiveAbility?(:SHEERFORCE) && @addlEffect > 0
    newForm = (user.form + 1) % 2
    user.pbChangeForm(newForm, _INTL("{1} transformed!", user.pbThis))
  end
  
  def pbBaseDamage(baseDmg, user, target)
    return 130 if user.isSpecies?(:MARSHADOW) && user.form == 1
    return super
  end
  
  def pbBaseType(user)
    return :FIGHTING if user.isSpecies?(:MARSHADOW) && user.form == 1 && GameData::Type.exists?(:FIGHTING)
    return @type
  end
end


#===============================================================================1
# User steals the target's item, if the user has none itself. (Covet, Thief)
# Items stolen from wild Pokémon are kept after the battle.
#===============================================================================
class Battle::Move::UserTakesTargetItem < Battle::Move
  def pbEffectAfterAllHits(user, target)
    return if user.wild?   # Wild Pokémon can't thieve
    return if user.fainted?
    return if target.damageState.unaffected || target.damageState.substitute
    return if !target.item || user.item
    return if target.unlosableItem?(target.item)
    return if user.unlosableItem?(target.item)
    return if target.hasActiveAbility?(:STICKYHOLD) && !@battle.moldBreaker
    itemName = target.itemName
    user.item = target.item
    # Permanently steal the item from wild Pokémon
    if target.wild? && !user.initialItem && target.item == target.initialItem
      user.setInitialItem(target.item)
      target.pbRemoveItem
    else
      target.pbRemoveItem(false)
    end
    @battle.pbDisplay(_INTL("{1} stole {2}'s {3}!", user.pbThis, target.pbThis(true), itemName))
    user.pbHeldItemTriggerCheck
  end
end

#===============================================================================
# User and target swap items. They remain swapped after wild battles.
# (Switcheroo, Trick)
#===============================================================================
class Battle::Move::UserTargetSwapItems < Battle::Move
  def pbMoveFailed?(user, targets)
    if user.wild?
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target, show_message)
    if !user.item && !target.item
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    if target.unlosableItem?(target.item) ||
       target.unlosableItem?(user.item) ||
       user.unlosableItem?(user.item) ||
       user.unlosableItem?(target.item)
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    if target.hasActiveAbility?(:STICKYHOLD) && !@battle.moldBreaker
      if show_message
        @battle.pbShowAbilitySplash(target)
        if Battle::Scene::USE_ABILITY_SPLASH
          @battle.pbDisplay(_INTL("But it failed to affect {1}!", target.pbThis(true)))
        else
          @battle.pbDisplay(_INTL("But it failed to affect {1} because of its {2}!",
                                  target.pbThis(true), target.abilityName))
        end
        @battle.pbHideAbilitySplash(target)
      end
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    oldUserItem = user.item
    oldUserItemName = user.itemName
    oldTargetItem = target.item
    oldTargetItemName = target.itemName
    user.item                             = oldTargetItem
    user.effects[PBEffects::ChoiceBand]   = nil if !user.hasActiveAbility?(:GORILLATACTICS)
    user.effects[PBEffects::Unburden]     = (!user.item && oldUserItem) if user.hasActiveAbility?(:UNBURDEN)
    target.item                           = oldUserItem
    target.effects[PBEffects::ChoiceBand] = nil if !target.hasActiveAbility?(:GORILLATACTICS)
    target.effects[PBEffects::Unburden]   = (!target.item && oldTargetItem) if target.hasActiveAbility?(:UNBURDEN)
    # Permanently steal the item from wild Pokémon
    if target.wild? && !user.initialItem && oldTargetItem == target.initialItem
      user.setInitialItem(oldTargetItem)
    end
    @battle.pbDisplay(_INTL("{1} switched items with its opponent!", user.pbThis))
    @battle.pbDisplay(_INTL("{1} obtained {2}.", user.pbThis, oldTargetItemName)) if oldTargetItem
    @battle.pbDisplay(_INTL("{1} obtained {2}.", target.pbThis, oldUserItemName)) if oldUserItem
    user.pbHeldItemTriggerCheck
    target.pbHeldItemTriggerCheck
  end
end

#===============================================================================
# User gives its item to the target. The item remains given after wild battles.
# (Bestow)
#===============================================================================
class Battle::Move::TargetTakesUserItem < Battle::Move
  def ignoresSubstitute?(user)
    return true if Settings::MECHANICS_GENERATION >= 6
    return super
  end

  def pbMoveFailed?(user, targets)
    if !user.item || user.unlosableItem?(user.item)
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbFailsAgainstTarget?(user, target, show_message)
    if target.item || target.unlosableItem?(user.item)
      @battle.pbDisplay(_INTL("But it failed!")) if show_message
      return true
    end
    return false
  end

  def pbEffectAgainstTarget(user, target)
    itemName = user.itemName
    target.item = user.item
    # Permanently steal the item from wild Pokémon
    if user.wild? && !target.initialItem && user.item == user.initialItem
      target.setInitialItem(user.item)
      user.pbRemoveItem
    else
      user.pbRemoveItem(false)
    end
    @battle.pbDisplay(_INTL("{1} received {2} from {3}!", target.pbThis, itemName, user.pbThis(true)))
    target.pbHeldItemTriggerCheck
  end
end

#===============================================================================
# User flings its item at the target. Power/effect depend on the item. (Fling)
#===============================================================================
class Battle::Move::ThrowUserItemAtTarget < Battle::Move
  def pbCheckFlingSuccess(user)
    @willFail = false
    @willFail = true if !user.item || !user.itemActive? || user.unlosableItem?(user.item)
    return if @willFail
    @willFail = true if user.item.is_berry? && !user.canConsumeBerry?
    return if @willFail
    @willFail = user.item.flags.none? { |f| f[/^Fling_/i] }
  end

  def pbMoveFailed?(user, targets)
    if @willFail
      @battle.pbDisplay(_INTL("But it failed!"))
      return true
    end
    return false
  end

  def pbDisplayUseMessage(user)
    super
    pbCheckFlingSuccess(user)
    if !@willFail
      @battle.pbDisplay(_INTL("{1} flung its {2}!", user.pbThis, user.itemName))
    end
  end

  def pbNumHits(user, targets); return 1; end

  def pbBaseDamage(baseDmg, user, target)
    return 0 if !user.item
    user.item.flags.each do |flag|
      return [$~[1].to_i, 10].max if flag[/^Fling_(\d+)$/i]
    end
    return 10
  end

  def pbEffectAgainstTarget(user, target)
    return if target.damageState.substitute
    return if target.hasActiveAbility?(:SHIELDDUST) && !@battle.moldBreaker
    case user.item_id
    when :POISONBARB
      target.pbPoison(user) if target.pbCanPoison?(user, false, self)
    when :TOXICORB
      target.pbPoison(user, nil, true) if target.pbCanPoison?(user, false, self)
    when :FLAMEORB
      target.pbBurn(user) if target.pbCanBurn?(user, false, self)
    when :LIGHTBALL
      target.pbParalyze(user) if target.pbCanParalyze?(user, false, self)
    when :KINGSROCK, :RAZORFANG
      target.pbFlinch(user)
    else
      target.pbHeldItemTriggerCheck(user.item_id, true)
    end
    # NOTE: The official games only let the target use Belch if the berry flung
    #       at it has some kind of effect (i.e. it isn't an effectless berry). I
    #       think this isn't in the spirit of "consuming a berry", so I've said
    #       that Belch is usable after having any kind of berry flung at you.
    target.setBelched if user.item.is_berry?
  end

  def pbEndOfMoveUsageEffect(user, targets, numHits, switchedBattlers)
    # NOTE: The item is consumed even if this move was Protected against or it
    #       missed. The item is not consumed if the target was switched out by
    #       an effect like a target's Red Card.
    # NOTE: There is no item consumption animation.
    user.pbConsumeItem if user.item
  end
end

#===============================================================================
# Multi-Attack: Adds Multi-Memory Function
#===============================================================================
class Battle::Move::TypeDependsOnUserMemory < Battle::Move
  def pbOnStartUse(user, targets)
    if user.hasMultiMemoryMultiAttack? && !targets.empty?
      target = nil
      targets.each do |b|
        next if !b || b.fainted? || b.isCommander?
        target = b
      end
      newType   = @battle.pbGetBestTypeMultiAttack(user, target, self, user.multiMemoryType)
      newForm   = GameData::Type.get(newType).icon_position
      typeName  = GameData::Type.get(newType).name
      @calcType = newType
      if user.form != newForm
        @battle.scene.pbSilvallyTransform(user.index, newType)
        user.pbChangeForm(newForm,
        _INTL("{1} transformed into the {2} type!", user.pbThis, typeName))
      end
    end
  end

  alias zippo_pbBaseType pbBaseType
  def pbBaseType(user)
    if user.hasMultiMemoryMultiAttack?
      return user.multiMemoryType
    else
      return zippo_pbBaseType(user)
    end
  end
end

#===============================================================================
# Power and type depends on the user's IVs. (Hidden Power)
#===============================================================================
class Battle::Move::TypeDependsOnUserIVs < Battle::Move
  def pbBaseType(user)
    hp = pbHiddenPower(user.pokemon)
    return hp[0]
  end

  def pbBaseDamage(baseDmg, user, target)
    return super if Settings::MECHANICS_GENERATION >= 6
    hp = pbHiddenPower(user.pokemon)
    return hp[1]
  end
end

# NOTE: This allows Hidden Power to be Fairy-type (if you have that type in your
#       game). I don't care that the official games don't work like that.
def pbHiddenPower(pkmn)
  iv = pkmn.iv
  idxType = 0
  power = 60
  types = []
  GameData::Type.each do |t|
    types[t.icon_position] ||= []
    types[t.icon_position].push(t.id) if !t.pseudo_type && ![:NORMAL, :SHADOW, :QMARKS2, :STELLAR, :COSMIC, :NUCLEAR].include?(t.id)
  end
  types.flatten!.compact!
  idxType |= (iv[:HP] & 1)
  idxType |= (iv[:ATTACK] & 1) << 1
  idxType |= (iv[:DEFENSE] & 1) << 2
  idxType |= (iv[:SPEED] & 1) << 3
  idxType |= (iv[:SPECIAL_ATTACK] & 1) << 4
  idxType |= (iv[:SPECIAL_DEFENSE] & 1) << 5
  idxType = (types.length - 1) * idxType / 63
  type = types[idxType]
  if Settings::MECHANICS_GENERATION <= 5
    powerMin = 30
    powerMax = 70
    power |= (iv[:HP] & 2) >> 1
    power |= (iv[:ATTACK] & 2)
    power |= (iv[:DEFENSE] & 2) << 1
    power |= (iv[:SPEED] & 2) << 2
    power |= (iv[:SPECIAL_ATTACK] & 2) << 3
    power |= (iv[:SPECIAL_DEFENSE] & 2) << 4
    power = powerMin + ((powerMax - powerMin) * power / 63)
  end
  return [type, power]
end
