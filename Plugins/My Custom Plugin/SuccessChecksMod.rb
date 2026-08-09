class Battle::Battler
  def AttackStats
    ret = {}
    ret[:ATTACK]          = self.attack
    ret[:SPECIAL_ATTACK]  = self.spatk
    return ret
  end
  
  def DefenseStats
    ret = {}
    ret[:DEFENSE]          = self.defense
    ret[:SPECIAL_DEFENSE]  = self.spdef
    return ret
  end
  
  def AllStats
    ret = {}
    ret[:ATTACK]          = self.attack
    ret[:SPECIAL_ATTACK]  = self.spatk
    ret[:DEFENSE]          = self.defense
    ret[:SPECIAL_DEFENSE]  = self.spdef
    ret[:SPEED]  = self.speed
    return ret
  end
  
  
alias custom_pbCanChooseMove? pbCanChooseMove?    
  def pbCanChooseMove?(move, commandPhase, showMessages = true, specialUsage = false)
    # Luminous Flash
    if @effects[PBEffects::LuminousFlash] > 0 && move.calcType == :DARK && !specialUsage
      if showMessages
        msg = _INTL("{1} can't use {2} after the flash!", pbThis, move.name)
        (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg)
      end
      return false
    end
    return custom_pbCanChooseMove?(move, commandPhase, showMessages, specialUsage)
  end

alias custom_pbEffectsOnMakingHit pbEffectsOnMakingHit
def pbEffectsOnMakingHit(move, user, target)
#Disorient
    if user.effects[PBEffects::Disorient] > 0 && move.damagingMove? && @battle.pbRandom(100) < 30
	  user.pbReduceHP(user.totalhp / 5, false)
	  @battle.pbDisplay(_INTL("{1} is hurt!", user.pbThis))
	end
#FissionField
    if user.pbOwnSide.effects[PBEffects::FissionField] && move.specialMove? &&  GameData::Type.exists?(:NUCLEAR)
      bTypes = user.pbTypes(true)
      eff = Effectiveness.calculate(:NUCLEAR, *bTypes)
      if !Effectiveness.ineffective?(eff)
        user.pbReduceHP(user.totalhp * eff / 8, false)
        @battle.pbDisplay(_INTL("{1} was hurt by the mutagenic pit!", user.pbThis))
        user.pbItemHPHealCheck
       end
	 end
	return custom_pbEffectsOnMakingHit(move, user, target)
  end

alias maebug1990_canChangeType? canChangeType?
  def canChangeType?
    return ![:MULTITYPE, :RKSSYSTEM, :TYPESHIFT].include?(@ability_id)
  end  

alias custom_hasMoldBreaker? hasMoldBreaker?
  def hasMoldBreaker?
   custom_hasMoldBreaker?
    return hasActiveAbility?([:MIRACLEGUARD, :FREEZEYIN, :FREEZEYANG])
  end  

end