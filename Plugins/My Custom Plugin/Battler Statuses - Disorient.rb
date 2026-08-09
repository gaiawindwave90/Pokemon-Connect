class Battle::Battler  
 #---------------
  def pbCanDisorient?(user = nil, showMessages = true, move = nil, selfInflicted = false)
    return false if fainted?
    if @effects[PBEffects::Disorient] > 0
      @battle.pbDisplay(_INTL("{1} is already disoriented.", pbThis)) if showMessages
      return false
    end
    if @effects[PBEffects::Substitute] > 0 && !(move && move.ignoresSubstitute?(user)) &&
       !selfInflicted
      @battle.pbDisplay(_INTL("But it failed!")) if showMessages
      return false
    end
    # Terrains immunity
    if affectedByTerrain? && @battle.field.terrain == :Misty && Settings::MECHANICS_GENERATION >= 7
      @battle.pbDisplay(_INTL("{1} surrounds itself with misty terrain!", pbThis(true))) if showMessages
      return false
    end
    if (selfInflicted || !@battle.moldBreaker) && hasActiveAbility?(:UPBEAT)
      if showMessages
        @battle.pbShowAbilitySplash(self)
        if Battle::Scene::USE_ABILITY_SPLASH
          @battle.pbDisplay(_INTL("{1} doesn't become disoriented!", pbThis))
        else
          @battle.pbDisplay(_INTL("{1}'s {2} prevents disorientation!", pbThis, abilityName))
        end
        @battle.pbHideAbilitySplash(self)
      end
      return false
    end
    if pbOwnSide.effects[PBEffects::Safeguard] > 0 && !selfInflicted &&
       !(user && user.hasActiveAbility?(:INFILTRATOR))
      @battle.pbDisplay(_INTL("{1}'s team is protected by Safeguard!", pbThis)) if showMessages
      return false
    end
    return true
  end

  def pbCanDisorientSelf?(showMessages)
    return pbCanDisorient?(nil, showMessages, nil, true)
  end
  
  def pbDisorient(msg = nil)
    #disorientduration = @battle.pbRandom(8)
    @effects[PBEffects::Disorient] = 3
    @battle.pbCommonAnimation("Confusion", self)
    @battle.pbDisplay(_INTL("{1} became disoriented!", pbThis))
    PBDebug.log("[Lingering effect] #{pbThis}'s disorient count is #{@effects[PBEffects::Disorient]}")
    # Disorient cures
    pbItemStatusCureCheck
    pbAbilityStatusCureCheck
  end

  def pbCureDisorient
    @effects[PBEffects::Disorient] = 0
  end
  
  end
   #---------------