 #=============================================================================
 # Ability Handlers
 #=============================================================================
Battle::AbilityEffects::OnBeingHit.add(:ICYTOUCH,
  proc { |ability, user, target, move, battle|
    next if !move.pbContactMove?(user)
    next if user.frozen? || battle.pbRandom(100) >= 10
    battle.pbShowAbilitySplash(target)
    if user.pbCanFreeze?(target, Battle::Scene::USE_ABILITY_SPLASH) &&
       user.affectedByContactEffect?(Battle::Scene::USE_ABILITY_SPLASH)
      msg = nil
      if !Battle::Scene::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} frozed {3}!", target.pbThis, target.abilityName, user.pbThis(true))
      end
      user.pbFreeze
    end
    battle.pbHideAbilitySplash(target)
  }
)


Battle::AbilityEffects::OnDealingHit.add(:ULTRASONIC,
  proc { |ability, user, target, move, battle|
    next if !move.soundMove?
    next if battle.pbRandom(100) >= 30
    next if target.hasActiveItem?(:COVERTCLOAK)
    next if target.effects[PBEffects::Disorient] > 0
    battle.pbShowAbilitySplash(user)
    if target.hasActiveAbility?(:SHIELDDUST) && !battle.moldBreaker
      battle.pbShowAbilitySplash(target)
      if !Battle::Scene::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1} is unaffected!", target.pbThis))
      end
      battle.pbHideAbilitySplash(target)
    elsif target.pbCanDisorient?(user, Battle::Scene::USE_ABILITY_SPLASH)
      msg = nil
      if !Battle::Scene::USE_ABILITY_SPLASH
        msg = _INTL("{1}'s {2} disoriented {3}!", user.pbThis, user.abilityName, target.pbThis(true))
      end
      target.pbDisorient(msg)
    end
    battle.pbHideAbilitySplash(user)
  }
)

Battle::AbilityEffects::StatusCure.add(:UPBEAT,
  proc { |ability, battler|
    next if battler.effects[PBEffects::Disorient] == 0
    battler.battle.pbShowAbilitySplash(battler)
    battler.pbCureDisorient
    if Battle::Scene::USE_ABILITY_SPLASH
      battler.battle.pbDisplay(_INTL("{1} snapped out of disorientation!", battler.pbThis))
    else
      battler.battle.pbDisplay(_INTL("{1}'s {2} snapped out of disorientation!",
         battler.pbThis, battler.abilityName))
    end
    battler.battle.pbHideAbilitySplash(battler)
  }
)

#===============================================================================
Battle::AbilityEffects::OnSwitchIn.add(:NEUTRILIZATION,
  proc { |ability, battler, battle, switch_in|
		if !battler.pbHasType?(:QMARKS)
			battler.pbChangeTypes(:QMARKS)
		end
  }
)

Battle::AbilityEffects::DamageCalcFromTarget.add(:NEUTRILIZATION,
  proc { |ability, user, target, move, mults, power, type|
	targetTypes = target.pbTypes
	
	targetTypes.each do |monType|
		if Effectiveness.super_effective_type?(type,monType)
			mults[:power_multiplier] /= 2
		elsif Effectiveness.resistant_type?(type,monType)
			mults[:power_multiplier] *= 2
		end
	end
	
	mults[:power_multiplier] /= 2
  }
)

Battle::AbilityEffects::DamageCalcFromTarget.add(:NEUTRILIZATION,
  proc { |ability, user, target, move, mults, power, type|
    mults[:defense_multiplier] *= 1.5
  }
)

Battle::AbilityEffects::DamageCalcFromUser.add(:NEUTRILIZATION,
  proc { |ability, user, target, move, mults, power, type|
    mults[:defense_multiplier] *= 1.5
  }
)
#===============================================================================
Battle::AbilityEffects::DamageCalcFromTarget.add(:ICESCALES,
  proc { |ability, user, target, move, mults, power, type|
    mults[:final_damage_multiplier] /= 2 if move.specialMove? ||
                                       move.function_code == "UseTargetSpDefInsteadOfTargetDef"   # Overflow Kick
  }
)
#===============================================================================

Battle::AbilityEffects::ModifyMoveBaseType.add(:SINISTERJAWS,
  proc { |ability, user, move, type|
    next :DARK if GameData::Type.exists?(:DARK) && move.bitingMove?
  }
)

Battle::AbilityEffects::ModifyMoveBaseType.add(:BLAZINGFIST,
  proc { |ability, user, move, type|
    next :FIRE if GameData::Type.exists?(:FIRE) && move.punchingMove?
  }
)

Battle::AbilityEffects::ModifyMoveBaseType.add(:HARDHITTER,
  proc { |ability, user, move, type|
    next :FIGHTING if GameData::Type.exists?(:FIGHTING) && move.contactMove?
  }
)

Battle::AbilityEffects::ModifyMoveBaseType.add(:CUTTINGEDGE,
  proc { |ability, user, move, type|
    next :STEEL if GameData::Type.exists?(:STEEL) && move.slicingMove?
  }
)

Battle::AbilityEffects::ModifyMoveBaseType.add(:QUICKFREEZE,
  proc { |ability, user, move, type|
    next if type != :WATER || !GameData::Type.exists?(:ICE)
    move.powerBoost = true
    next :ICE
  }
)

#===============================================================================
# Miracle Guard
#===============================================================================

Battle::AbilityEffects::StatusImmunityNonIgnorable.add(:MIRACLEGUARD,
  proc { |ability, battler, status|
    next true
  }
)

Battle::AbilityEffects::StatusImmunityNonIgnorable.copy(:MIRACLEGUARD, :NEUTRILIZATION)


Battle::AbilityEffects::MoveImmunity.add(:MIRACLEGUARD,
  proc { |ability, user, target, move, type, battle, show_message|
    next false if !type || Effectiveness.super_effective?(target.damageState.typeMod)
    if show_message
      battle.pbShowAbilitySplash(target)
      if Battle::Scene::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("It doesn't affect {1}...", target.pbThis(true)))
      else
        battle.pbDisplay(_INTL("{1} avoided damage with {2}!", target.pbThis, target.abilityName))
      end
      battle.pbHideAbilitySplash(target)
    end
    next true
  }
)

  # ----------------------------------------------------------------------------------
class Battle::Battler
  def takesIndirectDamage?(showMsg = false)
    return false if fainted?
    if hasActiveAbility?(:MAGICGUARD) || hasActiveAbility?(:MIRACLEGUARD)
      if showMsg
        @battle.pbShowAbilitySplash(self)
        if Battle::Scene::USE_ABILITY_SPLASH
          @battle.pbDisplay(_INTL("{1} is unaffected!", pbThis))
        else
          @battle.pbDisplay(_INTL("{1} is unaffected because of its {2}!", pbThis, abilityName))
        end
        @battle.pbHideAbilitySplash(self)
      end
      return false
    end
    return true
  end
end

  # ----------------------------------------------------------------------------------
  Battle::AbilityEffects::ModifyTypeEffectiveness.add(:PRISMZERO,
  proc { |ability, user, target, move, battle, effectiveness|
    next if !move.damagingMove?
    next if effectiveness < Effectiveness::NORMAL_EFFECTIVE_MULTIPLIER
    target.damageState.zeoshell = true
    next Effectiveness::NOT_VERY_EFFECTIVE_MULTIPLIER
  }
)

Battle::AbilityEffects::OnMoveSuccessCheck.add(:PRISMZERO,
  proc { |ability, user, target, move, battle|
    next if !target.damageState.zeoshell
    battle.pbShowAbilitySplash(target)
    battle.pbDisplay(_INTL("{1} distorts type matchups!", target.pbThis))
    battle.pbHideAbilitySplash(target)
  }
)

################################################################################
	# Permanent Frost
	# Freezes all Pokémon on switch in.
################################################################################
Battle::AbilityEffects::OnSwitchIn.add(:PERMANENTFROST,
	proc { |ability, battler, battle, switch_in|
		next if battler.ability_triggered?
		battle.pbSetAbilityTrigger(battler)
		battle.pbShowAbilitySplash(battler, true)
		battle.pbDisplay(_INTL("{1}'s {2} froze everything on the battlefield", battler.pbThis, battler.abilityName))
		battle.allOtherSideBattlers(battler.index).each do |b|
			if b.pbCanFreeze?(battler, false, self)
				b.pbFreeze(battler)
			end
			next if battler.allAllies.none?
			battler.allAllies.each do |m|
				if m.pbCanFreeze?(battler, false, self)
					m.pbFreeze(battler)
				end
			end
		end
		battle.pbHideAbilitySplash(battler)
	}
)


################################################################################
	# Omni Type
	# Gains an Omni Type on switch in.
################################################################################
Battle::AbilityEffects::OnSwitchIn.add(:OMNITYPE,
  proc { |ability, battler, battle, switch_in|
		if !battler.pbHasType?(:OMNI)
                battle.pbShowAbilitySplash(battler)
			battler.pbChangeTypes(:OMNI)
			battle.pbDisplay(_INTL("{1} is radiating the true power of every type!", battler.pbThis))
                battle.pbHideAbilitySplash(battler)
		end
  }
)

################################################################################
	# Lullaby
	# Puts all Pokémon to sleep on switch in.
################################################################################
Battle::AbilityEffects::OnSwitchIn.add(:LULLABY,
	proc { |ability, battler, battle, switch_in|
		next if battler.ability_triggered?
		battle.pbSetAbilityTrigger(battler)
		battle.pbShowAbilitySplash(battler, true)
		battle.pbDisplay(_INTL("{1}'s {2} puts everyone to sleep on the battlefield", battler.pbThis, battler.abilityName))
		battle.allOtherSideBattlers(battler.index).each do |b|
			if b.pbCanSleep?(battler, false, self)
				b.pbSleep(battler)
			end
			next if battler.allAllies.none?
			battler.allAllies.each do |m|
				if m.pbCanSleep?(battler, false, self)
					m.pbSleep(battler)
				end
			end
		end
		battle.pbHideAbilitySplash(battler)
	}
)

#===============================================================================
	# Mental Overload
	# Psychic moves get powered up by 85% but -3 priority
#===============================================================================
Battle::AbilityEffects::DamageCalcFromUser.add(:MENTALOVERLOAD,
	proc { |ability, user, target, move, mults, power, type|
		mults[:attack_multiplier] *= 1.85 if type == :PSYCHIC
	}
)

Battle::AbilityEffects::PriorityChange.add(:MENTALOVERLOAD,
	proc { |ability, battler, move, pri|
		next pri - 3 if move.type == :PSYCHIC
	}
)
#===============================================================================
	# Combo of Permanent Frost and Teravolt
#===============================================================================
Battle::AbilityEffects::OnSwitchIn.add(:FREEZEYIN,
	proc { |ability, battler, battle, switch_in|
			battle.pbShowAbilitySplash(battler)
		if !battler.pbHasType?(:ELECTRIC)
			battler.effects[PBEffects::ExtraType] = :ELECTRIC
			typeName = GameData::Type.get(:ELECTRIC).name
			battle.pbDisplay(_INTL("{1} is radiating a bursting aura, gaining the {2} type!", battler.pbThis, typeName))
			else
			battle.pbDisplay(_INTL("{1} is radiating a bursting aura!", battler.pbThis))
		end
		next if battler.ability_triggered?
		battle.pbSetAbilityTrigger(battler)
		battle.pbDisplay(_INTL("{1}'s {2} froze everything on the battlefield", battler.pbThis, battler.abilityName))
		battle.allOtherSideBattlers(battler.index).each do |b|
			if b.pbCanFreeze?(battler, false, self)
				b.pbFreeze(battler)
			end
			next if battler.allAllies.none?
			battler.allAllies.each do |m|
				if m.pbCanFreeze?(battler, false, self)
					m.pbFreeze(battler)
				end
			end
		end
		battle.pbHideAbilitySplash(battler)
	}
)

#===============================================================================
	# Combo of Permanent Frost and Turboblaze
#===============================================================================
Battle::AbilityEffects::OnSwitchIn.add(:FREEZEYANG,
	proc { |ability, battler, battle, switch_in|
		battle.pbShowAbilitySplash(battler)
		if !battler.pbHasType?(:FIRE)
			battler.effects[PBEffects::ExtraType] = :FIRE
			typeName = GameData::Type.get(:FIRE).name
			battle.pbDisplay(_INTL("{1} is radiating a blazing aura, gaining the {2} type!", battler.pbThis, typeName))
			else
			battle.pbDisplay(_INTL("{1} is radiating a blazing aura", battler.pbThis))
		end
		next if battler.ability_triggered?
		battle.pbSetAbilityTrigger(battler)
		battle.pbDisplay(_INTL("{1}'s {2} froze everything on the battlefield", battler.pbThis, battler.abilityName))
		battle.allOtherSideBattlers(battler.index).each do |b|
			if b.pbCanFreeze?(battler, false, self)
				b.pbFreeze(battler)
			end
			next if battler.allAllies.none?
			battler.allAllies.each do |m|
				if m.pbCanFreeze?(battler, false, self)
					m.pbFreeze(battler)
				end
			end
		end
		battle.pbHideAbilitySplash(battler)
	}
)

#===============================================================================
	# Quick Freeze
	# Water-types become Ice-types and gain a 50% boost
#===============================================================================
Battle::AbilityEffects::ModifyMoveBaseType.add(:QUICKFREEZE,
	proc { |ability, user, move, type|
		next if type != :WATER || !GameData::Type.exists?(:ICE)
		move.powerBoost = true
		next :ICE
	}
)

Battle::AbilityEffects::DamageCalcFromUser.add(:QUICKFREEZE,
	proc { |ability, user, target, move, mults, power, type|
		mults[:power_multiplier] *= 1.5 if move.powerBoost
	}
)


#===============================================================================
# Super Solarizer - Combines Full Metal Body and Prism Armor
# Super Lunarizer - Combines Shadow Shield and Prism Armor
#===============================================================================


Battle::AbilityEffects::OnSwitchIn.add(:SUPERSOLARIZER,
  proc { |ability, battler, battle, switch_in|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("{1} has two Abilities!", battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)
Battle::AbilityEffects::OnSwitchIn.copy(:SUPERSOLARIZER, :SUPERLUNARIZER)


Battle::AbilityEffects::StatLossImmunityNonIgnorable.add(:SUPERSOLARIZER,
  proc { |ability, battler, stat, battle, showMessages|
    if showMessages
    battler.ability_id = :FULLMETALBODY
      battle.pbShowAbilitySplash(battler)
      if Battle::Scene::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("{1}'s stats cannot be lowered!", battler.pbThis))
      else
        battle.pbDisplay(_INTL("{1}'s {2} prevents stat loss!", battler.pbThis, battler.abilityName))
      end
      battle.pbHideAbilitySplash(battler)
      battler.ability_id = ability
    end
    next true
  }
)

Battle::AbilityEffects::DamageCalcFromTargetNonIgnorable.add(:SUPERSOLARIZER,
  proc { |ability, user, target, move, mults, power, type|
    if Effectiveness.super_effective?(target.damageState.typeMod) #Prism Armor
      mults[:final_damage_multiplier] *= 0.75
    end
  }
)

Battle::AbilityEffects::DamageCalcFromTargetNonIgnorable.copy(:PRISMARMOR, :SUPERSOLARIZER)

Battle::AbilityEffects::DamageCalcFromTargetNonIgnorable.add(:SUPERLUNARIZER,
  proc { |ability, user, target, move, mults, power, type|
    mults[:final_damage_multiplier] /= 2 if target.hp == target.totalhp #Shadow Shield
    if Effectiveness.super_effective?(target.damageState.typeMod) #Prism Armor
      mults[:final_damage_multiplier] *= 0.75
    end
  }
)

#===============================================================================
	# Crystal Body
	# Gain the certain types on switch in
#===============================================================================
Battle::AbilityEffects::OnSwitchIn.add(:CRYSTALBODY,
	proc { |ability, battler, battle, switch_in|
		battle.pbShowAbilitySplash(battler)
		if battler.isSpecies?(:CELEBI) &&
		(GameData::Type.exists?(:GRASS) ||
		GameData::Type.exists?(:WATER) ||
		GameData::Type.exists?(:PSYCHIC))
	    battler.types = [:GRASS, :WATER, :PSYCHIC]
		typeName1 = GameData::Type.get(:GRASS).name
		typeName2 = GameData::Type.get(:WATER).name
		typeName3 = GameData::Type.get(:PSYCHIC).name
		elsif battler.isSpecies?(:LUGIA) &&
		(GameData::Type.exists?(:WATER) ||
		GameData::Type.exists?(:PSYCHIC) ||
		GameData::Type.exists?(:FIRE))
	    battler.types = [:WATER, :PSYCHIC, :FIRE]
			typeName1 = GameData::Type.get(:WATER).name
			typeName2 = GameData::Type.get(:PSYCHIC).name
			typeName3 = GameData::Type.get(:FIRE).name
		elsif battler.isSpecies?(:HOOH) &&
		(GameData::Type.exists?(:FIRE) ||
		GameData::Type.exists?(:ELECTRIC) ||
		GameData::Type.exists?(:WATER))
	    battler.types = [:FIRE, :ELECTRIC, :WATER]
			typeName1 = GameData::Type.get(:FIRE).name
			typeName2 = GameData::Type.get(:ELECTRIC).name
			typeName3 = GameData::Type.get(:WATER).name
		elsif battler.isSpecies?(:KINGDRA) &&
		(GameData::Type.exists?(:WATER) ||
		GameData::Type.exists?(:PSYCHIC) ||
		GameData::Type.exists?(:ELECTRIC))
	    battler.types = [:WATER, :PSYCHIC, :ELECTRIC]
			typeName1 = GameData::Type.get(:WATER).name
			typeName2 = GameData::Type.get(:PSYCHIC).name
			typeName3 = GameData::Type.get(:ELECTRIC).name
		elsif battler.isSpecies?(:NIDOKING) &&
		(GameData::Type.exists?(:ELECTRIC) ||
		GameData::Type.exists?(:POISON) ||
		GameData::Type.exists?(:GROUND))
	    battler.types = [:ELECTRIC, :POISON, :GROUND]
			typeName1 = GameData::Type.get(:ELECTRIC).name
			typeName2 = GameData::Type.get(:POISON).name
			typeName3 = GameData::Type.get(:GROUND).name
		elsif battler.isSpecies?(:CHARIZARD) &&
		(GameData::Type.exists?(:FIRE) ||
		GameData::Type.exists?(:GROUND) ||
		GameData::Type.exists?(:ELECTRIC))
	    battler.types = [:FIRE, :GROUND, :ELECTRIC]
			typeName1 = GameData::Type.get(:FIRE).name
			typeName2 = GameData::Type.get(:GROUND).name
			typeName3 = GameData::Type.get(:ELECTRIC).name
		elsif battler.isSpecies?(:CROBAT) &&
		(GameData::Type.exists?(:POISON) ||
		GameData::Type.exists?(:FIRE) ||
		GameData::Type.exists?(:PSYCHIC))
	    battler.types = [:POISON, :FIRE, :PSYCHIC]
			typeName1 = GameData::Type.get(:POISON).name
			typeName2 = GameData::Type.get(:FIRE).name
			typeName3 = GameData::Type.get(:PSYCHIC).name
		elsif battler.isSpecies?(:GOLEM) &&
		(GameData::Type.exists?(:ROCK) ||
		GameData::Type.exists?(:FIRE) ||
		GameData::Type.exists?(:GRASS))
	    battler.types = [:ROCK, :FIRE, :GRASS]
			typeName1 = GameData::Type.get(:ROCK).name
			typeName2 = GameData::Type.get(:FIRE).name
			typeName3 = GameData::Type.get(:GRASS).name
		end
			battle.pbDisplay(_INTL("{1} morphed into a {2}, {3} and {4}-type!", battler.pbThis, typeName1, typeName2, typeName3))
	}
)

#===============================================================================
# Aura Surge
#===============================================================================

Battle::AbilityEffects::StatusImmunityNonIgnorable.add(:AURASURGE,
  proc { |ability, battler, status|
    next true
  }
)

Battle::AbilityEffects::MoveImmunity.add(:AURASURGE,
  proc { |ability, user, target, move, type, battle, show_message|
    next false if move.statusMove?
    next false if !Effectiveness.super_effective?(target.damageState.typeMod)
    if show_message
      battle.pbShowAbilitySplash(target)
      if Battle::Scene::USE_ABILITY_SPLASH
        battle.pbDisplay(_INTL("It doesn't affect {1}...", target.pbThis(true)))
      else
        battle.pbDisplay(_INTL("{1} avoided damage with {2}!", target.pbThis, target.abilityName))
      end
      battle.pbHideAbilitySplash(target)
    end
    next true
  }
)