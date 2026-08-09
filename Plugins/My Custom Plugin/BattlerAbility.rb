class Battle::Battler
 #-----------------------------------------------------------------------------
  # Aliased to add Custom unstoppable abilities to blacklist.
  #-----------------------------------------------------------------------------
  alias custom_unstoppableAbility? unstoppableAbility?
  def unstoppableAbility?(abil = nil)
    abil = @ability_id if !abil
    abil = GameData::Ability.try_get(abil)
    return false if !abil
    return true if custom_unstoppableAbility?(abil)
    return [  
      :MIRACLEGUARD
    ].include?(abil.id)
  end
  
  #-----------------------------------------------------------------------------
  # Aliased to add Custom ungainable abilities to blacklist.
  #-----------------------------------------------------------------------------
  alias custom_ungainableAbility? ungainableAbility?
  def ungainableAbility?(abil = nil)
    abil = @ability_id if !abil
    abil = GameData::Ability.try_get(abil)
    return false if !abil
    return true if custom_ungainableAbility?(abil)
    return [
      :MIRACLEGUARD
    ].include?(abil.id)
  end
  
  #-----------------------------------------------------------------------------
  # Returns true if ability cannot be copied.
  #-----------------------------------------------------------------------------
  def uncopyableAbility?(abil = nil)
    abil = @ability_id if !abil
    abil = GameData::Ability.try_get(abil)
    return false if !abil
    return true if ungainableAbility?(abil)
    return [
      :POWEROFALCHEMY,
      :RECEIVER,
      :TRACE
    ].include?(abil.id)
  end
  end