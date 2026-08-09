  #-----------------------------------------------------------------------------
  # Resets various effects at the end of round.
  #-----------------------------------------------------------------------------
  class Battle
  
 alias custom_pbEOREndBattlerEffects pbEOREndBattlerEffects
  def pbEOREndBattlerEffects(priority)
    # Luminous Flash
    pbEORCountDownBattlerEffect(priority, PBEffects::LuminousFlash) do |battler|
      pbDisplay(_INTL("{1} gets its dark powers back!", battler.pbThis))
    end
    pbEORCountDownBattlerEffect(priority, PBEffects::Reformation) do |battler|
      pbDisplay(_INTL("{1} got back into its own sinister ways again!", battler.pbThis))
    end
    pbEORCountDownBattlerEffect(priority, PBEffects::ZeoDisable) do |battler|
      pbDisplay(_INTL("{1}'s Zeo Powers are no longer disabled!", battler.pbThis))
    end
	custom_pbEOREndBattlerEffects(priority)
end


  def pbEORSpecialUltimaBossEffects(battler)
    return if battler.fainted?
    return if battler.opposes?

    enemy = allSameSideBattlers(1)[0]
    return if enemy.nil?
    return if enemy.fainted?
    pbDisplay(_INTL("{1} absorbed {2}'s vitality!", battler.name, enemy.name))
    pbAnimation(:DREAMEATER, enemy, enemy)
    
    amt = enemy.totalhp / 8
    amt = 1 if amt < 0
    @scene.pbDamageAnimation(enemy)
    enemy.pbReduceHP(amt, false)
    enemy.pbItemHPHealCheck
    enemy.pbFaint if battler.fainted?

    if !enemy.nil?
      pbDisplay(_INTL("{1}'s HP is restored a little!", battler.name))
      battler.pbRecoverHP(amt)
    end
   end

 alias maebug1990_pbEndOfRoundPhase pbEndOfRoundPhase
  def pbEndOfRoundPhase
    maebug1990_pbEndOfRoundPhase
    priority = pbPriority(true)
	# Queen's Shield
    allBattlers.each_with_index do |battler, i|
	  battler.effects[PBEffects::PurityCoat] = false
#	  battler.effects[PBEffects::SecurityShock] = false
#	  battler.effects[PBEffects::Invincibility] = false
#	  battler.effects[PBEffects::Immoblized] = false
  end
  
end
end