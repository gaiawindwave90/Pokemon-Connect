# Modified from FlipelyFlip's Password Gift by TheShinyMew
#-----------------------------------------------------------------------------
# To use a script, call "Scene_WonderZonePasswordSystem.new"
#=============================================================================
module WonderPassword
Switches = {
# "Password" => switch_id
"PWOEID" => 227,
"SNIOIT" => 228,
"SLAKWE" => 229,
"NKOPIU" => 230,
"OSURTY" => 231,
"MKSIUW" => 232,
"RTYGDF" => 233,
"PWOEIF" => 234,
"TDGYUH" => 235,
"FGKJDI" => 236,
"OPIUJE" => 237,
"OEIRUW" => 238,
"NJIUSY" => 239,
"EORIWE" => 240,
"DKERTY" => 244,
"DKERTX" => 245,
"DKERTZ" => 246,
"ERDFGS" => 247
}
end

class Scene_WonderZonePasswordSystem
  def initialize(minlength = 1, maxlength = 6)
    enterPassword(minlength, maxlength)
  end

  def enterPassword(minlength, maxlength)
    password = pbEnterText(_INTL("Enter the password"),minlength,maxlength)
    if password.scan(/\r/) == ["\r"]
      slicing = password.size - 1
      password.slice!(slicing)
    end

    if WonderPassword::Switches.include?(password)
      if $game_switches[WonderPassword::Switches[password]]
        pbMessage(_INTL("You've already a activated the switch."))
      else
        pbMessage(_INTL("Switching activated.\nA Pokémon appeared in the Wonder Zone."))
        $game_switches[WonderPassword::Switches[password]] = true
      end
    else
      pbMessage(_INTL("The password you entered is incorrect."))
    end
  end
  end