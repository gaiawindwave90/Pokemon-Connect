###################################################################################################
#Pokémon File Reciever
#By MaeBug
#Credit me if used!
###################################################################################################
class PokemonFileGift
  def pbStartScene
    @sprites = {}
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99999
    @sprites["background"] = IconSprite.new(@viewport)
    @sprites["background"].setBitmap("Graphics/UI/fileReciverbg")
    pbFadeInAndShow(@sprites) { pbUpdate }
  pbMessage(_INTL("Searching for a file.\nPlease wait..."))
  pbWait(0.5)
   # Rookidee
    if FileTest.exist?("FileReciever/Rookidee1.png")
      if $game_switches[201]
       pbMessage(_INTL("You already got the gift."))
       else
       pbMessage(_INTL("A file has been detected!"))
       p = Pokemon.new(:ROOKIDEE, 5)
       p.item = :AURAWING
       p.nature = :BOLD
       p.shiny = true
       p.obtain_method  = 4
       p.obtain_text  = "File Reciever Gift"
       p.specialtext  = "Obtained as a gift." if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       p.zeopower = :GENEROSITY if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       p.hiddenPowerType = :STELLAR
       p.hiddenPowerBase = 145
       p.hiddenPowerAccuracy = 0
       p.learn_move(:HIDDENPOWER2)
       p.learn_move(:HAPPYHOUR)
       p.learn_move(:STEELWING)
       p.poke_ball = :CHERISHBALL
       p.iv[:HP]              = 31
       p.iv[:ATTACK]          = 31
       p.iv[:DEFENSE]         = 31
       p.iv[:SPECIAL_ATTACK]  = 31
       p.iv[:SPECIAL_DEFENSE] = 31
       p.iv[:SPEED]           = 31
	   p.calc_stats
	   pbAddPokemon(p)
       $game_switches[201] = true
     end
    # Shiny Egg Gift 1
      elsif FileTest.exist?("FileReciever/SecretEgg.png")
      if $game_switches[202]
       pbMessage(_INTL("You already got the gift."))
       else
       pbMessage(_INTL("A file has been detected!"))
       pbGenerateEgg(:BUIZEL) if $player.male?
       pbGenerateEgg(:MARILL) if $player.female?
       egg=$player.last_party
       egg.ability_index = 2
       egg.obtain_method  = 4
       egg.makeMale if $player.male?
       egg.makeFemale if $player.female?
       egg.obtain_text  = "File Reciever Gift"
       egg.specialtext  = "Obtained as a gift." if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       egg.zeopower = :LOYALTY if PluginManager.installed?("MaeBug's Zeo Power Plugin") && $player.female?
       egg.zeopower = :COURAGE if PluginManager.installed?("MaeBug's Zeo Power Plugin") && $player.male?
       egg.learn_move(:HAPPYHOUR)
       egg.shiny = true
       egg.iv[:HP]              = 31
       egg.iv[:ATTACK]          = 31
       egg.iv[:DEFENSE]         = 31
       egg.iv[:SPECIAL_ATTACK]  = 31
       egg.iv[:SPECIAL_DEFENSE] = 31
       egg.iv[:SPEED]           = 31
	   egg.calc_stats
       pbMessage(_INTL("{1} obtained a secret egg!", $player.name))
       $game_switches[202] = true
     end
    # Aqua!
    elsif FileTest.exist?("FileReciever/Aqua.png")
      if $game_switches[203]
       pbMessage(_INTL("You already got the gift."))
       else
       pbMessage(_INTL("A file has been detected!"))
       p = Pokemon.new(:MEW, 5)
       p.item = :PPMAX
       p.nature = :MODEST
       p.shiny = true
       p.obtain_method  = 4
       p.obtain_text  = "File Reciever Gift"
       p.specialtext  = "Obtained as a gift." if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       p.learn_move(:WATERPULSE)
       p.learn_move(:ICEBEAM)
       p.learn_move(:PSYCHIC)
       p.learn_move(:HOLDBACK)
       p.poke_ball = :CHERISHBALL
       p.zeopower = :JUSTICE if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       p.iv[:HP]              = 31
       p.iv[:ATTACK]          = 31
       p.iv[:DEFENSE]         = 31
       p.iv[:SPECIAL_ATTACK]  = 31
       p.iv[:SPECIAL_DEFENSE] = 31
       p.iv[:SPEED]           = 31
	   p.calc_stats
	   pbAddPokemon(p)
       $game_switches[203] = true
     end
    # Shiny Egg Gift 2
      elsif FileTest.exist?("FileReciever/SecretEgg2.png")
      if $game_switches[204]
       pbMessage(_INTL("You already got the gift."))
       else
       pbMessage(_INTL("A file has been detected!"))
       pbGenerateEgg(:PICHU) if $player.male?
       pbGenerateEgg(:EEVEE) if $player.female?
       egg=$player.last_party
       egg.ability_index = 2
       egg.obtain_method  = 4
       egg.makeMale if $player.male?
       egg.makeFemale if $player.female?
       egg.obtain_text  = "File Reciever Gift"
       egg.specialtext  = "Obtained as a gift." if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       egg.zeopower = :RESPECT if PluginManager.installed?("MaeBug's Zeo Power Plugin") && $player.female?
       egg.zeopower = :COMPASSION if PluginManager.installed?("MaeBug's Zeo Power Plugin") && $player.male?
       egg.learn_move(:HAPPYHOUR)
       egg.learn_move(:SING)
       egg.learn_move(:PRESENT)
       egg.learn_move(:EXTREMESPEED)
       egg.shiny = true
       egg.iv[:HP]              = 31
       egg.iv[:ATTACK]          = 31
       egg.iv[:DEFENSE]         = 31
       egg.iv[:SPECIAL_ATTACK]  = 31
       egg.iv[:SPECIAL_DEFENSE] = 31
       egg.iv[:SPEED]           = 31
	   egg.calc_stats
       pbMessage(_INTL("{1} obtained a secret egg!", $player.name))
       $game_switches[204] = true
     end
    # Pikachu
      elsif FileTest.exist?("FileReciever/PikaPikaPika.png")
      if $game_switches[205]
       pbMessage(_INTL("You already got the gift."))
       else
       pbMessage(_INTL("A file has been detected!"))
       p = Pokemon.new(:PIKACHU, 5)
       p.item = :COMETSHARD
       p.shiny = false
       p.obtain_method  = 4
       p.obtain_text  = "File Reciever Gift"
       p.specialtext  = "Obtained as a gift."
	   p.zeopower = :HONESTY if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       p.learn_move(:CELEBRATE) if $player.male?
       p.learn_move(:HOLDHANDS) if $player.female?
       p.learn_move(:EXTREMESPEED)
       p.learn_move(:VOLTTACKLE)
       p.learn_move(:PRESENT)
       p.poke_ball = :CHERISHBALL
	   p.calc_stats
	   pbAddPokemon(p)
       $game_switches[205] = true
     end
    # Master Ball
      elsif FileTest.exist?("FileReciever/MB.png")
      if $game_switches[206]
       pbMessage(_INTL("You already got the gift."))
       else
       pbMessage(_INTL("A file has been detected!"))
       pbReceiveItem(:MASTERBALL)
       $game_switches[206] = true
     end
    # Legendary Beasts
      elsif FileTest.exist?("FileReciever/Beasts1.png")
      if $game_switches[207]
       pbMessage(_INTL("You already got the gift."))
       else
       pbMessage(_INTL("A file has been detected!"))
    ## Raikou, Customized
       rai = Pokemon.new(:RAIKOU, 45)
       rai.item = :GOLDBOTTLECAP
       rai.shiny = true
       rai.learn_move(:OMEGASTORM)
       rai.learn_move(:HOLDBACK)
       rai.learn_move(:FLASHPULSE)
       rai.learn_move(:EXTREMESPEED)
       rai.poke_ball = :CHERISHBALL
       rai.hiddenPowerType = :ELECTRIC
       rai.hiddenPowerBase = 100
       rai.hiddenPowerAccuracy = 100
       rai.obtain_method  = 4
       rai.zeopower = :SELFCONTROL if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       rai.obtain_text  = "A distant island"
       rai.specialtext  = "It's the legendary Pokémon!\nLet's take it to Oblivion Forest!" if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       rai.iv[:HP]              = 31
       rai.iv[:ATTACK]          = 31
       rai.iv[:DEFENSE]         = 31
       rai.iv[:SPECIAL_ATTACK]  = 31
       rai.iv[:SPECIAL_DEFENSE] = 31
       rai.iv[:SPEED]           = 31
       rai.nature = :MODEST
	   rai.calc_stats
	   pbAddPokemon(rai)
    ## Entei, Customized
       ent = Pokemon.new(:ENTEI, 45)
       ent.item = :GOLDBOTTLECAP
       ent.shiny = true
       ent.learn_move(:NERFBOMB)
       ent.learn_move(:HOLDBACK)
       ent.learn_move(:CRUISEELROY)
       ent.learn_move(:EXTREMESPEED)
       ent.poke_ball = :CHERISHBALL
       ent.obtain_method  = 4
       ent.hiddenPowerType = :FIRE
       ent.hiddenPowerBase = 100
       ent.hiddenPowerAccuracy = 100
       ent.zeopower = :SELFCONTROL if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       ent.obtain_text  = "A distant island"
       ent.specialtext  = "It's the legendary Pokémon!\nLet's take it to Oblivion Forest!" if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       ent.iv[:HP]              = 31
       ent.iv[:ATTACK]          = 31
       ent.iv[:DEFENSE]         = 31
       ent.iv[:SPECIAL_ATTACK]  = 31
       ent.iv[:SPECIAL_DEFENSE] = 31
       ent.iv[:SPEED]           = 31
       ent.nature = :ADAMANT
	   ent.calc_stats
	   pbAddPokemon(ent)
    ## Suicune, Customized
       sui = Pokemon.new(:SUICUNE, 45)
       sui.item = :GOLDBOTTLECAP
       sui.shiny = true
       sui.learn_move(:RISINGWAVES)
       sui.learn_move(:HOLDBACK)
       sui.learn_move(:AURORAPULSE)
       sui.learn_move(:EXTREMESPEED)
       sui.poke_ball = :CHERISHBALL
       sui.obtain_method  = 4
       sui.hiddenPowerType = :WATER
       sui.hiddenPowerBase = 100
       sui.hiddenPowerAccuracy = 100
       sui.zeopower = :SELFCONTROL if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       sui.obtain_text  = "A distant island"
       sui.specialtext  = "It's the legendary Pokémon!\nLet's take it to Oblivion Forest!" if PluginManager.installed?("MaeBug's Zeo Power Plugin")
       sui.iv[:HP]              = 31
       sui.iv[:ATTACK]          = 31
       sui.iv[:DEFENSE]         = 31
       sui.iv[:SPECIAL_ATTACK]  = 31
       sui.iv[:SPECIAL_DEFENSE] = 31
       sui.iv[:SPEED]           = 31
       sui.nature = :HARDY
	   sui.calc_stats
	   pbAddPokemon(sui)
       $game_switches[207] = true
     end
    ### You can add your things to recieve!
else
pbMessage(_INTL("There are no files found."))
  end
end

def pbUpdate
pbUpdateSpriteHash(@sprites)
end

def pbEndScene
    pbFadeOutAndHide(@sprites) { pbUpdate }
    pbDisposeSpriteHash(@sprites)
    @viewport.dispose
  end
###############
end

class GiftFileStart
  def initialize(scene)
    @scene = scene
  end
  
def pbStartScreen
  @scene.pbStartScene
  @scene.pbEndScene
end
end

def pbRecieve
pbFadeOutIn do
scene = PokemonFileGift.new
screen = GiftFileStart.new(scene)
screen.pbStartScreen
end
end