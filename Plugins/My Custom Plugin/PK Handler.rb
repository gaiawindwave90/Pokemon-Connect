# Adding the Nickname option to the Party Menu
MenuHandlers.add(:party_menu, :nickname, {
  "name"      => _INTL("Nickname"),
  "order"     => 300,
  "condition" => proc { |screen, party, party_idx| 
    pkmn = party[party_idx]
    !pkmn.egg? && !pkmn.shadowPokemon? && !pkmn.foreign?
  },
  "effect"    => proc { |screen, party, party_idx| 
    pkmn = party[party_idx]
    nickname = pbEnterPokemonName(_INTL("{1}'s nickname?", pkmn.name), 0, Pokemon::MAX_NAME_SIZE, "", pkmn, true)
      pkmn.name = nickname
  }
})

# Adding the Move Relearner option to the Party Menu
MenuHandlers.add(:party_menu, :relearner, {
  "name"      => _INTL("Change Moves"),
  "icon_name" => "moves",
  "order"     => 350,
  "condition" => proc { |screen, party, party_idx| 
    pkmn = party[party_idx]
    !pkmn.egg? && !pkmn.shadowPokemon? && pkmn.can_relearn_move?
  },
  "effect"    => proc { |screen, party, party_idx| 
    pkmn = party[party_idx]
    pbRelearnMoveScreen(pkmn)
  }
})

# Adding the Forget Move option to the Party Menu
MenuHandlers.add(:party_menu, :forget, {
  "name"      => _INTL("Forget Moves"),
  "icon_name" => "moves",
  "order"     => 400,
  "condition" => proc { |screen, party, party_idx| 
    pkmn = party[party_idx]
    !pkmn.egg? && !pkmn.shadowPokemon? && pkmn.moves.length > 1
  },
  "effect"    => proc { |screen, party, party_idx| 
    pkmn = party[party_idx]
    moveindex = screen.pbChooseMove(pkmn, _INTL("Choose move to forget."))
    if moveindex >= 0
      movename = pkmn.moves[moveindex].name
      pkmn.forget_move_at_index(moveindex)
      screen.pbDisplay(_INTL("{1} forgot {2}.", pkmn.name, movename))
    end
  }
})