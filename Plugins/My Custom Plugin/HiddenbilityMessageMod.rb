#=============================================================================
class Battle
alias newcustom_pbMessagesOnBattlerEnteringBattle pbMessagesOnBattlerEnteringBattle
  def pbMessagesOnBattlerEnteringBattle(battler)
  newcustom_pbMessagesOnBattlerEnteringBattle(battler)
    # Introduce Hidden Ability Pokémon
    if battler.pokemon.hasHiddenAbility?
      pbDisplay(_INTL("{1} possesses a Hidden Ability!", battler.name)) if battler.opposes?
    end
  end
end
