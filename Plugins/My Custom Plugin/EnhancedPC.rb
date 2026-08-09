MenuHandlers.add(:pc_menu, :wonder_trade, {
  "name"      => proc { next _INTL("Wonder Trade") },
  "order"     => 50,
  "condition" => proc { next $game_switches[201] = true },
  "effect"    => proc { |menu|
    pbMessage("\\se[PC access]" + _INTL("Accessed the Wonder Trade PC."))
    pbWonderTrade
    next false
  }
})


MenuHandlers.add(:pc_menu, :pokemon_vault, {
  "name"      => proc { next _INTL("Pokémon Vault") },
  "order"     => 60,
  "effect"    => proc { |menu|
    pbMessage("\\se[PC access]" + _INTL("Accessed the Pokémon Vault."))
    PokemonVault.open_menu
    next false
  }
})


#Kudos to An Unsocial Pigeon for the original.
MenuHandlers.add(:pc_menu, :enhanced_pc, {
  "name"      => proc { next _INTL("Enhanced PC") },
  "order"     => 20,
  "condition" => proc { next $game_switches[202] = true },
  "effect"    => proc { |menu|
    pbMessage("\\se[PC access]" + _INTL("Accessed the Enhanced PC."))
    pbEnhancedPCMenu
    next false
  }
})

#Kudos to InTheLight for the original.
MenuHandlers.add(:pc_menu, :sacredfice_stats, {
  "name"      => proc { next _INTL("Sacrifice Stat PC") },
  "order"     => 20,
  "condition" => proc { next $game_switches[203] = true },
  "effect"    => proc { |menu|
    pbMessage("\\se[PC access]" + _INTL("Accessed the Sacrifice Stat PC."))
    tradeOffMachine
    next false
  }
})



def tradeOffMachine
  if $player.party.length < 2
    pbMessage("You need at least two Pokémon in your party to use this machine.")
    return
  end

  # Setup the party screen
  scene = PokemonParty_Scene.new
  screen = PokemonPartyScreen.new(scene, $player.party)

  # 1. Choose the Pokémon to sacrifice
  scene.pbStartScene($player.party, _INTL("Choose a Pokémon."))
  scene.pbSetHelpText("Choose the Pokémon to sacrifice.")
  sac_index = scene.pbChoosePokemon
  if !sac_index || sac_index < 0
    scene.pbEndScene
    pbMessage("Cancelled.")
    return
  end
  sac_pkmn = $player.party[sac_index]

  # 2. Choose the Pokémon to receive
  scene.pbSetHelpText("Choose the Pokémon to receive the transfer.")
  recv_index = scene.pbChoosePokemon
  if !recv_index || recv_index < 0 || recv_index == sac_index
    scene.pbEndScene
    pbMessage("Invalid selection.")
    return
  end
  recv_pkmn = $player.party[recv_index]

  scene.pbEndScene

  # 3. Choose what to transfer
  transfer_options = [
    _INTL("HP IV"),
    _INTL("Attack IV"),
    _INTL("Defense IV"),
    _INTL("Sp. Atk IV"),
    _INTL("Sp. Def IV"),
    _INTL("Speed IV"),
    _INTL("Shiny Flag"),
    _INTL("Pokerus"),
    _INTL("First Move")
  ]
  choice = pbMessage("What do you want to transfer?", transfer_options, -1)
  if choice < 0
    pbMessage("Cancelled.")
    return
  end

  # 4. Perform the transfer
  case choice
  when 0 then recv_pkmn.iv[:HP]              = sac_pkmn.iv[:HP]
  when 1 then recv_pkmn.iv[:ATTACK]          = sac_pkmn.iv[:ATTACK]
  when 2 then recv_pkmn.iv[:DEFENSE]         = sac_pkmn.iv[:DEFENSE]
  when 3 then recv_pkmn.iv[:SPECIAL_ATTACK]  = sac_pkmn.iv[:SPECIAL_ATTACK]
  when 4 then recv_pkmn.iv[:SPECIAL_DEFENSE] = sac_pkmn.iv[:SPECIAL_DEFENSE]
  when 5 then recv_pkmn.iv[:SPEED]           = sac_pkmn.iv[:SPEED]
  when 6 then recv_pkmn.makeShiny
  when 7 then recv_pkmn.givePokerus
  when 8
    if sac_pkmn.moves[0]
      recv_pkmn.moves[0] = sac_pkmn.moves[0].clone
    else
      pbMessage("No move in slot 1 to transfer. Cancelling.")
      return
    end
  end

  # 5. Confirm and remove the sacrificed Pokémon
  if pbConfirmMessage("Are you sure you want to sacrifice #{sac_pkmn.name}?")
    $player.party.delete_at(sac_index)
    pbMessage("#{sac_pkmn.name} has been sacrificed. The transfer is complete.")
  else
    pbMessage("Cancelled.")
  end
end



def pbEnhancedPCMenu
  magic_poke_ball_responses = [
    "It is certain", "It is decidedly so", "Without a doubt", "Yes, definitely", "You may rely on it",
    "As I see it, yes", "Most likely", "Outlook good", "Yes", "Signs point to yes",
    "Reply hazy, try again", "Ask again later", "Better not tell you now", "Cannot predict now", "Concentrate and ask again",
    "Don't count on it", "My reply is no", "My sources say no", "Outlook not so good", "Very doubtful"
  ]

  kanto_pokemon_species = [:BULBASAUR, :IVYSAUR, :VENUSAUR, :CHARMANDER, :CHARMELEON, :CHARIZARD, :SQUIRTLE, :WARTORTLE, :BLASTOISE, :CATERPIE, :METAPOD, :BUTTERFREE, :WEEDLE, :KAKUNA, :BEEDRILL, :PIDGEY, :PIDGEOTTO, :PIDGEOT, :RATTATA, :RATICATE, :SPEAROW, :FEAROW, :EKANS, :ARBOK, :PIKACHU, :RAICHU, :SANDSHREW, :SANDSLASH, :NIDORANfE, :NIDORINA, :NIDOQUEEN, :NIDORANmA, :NIDORINO, :NIDOKING, :CLEFAIRY, :CLEFABLE, :VULPIX, :NINETALES, :JIGGLYPUFF, :WIGGLYTUFF, :ZUBAT, :GOLBAT, :ODDISH, :GLOOM, :VILEPLUME, :PARAS, :PARASECT, :VENONAT, :VENOMOTH, :DIGLETT, :DUGTRIO, :MEOWTH, :PERSIAN, :PSYDUCK, :GOLDUCK, :MANKEY, :PRIMEAPE, :GROWLITHE, :ARCANINE, :POLIWAG, :POLIWHIRL, :POLIWRATH, :ABRA, :KADABRA, :ALAKAZAM, :MACHOP, :MACHOKE, :MACHAMP, :BELLSPROUT, :WEEPINBELL, :VICTREEBEL, :TENTACOOL, :TENTACRUEL, :GEODUDE, :GRAVELER, :GOLEM, :PONYTA, :RAPIDASH, :SLOWPOKE, :SLOWBRO, :MAGNEMITE, :MAGNETON, :FARFETCHD, :DODUO, :DODRIO, :SEEL, :DEWGONG, :GRIMER, :MUK, :SHELLDER, :CLOYSTER, :GASTLY, :HAUNTER, :GENGAR, :ONIX, :DROWZEE, :HYPNO, :KRABBY, :KINGLER, :VOLTORB, :ELECTRODE, :EXEGGCUTE, :EXEGGUTOR, :CUBONE, :MAROWAK, :HITMONLEE, :HITMONCHAN, :LICKITUNG, :KOFFING, :WEEZING, :RHYHORN, :RHYDON, :CHANSEY, :TANGELA, :KANGASKHAN, :HORSEA, :SEADRA, :GOLDEEN, :SEAKING, :STARYU, :STARMIE, :MR_MIME, :SCYTHER, :JYNX, :ELECTABUZZ, :MAGMAR, :PINSIR, :TAUROS, :MAGIKARP, :GYARADOS, :LAPRAS, :DITTO, :EEVEE, :VAPOREON, :JOLTEON, :FLAREON, :PORYGON, :OMANYTE, :OMASTAR, :KABUTO, :KABUTOPS, :AERODACTYL, :SNORLAX, :ARTICUNO, :ZAPDOS, :MOLTRES, :DRATINI, :DRAGONAIR, :DRAGONITE, :MEWTWO, :MEW]

  johto_pokemon_species = [:CHIKORITA, :BAYLEEF, :MEGANIUM, :CYNDAQUIL, :QUILAVA, :TYPHLOSION, :TOTODILE, :CROCONAW, :FERALIGATR, :SENTRET, :FURRET, :HOOTHOOT, :NOCTOWL, :LEDYBA, :LEDIAN, :SPINARAK, :ARIADOS, :CROBAT, :CHINCHOU, :LANTURN, :PICHU, :CLEFFA, :IGGLYBUFF, :TOGEPI, :TOGETIC, :NATU, :XATU, :MAREEP, :FLAAFFY, :AMPHAROS, :BELLOSSOM, :MARILL, :AZUMARILL, :SUDOWOODO, :POLITOED, :HOPPIP, :SKIPLOOM, :JUMPLUFF, :AIPOM, :SUNKERN, :SUNFLORA, :YANMA, :WOOPER, :QUAGSIRE, :ESPEON, :UMBREON, :MURKROW, :SLOWKING, :WOBBUFFET, :GIRAFARIG, :PINECO, :FORRETRESS, :DUNSPARCE, :GLIGAR, :STEELIX, :SNUBBULL, :GRANBULL, :QWILFISH, :SCIZOR, :SHUCKLE, :HERACROSS, :SNEASEL, :TEDDIURSA, :URSARING, :SLUGMA, :MAGCARGO, :SWINUB, :PILOSWINE, :CORSOLA, :REMORAID, :OCTILLERY, :DELIBIRD, :MANTINE, :SKARMORY, :HOUNDOUR, :HOUNDOOM, :KINGDRA, :PHANPY, :DONPHAN, :PORYGON2, :STANTLER, :SMEARGLE, :TYROGUE, :HITMONTOP, :SMOOCHUM, :ELEKID, :MAGBY, :MILTANK, :BLISSEY, :RAIKOU, :ENTEI, :SUICUNE, :LARVITAR, :PUPITAR, :TYRANITAR, :LUGIA, :HOOH, :CELEBI]
  
    pkmn_species = [:BULBASAUR, :IVYSAUR, :VENUSAUR, :CHARMANDER, :CHARMELEON, :CHARIZARD, :SQUIRTLE, :WARTORTLE, :BLASTOISE, :CATERPIE, :METAPOD, :BUTTERFREE, :WEEDLE, :KAKUNA, :BEEDRILL, :PIDGEY, :PIDGEOTTO, :PIDGEOT, :RATTATA, :RATICATE, :SPEAROW, :FEAROW, :EKANS, :ARBOK, :PIKACHU, :RAICHU, :SANDSHREW, :SANDSLASH, :NIDORANfE, :NIDORINA, :NIDOQUEEN, :NIDORANmA, :NIDORINO, :NIDOKING, :CLEFAIRY, :CLEFABLE, :VULPIX, :NINETALES, :JIGGLYPUFF, :WIGGLYTUFF, :ZUBAT, :GOLBAT, :ODDISH, :GLOOM, :VILEPLUME, :PARAS, :PARASECT, :VENONAT, :VENOMOTH, :DIGLETT, :DUGTRIO, :MEOWTH, :PERSIAN, :PSYDUCK, :GOLDUCK, :MANKEY, :PRIMEAPE, :GROWLITHE, :ARCANINE, :POLIWAG, :POLIWHIRL, :POLIWRATH, :ABRA, :KADABRA, :ALAKAZAM, :MACHOP, :MACHOKE, :MACHAMP, :BELLSPROUT, :WEEPINBELL, :VICTREEBEL, :TENTACOOL, :TENTACRUEL, :GEODUDE, :GRAVELER, :GOLEM, :PONYTA, :RAPIDASH, :SLOWPOKE, :SLOWBRO, :MAGNEMITE, :MAGNETON, :FARFETCHD, :DODUO, :DODRIO, :SEEL, :DEWGONG, :GRIMER, :MUK, :SHELLDER, :CLOYSTER, :GASTLY, :HAUNTER, :GENGAR, :ONIX, :DROWZEE, :HYPNO, :KRABBY, :KINGLER, :VOLTORB, :ELECTRODE, :EXEGGCUTE, :EXEGGUTOR, :CUBONE, :MAROWAK, :HITMONLEE, :HITMONCHAN, :LICKITUNG, :KOFFING, :WEEZING, :RHYHORN, :RHYDON, :CHANSEY, :TANGELA, :KANGASKHAN, :HORSEA, :SEADRA, :GOLDEEN, :SEAKING, :STARYU, :STARMIE, :MR_MIME, :SCYTHER, :JYNX, :ELECTABUZZ, :MAGMAR, :PINSIR, :TAUROS, :MAGIKARP, :GYARADOS, :LAPRAS, :DITTO, :EEVEE, :VAPOREON, :JOLTEON, :FLAREON, :PORYGON, :OMANYTE, :OMASTAR, :KABUTO, :KABUTOPS, :AERODACTYL, :SNORLAX, :DRATINI, :DRAGONAIR, :DRAGONITE, :CHIKORITA, :BAYLEEF, :MEGANIUM, :CYNDAQUIL, :QUILAVA, :TYPHLOSION, :TOTODILE, :CROCONAW, :FERALIGATR, :SENTRET, :FURRET, :HOOTHOOT, :NOCTOWL, :LEDYBA, :LEDIAN, :SPINARAK, :ARIADOS, :CROBAT, :CHINCHOU, :LANTURN, :PICHU, :CLEFFA, :IGGLYBUFF, :TOGEPI, :TOGETIC, :NATU, :XATU, :MAREEP, :FLAAFFY, :AMPHAROS, :BELLOSSOM, :MARILL, :AZUMARILL, :SUDOWOODO, :POLITOED, :HOPPIP, :SKIPLOOM, :JUMPLUFF, :AIPOM, :SUNKERN, :SUNFLORA, :YANMA, :WOOPER, :QUAGSIRE, :ESPEON, :UMBREON, :MURKROW, :SLOWKING, :WOBBUFFET, :GIRAFARIG, :PINECO, :FORRETRESS, :DUNSPARCE, :GLIGAR, :STEELIX, :SNUBBULL, :GRANBULL, :QWILFISH, :SCIZOR, :SHUCKLE, :HERACROSS, :SNEASEL, :TEDDIURSA, :URSARING, :SLUGMA, :MAGCARGO, :SWINUB, :PILOSWINE, :CORSOLA, :REMORAID, :OCTILLERY, :DELIBIRD, :MANTINE, :SKARMORY, :HOUNDOUR, :HOUNDOOM, :KINGDRA, :PHANPY, :DONPHAN, :PORYGON2, :STANTLER, :SMEARGLE, :TYROGUE, :HITMONTOP, :SMOOCHUM, :ELEKID, :MAGBY, :MILTANK, :BLISSEY, :LARVITAR, :PUPITAR, :TYRANITAR]
	
  @power_activation = false
  command = 0
  loop do
    command = pbMessage(_INTL("What do you want to do?"),[
       _INTL("Open YouTube"),
       _INTL("Open Tumblr"),
       _INTL("Magic Poké Ball"),
       _INTL("Download a Porygon!"),
       _INTL("Keyboard Warrior: The Game"),
       _INTL("Summon the Wild Pokémon!"),
       _INTL("PokéGacha"),
       _INTL("Turn Off")
       ],-1,nil,command)
    case command
    when 0
      system("start https://www.youtube.com/@MaeBug1990")  # Replace with the desired URL
    when 1
      system("start https://www.tumblr.com/blog/maebug1990")
    when 2
      magic_poke_ball_response = magic_poke_ball_responses.sample
      pbMessage(_INTL("Magic Poké Ball says: {1}", magic_poke_ball_response))
    when 3
      random_pokemon = kanto_pokemon_species.sample
      other_random_pokemon = johto_pokemon_species.sample
      porygon = Pokemon.new(:PORYGON, 5)
      other_pokemon = Pokemon.new(random_pokemon, 1)
      another_pokemon = Pokemon.new(other_random_pokemon, 1)
	  porygon.iv = 31
	  porygon.ability = another_pokemon.ability
	  porygon.moves = another_pokemon.moves
	  porygon.item = :UPGRADE
      pbAddPokemonSilent(porygon)
      pbMessage(_INTL("Porygon copied {1} and {2}'s attributes!", random_pokemon.to_s.capitalize, other_random_pokemon.to_s.capitalize))
    when 4
      pbButtonPressMinigame
    when 5
      ran_pkmn = pkmn_species.sample
      wildpkmn = Pokemon.new(ran_pkmn, 1)
	  wildpkmn.iv = 31
setBattleRule("2v1")
setBattleRule("cannotRun")
setBattleRule("disablePokeBalls")
setBattleRule("battleIntroText", "{1} was summoned!")
WildBattle.start(wildpkmn)
    when 6
      pgPokeGacha
    else
      break
    end
  end
end

def pbButtonPressMinigame
  pbMessage(_INTL("Press any button as many times as you can in 6 seconds!"))
  count = 0
  start_time = Time.now
  while Time.now - start_time < 6
    Input.update
    if Input.trigger?(Input::C) || Input.trigger?(Input::B) || Input.trigger?(Input::A) || Input.trigger?(Input::X) || Input.trigger?(Input::Y) || Input.trigger?(Input::Z) || Input.trigger?(Input::L) || Input.trigger?(Input::R) || Input.trigger?(Input::UP) || Input.trigger?(Input::DOWN) || Input.trigger?(Input::LEFT) || Input.trigger?(Input::RIGHT)
      count += 1
    end
  end
  pbMessage(_INTL("Time's up! You Smashed {1} keys!", count))
end
