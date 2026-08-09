#===============================================================================
# * Show Species Introdution - by Maebug, Original by FL (Credits to them will be apreciated)
#===============================================================================
#
# To call it, use showSpeciesIntro(specie,complement) where the specie is
# the species number and complement is an optional string complement (like
# "f" or "_3") to show other sprites like the female one or the other 
# forms ones.
# Ex: 'pbShowSpecies(:CHAEMANDER)' shows Charmander, 
# 'pbShowSpeciesIntro(:CHIKORITA)' shows Chikorita and 
# 'pbShowSpeciesIntro(:SHELLOS)' shows Shellos in East Sea form.
#
#=============================================================================== 
 def pbShowSpecies (specie, complement = "")
  monster = (@specie == "Getalong") ? "Time Shifter" : (@specie == "Botamon") ? "Digimon" : (@specie == "I.R.") ? "Software" : "Pokémon"
  name = @specie.species_data.name
  kind = @specie.species_data.category
  $player.pokedex.set_seen(@specie)
  battlername = sprintf("Graphics/Pokemon/Front/%s",@specie,@complement)
  shinybattlername = sprintf("Graphics/Pokemon/Front shiny/%s",@specie,@complement)
  bitmap = pbResolveBitmap(battlername)
  if bitmap
  iconwindow = PictureWindow.new(bitmap)
      iconwindow.x=(Graphics.width/2)-(iconwindow.width/2)
      iconwindow.y=((Graphics.height-96)/2)-(iconwindow.height/2)
      Pokemon.play_cry(@specie)
      pbMessage(_INTL("{1}. {2} (3).",name,kind,monster))
      iconwindow.dispose
  end
  end