#===============================================================================
#                              Script: NameBox (ver. 4)
#                              Author: Bezier
#                              Modified by: dracrixco and DPertierra
#                              Translated by: MaeBug1990
#-------------------------------------------------------------------------------
#  Displays an auxiliary text box above the dialogue box.
#  To use it, enter the following code in a script box:
#     NameBox.load('Name')
#  Since version 4, it is recommended to pass the text using single quotes
#  to allow parsing commands. The implemented commands are:
#     NameBox.load('\PN')     # Displays the player's name
#     NameBox.load('\v[n]')   # Displays the content of variable n
#-------------------------------------------------------------------------------
# - UPDATES -
# 02/23/21 -> Version 2
#   Displays the character's name if /PN is passed as the name to display.
# 03/09/21 -> Version 3
#   Uses the same WindowSkin as the message box for the box border.
#     Credits for feedback: Pokémon Ultimate (Twitter: @Pkmn_Ultimate)
# 06/17/21 -> Version 4
#   Parses version 1 commands. Must be written with single quotes.
#     Displays the character's name if '\PN' is passed.
#     Displays the variable's value if '\v[num]' is passed, where num is the
#       number of the variable to display.
#     Credits for feedback: Ravel
#
#-------------------------------------------------------------------------------
#  Step 1: How to integrate it?
#
#  Edit the Kernel.pbMessageDisplay function in the Messages script:
#
#  Add this line approximately halfway through the function
#     (look for the comment with many # as a reference)
#  [...]
#  ########## Show text #############################
#  NameBox.show(msgwindow) # <- Add this line to display the NameBox. # msgwindow.text=text
# [...]
#
# And this other line before the function ends
# [...]
# end
#   NameBox.hide # <- Add this line to hide the NameBox along with the text box
#   return ret
# end
# [...]
#
#-------------------------------------------------------------------------------
# Step 2: How to use it?
#
# Make the change from Step 1.
# Change the name of the skin to use NAMEBOXWINSKIN (below)
#
# To use it in an event, simply call the script:
#    NameBox.load("Name")
#
# This will create a box with the text "Name" and will be displayed above the
# dialog box every time text is displayed, until it is deactivated.
#
# To deactivate it, call the script:
#    NameBox.dispose
#
# If you want to add color to a character, simply add an entry
# to the NPCCOLORS list (below) with the character's name and
# the colors for the text's base and shadow.
#
#-------------------------------------------------------------------------------
# Step 3: Compatibility (Optional)
#
# If you are using the JESS command script, which displays a similar box,
# you must edit this script instead of the Messages script so that
# all existing texts in already programmed events are compatible.
# In the same way as in Step 1, you must add the call to NameBox in the
# Kernel.pbMessageDisplay function.
# If you don't find the comment:
#     ########## Show text #############################
# you will have to look for the line:
#     msgwindow.text=text
# and call NameBox before assigning the text:
#
# [...]
# atTop=(msgwindow.y==0)
# NameBox.show(msgwindow) # <- Add this line to show the NameBox. # msgwindow.text = text
# [...]
#
# And this other line before the end of the function
# [...]
# end
#   NameBox.hide # <- Add this line to hide the NameBox along with the text box
#   return ret
# end
# [...]
#===============================================================================

module NameBox

  # Position of the NameBox on the screen
  NAMEBOX_X = 14
  NAMEBOX_Y = 228 # + 5
  NAMEBOX_Z = 999
  NAMEBOX_IN_TOP = true

  # IMPORTANTCHARACTER is intended for people who plan to use the Essentials translation system; otherwise, ignore it.
  IMPORTANTCHARACTER = {
    # "Name" = \_INTL("Name")
  }

  #CHARACTER NAMES works the same way as "IMPORTANT CHARACTER," but it focuses on common names, such as professions or roles.
  #NameBox.CHARACTERNAMES can accept a second parameter to take advantage of CHARACTERNAMES, for example, instead of having...
  # IMPORTANTCHARACTER = {
  #  "Recruit 1" = _INTL("Recruit 1")
  #  "Recruit 2" = _INTL("Recruit 2")
    # ...
  #  "Recruit N" = _INTL("Recruit N")
  #}
  #You only need
  #IMPORTANTCHARACTER = {
  #  "Recruit" = \_INTL("Recruit")
  #}


  CHARACTERNAMES = {
    # "Name" = \_INTL("Name")
  }

  # Colors associated with each character
  NPCCOLORS = {
    # "Name" => [ColorBase, Sombra]
    "Prof. Oak" => [Color.new(48,80,200), Color.new(208,208,208)],
    "Blue" => [Color.new(224,8,8), Color.new(208,208,208)]
  }

  # If this is set to true, the NPC's name box will be the same style as the chosen text box.
  # If you want to change this behavior and define a specific skin for each Name, then you need to change the following constant to false.
  USE_TEXT_WINDOW_SKIN_FOR_NAMEBOX = true

  # If USE_TEXT_WINDOW_SKIN_FOR_NAMEBOX is false, then the following skins will be used for the NPCs.
  NAMEBOX_WINDOW_SKINS_FOR_NPC = {
    "Prof. Oak" => "speech hgss 2",
    "Candela" => "speech hgss 1"
  }

  # If USE_TEXT_WINDOW_SKIN_FOR_NAMEBOX is false, and the NPC is not found in the NAMEBOX_WINDOW_SKINS_FOR_NPC hash,
# the following constant is checked: if it's true, the Text Box skin will be used as the default NameBox skin.
# If it's false, the skin defined in the DEFAULT_NAMEBOXWINSKIN constant will be used.
  USE_TEXT_WINDOW_SKIN_AS_DEFAULT = true

  # Name of the skin for the window in "Graphics/Windowskins"
  DEFAULT_NAMEBOXWINSKIN = "speech hgss 2"

# Loads the NameBox with the specified name but does not make it visible.
# It will become visible when a dialog box is displayed.

  def self.load(name, number = nil)
    @currentName = name.clone
    @currentName = IMPORTANTCHARACTER[name] if IMPORTANTCHARACTER[name]
    @currentName = CHARACTERNAMES[name] if CHARACTERNAMES[name]
    @currentName += " #{number}" if number
    # Parseo antiguo para mostrar el Name de personaje
    @currentName.gsub!(/\\pn/i,  $player.name) if $player
    # Parseo nuevo para mostrar el Name de personaje
    @currentName.gsub!(/\\[Pp][Nn]/,$player.name) if $player
    # Parsea la variable con el formato '\v[n]'
    @currentName.gsub!(/\\v\[([0-9]+)\]/i) { $game_variables[$1.to_i] }
    # Temas relacionados al genero
    @currentName.gsub!(/\\@a/i,"a") if $player&.female?
    @currentName.gsub!(/\\@a/i,"") if $player&.male?
    @currentName.gsub!(/\\@/i,"a") if $player&.female?
    @currentName.gsub!(/\\@/i,"o") if $player&.male?
    @currentName.gsub!(/\\&/i,"o") if $player&.female?
    @currentName.gsub!(/\\&/i,"a") if $player&.male?

    @namebox&.dispose
    @namebox = Window_AdvancedTextPokemon.new(@currentName)
    @namebox.visible = true

    skin = if USE_TEXT_WINDOW_SKIN_FOR_NAMEBOX
             MessageConfig.pbGetSpeechFrame
           else
             NAMEBOX_WINDOW_SKINS_FOR_NPC[@currentName] ||
               (USE_TEXT_WINDOW_SKIN_AS_DEFAULT ? MessageConfig.pbGetSpeechFrame : DEFAULT_NAMEBOXWINSKIN)
           end
    @namebox.setSkin("Graphics/Windowskins/#{skin}")

    @namebox.resizeToFit(@namebox.text, Graphics.width)
    @namebox.x = NAMEBOX_X
    @namebox.y = NAMEBOX_Y
    @namebox.z = NAMEBOX_Z if NAMEBOX_IN_TOP
    setTextColor
  end

  # Displays the NameBox (The call from Step 1 must be integrated)
  def self.show(msgwindow)
    return unless @namebox && msgwindow

    @namebox.viewport = msgwindow.viewport
    @namebox.z = msgwindow.z
    @namebox.visible = true
  end

 # Hides the NameBox but does not destroy it, so that it can be displayed alongside the next text.
  def self.hide
    @namebox.visible = false if @namebox
  end

 # Destroy the NameBox so that it is not displayed with the following text.
  def self.dispose
    @namebox&.dispose
    @namebox = nil
  end

  # Returns whether the NameBox is active
  def self.isEnabled?
    @namebox != nil
  end

  # Internal function that changes the color of the text associated with the current Name.
  def self.setTextColor
    return unless @namebox

    colors = NPCCOLORS[@currentName] || getDefaultTextColors(@namebox.windowskin)

    @namebox.baseColor = colors[0]
    @namebox.shadowColor = colors[1]

    # Es necesario actualizar el texto para que repinte con los colores nuevos
    @namebox.text = @currentName
  end
end
