class Battle::Battler
alias custom_pbTryUseMove pbTryUseMove
  def pbTryUseMove(choice, move, specialUsage, skipAccuracyCheck)
   if @effects[PBEffects::Disorient] > 0
      @effects[PBEffects::Disorient] -= 1
      if @effects[PBEffects::Disorient] <= 0
        pbCureDisorient
        @battle.pbDisplay(_INTL("{1} snapped out of disorientation.", pbThis))
      else
        @battle.pbCommonAnimation("Confusion", self)
        @battle.pbDisplay(_INTL("{1} is disorienting!", pbThis))
        if @battle.pbRandom(100) < 30
          @battle.pbDisplay(_INTL("{1} is hurt", pbThis))
          pbReduceHP(totalhp / 5, false)
          @lastMoveFailed = true
          pbFaint if fainted?
          pbItemHPHealCheck
          return false
        end
      end
    end
    return custom_pbTryUseMove(choice, move, specialUsage, skipAccuracyCheck)
  end
  
alias custom_pbEffectsAfterMove pbEffectsAfterMove
  def pbEffectsAfterMove(user, targets, move, numHits)
    if user.status == :MIGRAINE && move.statusMove?
	pbContinueStatus
	if user.effects[PBEffects::Disorient] > 0
	user.pbReduceHP(user.totalhp / 4, false)
	else
	user.pbReduceHP(user.totalhp / 8, false)
	end
  end
  return custom_pbEffectsAfterMove(user, targets, move, numHits)
  end

end