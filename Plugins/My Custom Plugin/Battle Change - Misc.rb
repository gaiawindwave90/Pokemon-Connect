################################################################################
# 
# Requires Gen 9 Pack to use this.
# 
################################################################################
class Battle
  attr_accessor :forcePrize
  attr_accessor :force_ai
  attr_accessor :loot
  attr_accessor :rank

  #-----------------------------------------------------------------------------
  # Used to fully revive a party Pokemon.
  #-----------------------------------------------------------------------------
  def pbReviveInPartyFull(idxBattler, canCancel = false)
    party_index = -1
    if pbOwnedByPlayer?(idxBattler)
      @scene.pbPartyScreen(idxBattler, canCancel, 2) { |idxParty, partyScene|
        party_index = idxParty
        next true
      }
    else
      party_index = @battleAI.choose_best_revive_pokemon(idxBattler, pbParty(idxBattler))
    end
    return if party_index < 0
    party = pbParty(idxBattler)
    pkmn = party[party_index]
    pkmn.heal_HP
    pkmn.heal_status
    pkmn.heal_PP
    displayname = (pbOwnedByPlayer?(idxBattler)) ? pkmn.name : _INTL("The opposing {1}", pkmn.name)
    pbDisplay(_INTL("{1} was revived and is ready to fight again!", displayname))
  end
  
end

################################################################################
# 
# Battle::DamageState class changes.
# 
################################################################################
class Battle::DamageState
  attr_accessor :zeoshell # Zeo Shell ability used

  alias custom_reset reset
  def reset
    @zeoshell = false
    custom_reset
  end
end