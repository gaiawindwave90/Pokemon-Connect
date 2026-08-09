#===============================================================================
# Picking up a ball containing a Pokémon found on the ground (will send to storage if party is full)
#===============================================================================
def PkmnBall(pkmn, level = 1, see_form = true)
  return false if !pkmn
  if pbBoxesFull?
    pbMessage(_INTL("There's no more room for Pokémon!") + "\1")
    pbMessage(_INTL("The Pokémon Boxes are full and can't accept any more!"))
    return false
  end
  pkmn = Pokemon.new(pkmn, level) if !pkmn.is_a?(Pokemon)
  species_name = pkmn.speciesName
  pbMessage(_INTL("You found \\c[1]{1}\\c[0]!", species_name) + "\\me[Pkmn get]\\wtnp[80]")
  # Shows the Nickname of a Pokémon
  if pkmn.nicknamed?
  pbMessage(_INTL("It was nicknamed \"{1}\"!", pkmn.name))
  end
  was_owned = $player.owned?(pkmn.species)
  $player.pokedex.set_seen(pkmn.species)
  $player.pokedex.set_owned(pkmn.species)
  $player.pokedex.register(pkmn) if see_form
  # Show Pokédex entry for new species if it hasn't been owned before
  if Settings::SHOW_NEW_SPECIES_POKEDEX_ENTRY_MORE_OFTEN && see_form && !was_owned &&
     $player.has_pokedex && $player.pokedex.species_in_unlocked_dex?(pkmn.species)
    pbMessage(_INTL("{1}'s data was added to the Pokédex.", species_name))
    $player.pokedex.register_last_seen(pkmn)
    pbFadeOutIn do
      scene = PokemonPokedexInfo_Scene.new
      screen = PokemonPokedexInfoScreen.new(scene)
      screen.pbDexEntry(pkmn.species)
    end
  end
  # Nickname and add the Pokémon
if pkmn.nicknamed?
  pbStorePokemon(pkmn)
  else
  pbNicknameAndStore(pkmn)
  end
  return true
end

def PkmnBallSilent(pkmn, level = 1, see_form = true)
  return false if !pkmn || pbBoxesFull?
  pkmn = Pokemon.new(pkmn, level) if !pkmn.is_a?(Pokemon)
  $player.pokedex.set_seen(pkmn.species)
  $player.pokedex.set_owned(pkmn.species)
  $player.pokedex.register(pkmn) if see_form
  pkmn.record_first_moves
  if $player.party_full?
    $PokemonStorage.pbStoreCaught(pkmn)
  else
    $player.party[$player.party.length] = pkmn
  end
  return true
end

#===============================================================================
# Picking up a ball containing a Pokémon found on the ground (can only add to party)
#===============================================================================
def PkmnBallParty(pkmn, level = 1, see_form = true)
  return false if !pkmn || $player.party_full?
  pkmn = Pokemon.new(pkmn, level) if !pkmn.is_a?(Pokemon)
  species_name = pkmn.speciesName
  pbMessage(_INTL("You found \\c[1]{1}\\c[0]!", species_name) + "\\me[Pkmn get]\\wtnp[80]")
  # Shows the Nickname of a Pokémon
  if pkmn.nicknamed?
  pbMessage(_INTL("It was nicknamed \"{1}\"!", pkmn.name))
  end
  was_owned = $player.owned?(pkmn.species)
  $player.pokedex.set_seen(pkmn.species)
  $player.pokedex.set_owned(pkmn.species)
  $player.pokedex.register(pkmn) if see_form
  # Show Pokédex entry for new species if it hasn't been owned before
  if Settings::SHOW_NEW_SPECIES_POKEDEX_ENTRY_MORE_OFTEN && see_form && !was_owned &&
     $player.has_pokedex && $player.pokedex.species_in_unlocked_dex?(pkmn.species)
    pbMessage(_INTL("{1}'s data was added to the Pokédex.", species_name))
    $player.pokedex.register_last_seen(pkmn)
    pbFadeOutIn do
      scene = PokemonPokedexInfo_Scene.new
      screen = PokemonPokedexInfoScreen.new(scene)
      screen.pbDexEntry(pkmn.species)
    end
  end
  # Nickname and add the Pokémon
if pkmn.nicknamed?
  pbStorePokemon(pkmn)
  else
  pbNicknameAndStore(pkmn)
  end
  return true
end

def PkmnBallPartySilent(pkmn, level = nil, see_form = true)
  return false if !pkmn || $player.party_full?
  pkmn = Pokemon.new(pkmn, level) if !pkmn.is_a?(Pokemon)
  $player.pokedex.register(pkmn) if see_form
  $player.pokedex.set_owned(pkmn.species)
  pkmn.record_first_moves
  $player.party[$player.party.length] = pkmn
  return true
end

def PkmnBallForeign(pkmn, level = 1, owner_name = nil, nickname = nil, owner_gender = 0, see_form = true)
  return false if !pkmn || $player.party_full?
  pkmn = Pokemon.new(pkmn, level) if !pkmn.is_a?(Pokemon)
  pkmn.owner = Pokemon::Owner.new_foreign(owner_name || "", owner_gender)
  pkmn.name = nickname[0, Pokemon::MAX_NAME_SIZE] if !nil_or_empty?(nickname)
  pkmn.calc_stats
  if owner_name
  pbMessage(_INTL("You found \\c[1]{1}'s {2}\\c[0]!", owner_name, species_name) + "\\me[Pkmn get]\\wtnp[80]")
  # Shows the Nickname of a Pokémon
  if pkmn.nicknamed?
  pbMessage(_INTL("It was nicknamed \"{1}\"!", pkmn.name))
  end
  else
  pbMessage(_INTL("You found \\c[1]{1}\\c[0]!", species_name) + "\\me[Pkmn get]\\wtnp[80]")
  end
  was_owned = $player.owned?(pkmn.species)
  $player.pokedex.set_seen(pkmn.species)
  $player.pokedex.set_owned(pkmn.species)
  $player.pokedex.register(pkmn) if see_form
  # Show Pokédex entry for new species if it hasn't been owned before
  if Settings::SHOW_NEW_SPECIES_POKEDEX_ENTRY_MORE_OFTEN && see_form && !was_owned &&
     $player.has_pokedex && $player.pokedex.species_in_unlocked_dex?(pkmn.species)
    pbMessage(_INTL("The Pokémon's data was added to the Pokédex."))
    $player.pokedex.register_last_seen(pkmn)
    pbFadeOutIn do
      scene = PokemonPokedexInfo_Scene.new
      screen = PokemonPokedexInfoScreen.new(scene)
      screen.pbDexEntry(pkmn.species)
    end
  end
  # Add the Pokémon
  pbStorePokemon(pkmn)
  return true
end

#===============================================================================
# Lets a Pokémon join your party (will send to storage if party is full)
#===============================================================================
def pbPokemonJoinParty(pkmn, level = 1, see_form = true)
  return false if !pkmn
  if pbBoxesFull?
    pbMessage(_INTL("There's no more room for Pokémon!") + "\1")
    pbMessage(_INTL("The Pokémon Boxes are full and can't accept any more!"))
    return false
  end
  pkmn = Pokemon.new(pkmn, level) if !pkmn.is_a?(Pokemon)
  species_name = pkmn.speciesName
  pbMessage(_INTL("{1} joined {2}'s team!", species_name, $player.name) + "\\me[Pkmn get]\\wtnp[80]")
  was_owned = $player.owned?(pkmn.species)
  $player.pokedex.set_seen(pkmn.species)
  $player.pokedex.set_owned(pkmn.species)
  $player.pokedex.register(pkmn) if see_form
  # Show Pokédex entry for new species if it hasn't been owned before
  if Settings::SHOW_NEW_SPECIES_POKEDEX_ENTRY_MORE_OFTEN && see_form && !was_owned &&
     $player.has_pokedex && $player.pokedex.species_in_unlocked_dex?(pkmn.species)
    pbMessage(_INTL("{1}'s data was added to the Pokédex.", species_name))
    $player.pokedex.register_last_seen(pkmn)
    pbFadeOutIn do
      scene = PokemonPokedexInfo_Scene.new
      screen = PokemonPokedexInfoScreen.new(scene)
      screen.pbDexEntry(pkmn.species)
    end
  end
  # Nickname and add the Pokémon
if pkmn.nicknamed?
  pbStorePokemon(pkmn)
  else
  pbNicknameAndStore(pkmn)
  end
  return true
end

#-------------------------------------------------------------------------------
#-------------------------------------------------------------------------------
GameData::Evolution.register({
  :id            => :SpAtkGreaterThanAtk,   # Minun 1
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.level >= parameter && pkmn.spatk > pkmn.attack
  }
})

GameData::Evolution.register({
  :id            => :AtkGreaterThanSpAtk,   # Plusle 1
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.level >= parameter && pkmn.attack > pkmn.spatk
  }
})

GameData::Evolution.register({
  :id            => :AtkSpAtkEqual,   # Other
  :parameter     => Integer,
  :level_up_proc => proc { |pkmn, parameter|
    next pkmn.level >= parameter && pkmn.attack == pkmn.spatk
  }
})
#-------------------------------------------------------------------------------
# Gets colors related to each type. Used by certain animations.
#-------------------------------------------------------------------------------
def pbGetTypeColors(type)
  case type
  when :NORMAL   then outline = [216, 216, 192]; bg = [168, 168, 120]
  when :FIGHTING then outline = [240, 128, 48];  bg = [192, 48, 40]
  when :FLYING   then outline = [200, 192, 248]; bg = [168, 144, 240]
  when :POISON   then outline = [216, 128, 184]; bg = [160, 64, 160]
  when :GROUND   then outline = [248, 248, 120]; bg = [224, 192, 104]
  when :ROCK     then outline = [224, 192, 104]; bg = [184, 160, 56]
  when :BUG      then outline = [216, 224, 48];  bg = [168, 184, 32]
  when :GHOST    then outline = [168, 144, 240]; bg = [112, 88, 152]
  when :STEEL    then outline = [216, 216, 192]; bg = [184, 184, 208]
  when :FIRE     then outline = [248, 208, 48];  bg = [240, 128, 48]
  when :WATER    then outline = [152, 216, 216]; bg = [104, 144, 240]
  when :GRASS    then outline = [192, 248, 96];  bg = [120, 200, 80]
  when :ELECTRIC then outline = [248, 248, 120]; bg = [248, 208, 48]
  when :PSYCHIC  then outline = [248, 192, 176]; bg = [248, 88, 136]
  when :ICE      then outline = [208, 248, 232]; bg = [152, 216, 216]
  when :DRAGON   then outline = [184, 160, 248]; bg = [112, 56, 248]
  when :DARK     then outline = [168, 168, 120]; bg = [112, 88, 72]
  when :FAIRY    then outline = [248, 216, 224]; bg = [240, 168, 176]
  when :COSMIC    then outline = [203, 177, 248]; bg = [159, 124, 240]
  when :NUCLEAR    then outline = [164, 255, 74]; bg = [127, 212, 42]
  else                outline = [255, 255, 255]; bg = [200, 200, 200]
  end
  return outline, bg
end
 
 def QuickSave
     $game_temp.begun_new_game = false
      pbSEPlay("GUI save choice")
      if Game.save
        pbMessage("\\se[]" + _INTL("{1} saved the game.", $player.name) + "\\me[GUI save game]\\wtnp[20]")
        ret = true
      else
        pbMessage("\\se[]" + _INTL("Save failed.") + "\\wtnp[30]")
        ret = false
      end
 end 

def pbForceEvo(pokemon)
  evolutions = getEvolvedSpecies(pokemon)
  return false if evolutions.empty?
  newspecies = evolutions[rand(evolutions.length - 1)][0]
  return false if newspecies == nil
  evo = PokemonEvolutionScene.new
  evo.pbStartScreen(pokemon, newspecies)
  evo.pbEvolution
  evo.pbEndScreen
  return true
end

def pbForceDevo(pokemon)
  evolution = getDevolvedSpecies(pokemon)
  return false if evolution == pokemon.species
  evo = PokemonEvolutionScene.new
  evo.pbStartScreen(pokemon, evolution)
  evo.pbEvolution
  evo.pbEndScreen
  return true
end

def getEvolvedSpecies(pokemon)
  return GameData::Species.get(pokemon.species).get_evolutions(true)
end

def getDevolvedSpecies(pokemon)
    return GameData::Species.get(pokemon.species).get_previous_species
end

 # Gives you a nice quick start! (Demo Only)
def pbQuickStart
pbChangePlayer(2)
pbTrainerName("MaeBug")
       ent = Pokemon.new(:EEVEE, 20)
       ent.item = :SITRUSBERRY
       ent.nature = :HARDY
       ent.obtain_text  = "Quick Start"
       ent.learn_move(:EXTREMESPEED)
	   ent.calc_stats
	   pbAddPokemonSilent(ent)
$bag.add(:ULTRABALL,25)
$player.money=999999
$player.has_pokegear = true
$player.has_running_shoes = true
$PokemonSystem.textinput == 1
$player.has_box_link = true
$player.has_exp_all = true
for i in 0...16
  $player.badges[i] = true
end
$DEBUG=true
end

#===============================================================================
# Warp Player easily
#===============================================================================
def warpPlayer(mapid, x, y, dir)
  pbFadeOutIn do
    $game_temp.player_new_map_id    = mapid
    $game_temp.player_new_x         = x
    $game_temp.player_new_y         = y
    $game_temp.player_new_direction = dir
    pbDismountBike
    $scene.transfer_player
    $game_map.autoplay
    $game_map.refresh
    yield if block_given?
    pbWait(0.25)
  end
  pbEraseEscapePoint
end

#warpPlayer(7, 27, 12, 6) #transports to Celedon City


#===============================================================================
# Warp Player from map easily
#===============================================================================
def pbCanWarp?(pkmn = nil, show_messages = false)
  if !$game_player.can_map_transfer_with_follower?
    pbMessage(_INTL("It can't be used when you have someone with you.")) if show_messages
    return false
  end
  if !$game_map.metadata&.outdoor_map
    pbMessage(_INTL("You can't use that here.")) if show_messages
    return false
  end
  return true
end

def warpFromMap
scene = PokemonRegionMap_Scene.new(-1, false)
screen = PokemonRegionMapScreen.new(scene)
ret = screen.pbStartFlyScreen
return false if !ret
$game_temp.fly_destination = ret
  if !$game_temp.fly_destination
    pbMessage(_INTL("You can't use that here."))
  end
  mapname = pbGetMapNameFromId($game_temp.fly_destination[0])
 pbMessage(_INTL("{1} warped to {2}!", $player.name, mapname))
  pbFadeOutIn do
    $game_temp.player_new_map_id    = $game_temp.fly_destination[0]
    $game_temp.player_new_x         = $game_temp.fly_destination[1]
    $game_temp.player_new_y         = $game_temp.fly_destination[2]
    $game_temp.fly_destination = nil
    $game_temp.player_new_direction = 2
    pbDismountBike
    $scene.transfer_player
    $game_map.autoplay
    $game_map.refresh
    yield if block_given?
    pbWait(0.25)
  end
  pbEraseEscapePoint
  return true
end


def irisInAndOutAnimation
viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
viewport.z = 99999
sprites = {}
sprites["tr"] = IconSprite.new(0, 0, viewport)
sprites["tr"].setBitmap(_INTL("Graphics/UI/Transitions/Common/test"))
0.upto(8) do |ii|
  sprites["tr"].zoom_x = 1 - ii/10.0
  sprites["tr"].zoom_y = 1 - ii/10.0
  sprites["tr"].x = (512.0/2)*(1 - (1 - ii/10.0))
  sprites["tr"].y = (384.0/2)*(1 - (1 - ii/10.0))
  0.upto(2) {|_| Graphics.update}
end
end


def snapToSnapShots
  t = Time.now
  filestart = t.strftime("[%Y-%m-%d] %H_%M_%S.%L")
  Graphics.screenshot("Snapshots/" + sprintf("%s.png", filestart))
  pbSEPlay("Pkmn exp full") if FileTest.audio_exist?("Audio/SE/Pkmn exp full")
end


#-------------------------------------------------------------------------------
module Input
  USE      = C
  BACK     = B
  ACTION   = A
  JUMPUP   = X
  JUMPDOWN = Y
  SPECIAL  = Z
  AUX1     = L
  AUX2     = R

  unless defined?(update_KGC_ScreenCapture)
    class << Input
      alias update_KGC_ScreenCapture update
    end
  end

  def self.update
    update_KGC_ScreenCapture
    snapToSnapShots if trigger?(Input::F8)
  end
end