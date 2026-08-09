#===============================================================================
# Pause menu commands.
#===============================================================================
#MenuHandlers.add(:pause_menu, :mystery_gift, {
#  "name"      => _INTL("Mystery Gift"),
#  "order"     => 55,
#  "condition" => proc { next $player.mystery_gift_unlocked },
#  "effect"    => proc { |menu|
#    pbPlayDecisionSE
#   pbFadeOutIn { pbDownloadMysteryGift($player) }
#   pbUpdateSceneMap  
#   menu.pbRefresh
#    next false
#  }
#})

MenuHandlers.add(:pause_menu, :file_reciever, {
  "name"      => _INTL("File Reciever"),
  "order"     => 58,
  "effect"    => proc { |menu|
    pbPlayDecisionSE
   pbFadeOutIn do
   pbRecieve  
   menu.pbRefresh
    end
    next false
  }
})

MenuHandlers.add(:pause_menu, :heal_pokes, {
  "name"      => _INTL("Heal Pokémon"),
  "order"     => 25,
  "condition" => proc { next $player.party_count > 0 },
  "effect"    => proc { |menu|
   $player.heal_party
   pbMessage(_INTL("All Pokémon are healed."))
    next false
  }
})

#MenuHandlers.add(:pause_menu, :poke_amie, {
#  "name"      => _INTL("Pokémon Amie"),
#  "order"     => 65,
#  "effect"    => proc { |menu|
#   pokemonAmie
#    next false
#  }
#})

MenuHandlers.add(:pause_menu, :poke_vault, {
  "name"      => _INTL("Pokémon Vault"),
  "order"     => 68,
  "effect"    => proc { |menu|
   PokemonVault.open_menu
    next false
  }
})