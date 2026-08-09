Battle::AI::Handlers::AbilityRanking.add(:SINISTERJAWS,
  proc { |ability, score, battler, ai|
    next score if battler.check_for_move { |m| m.bitingMove? }
    next 0
  }
)

Battle::AI::Handlers::AbilityRanking.add(:HARDHITTER,
  proc { |ability, score, battler, ai|
    next score if battler.check_for_move { |m| m.contactMove? }
    next 0
  }
)

Battle::AI::Handlers::AbilityRanking.add(:BLAZINGFIST,
  proc { |ability, score, battler, ai|
    next score if battler.check_for_move { |m| m.punchingMove? }
    next 0
  }
)

Battle::AI::Handlers::AbilityRanking.add(:CUTTINGEDGE,
  proc { |ability, score, battler, ai|
    next score if battler.check_for_move { |m| m.slicingMove? }
    next 0
  }
)

#===============================================================================
# Don't prefer moves if target knows a move that can make them Electric-type,
# and if target is unaffected by Electric moves.
#===============================================================================
Battle::AI::Handlers::GeneralMoveAgainstTargetScore.add(:target_can_make_moves_Normal_and_be_immune,
  proc { |score, move, user, target, ai, battle|
    next score if !ai.trainer.high_skill?
    next score if !target.has_move_with_function?("TargetMovesBecomeNormal")
    next score if !ai.pokemon_can_absorb_move?(target, move, :NORMAL) &&
                  !Effectiveness.ineffective?(target.effectiveness_of_type_against_battler(:NORMAL, user))
    priority = move.rough_priority(user)
    if priority > 0 || (priority == 0 && target.faster_than?(user))   # Target goes first
      old_score = score
      score -= 5   # Only 5 because we're not sure target will use Electrify/Ion Deluge
      PBDebug.log_score_change(score - old_score, "target knows Purity Coat and is immune to Normal moves")
    end
    next score
  }
)