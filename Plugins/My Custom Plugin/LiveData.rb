#===============================================================================
# Stores the schema used to translate a pastebin link into data.
#===============================================================================
module LivePKEvent
  SCHEMA = {
	"Species"          => [:species,        "e",   :Species],
    "Form"             => [:form,           "v"],
    "Gender"           => [:gender,         "e",   {"M" => 0, "m" => 0, "Male" => 0, "male" => 0, "0" => 0,
                                                    "F" => 1, "f" => 1, "Female" => 1, "female" => 1, "1" => 1}],
    "AbilityIndex"     => [:ability_index,  "u"],
    "Moves"            => [:moves,          "*e",  :Move],
    "Item"             => [:item,           "e",   :Item],
    "Nature"           => [:nature,         "e",   :Nature],
    "IV"               => [:iv,             "uUUUUU"],
    "EV"               => [:ev,             "uUUUUU"],
    "Shiny"            => [:shiny,          "b"],
	"SuperShiny"       => [:super_shiny,    "b"],
    "Memento"          => [:memento,        "e",   :Ribbon],
    "Scale"            => [:scale,          "u"],
  }
end

#===============================================================================
# Reads a pastebin URL to acquire data over the internet.
#===============================================================================
def pbLoadLivePKData
  lineno = 1
  species = [nil, 0]
  pkmn_data = {}
  if nil_or_empty?(Settings::LIVE_EVENT_URL)
    return species, pkmn_data
  end
  schema = LivePKEvent::SCHEMA
  data = pbDownloadToString(Settings::LIVE_EVENT_URL)

  data.each_line do |line|
    if lineno == 1 && line[0].ord == 0xEF && line[1].ord == 0xBB && line[2].ord == 0xBF
      line = line[3, line.length - 3]
    end
    line.force_encoding(Encoding::UTF_8)
    line = Compiler.prepline(line)
    FileLineData.setLine(line, lineno) if !line[/^\#/] && !line[/^\s*$/]
    next if !line[/^\s*(\w+)\s*=\s*(.*)$/]
    key = $~[1]
    property_value = Compiler.get_csv_record($~[2], schema[key])
    if ["IV", "EV"].include?(key)
      property_value = property_value.compact!
      property_value = property_value.first if property_value.length < 6
    end
	case key
	when "Species" then species[0] = property_value
	when "Form"    then species[1] = property_value
	else
	    pkmn_data[schema[key][0]] = property_value
	end
    lineno += 1
  end
  
  return species, pkmn_data
end


#===============================================================================
# Settings.
#===============================================================================
module Settings
  #-----------------------------------------------------------------------------
  # Pastebin URL for online raid distributions. Enter your URL in the string.
  #-----------------------------------------------------------------------------
  LIVE_EVENT_URL = "https://pastebin.com/raw/n4in5hv4"
end



#===============================================================================
class WildBattleSpecial
  def self.start(pkmn = {}, can_override: false)
	#---------------------------------------------------------------------------
    # Checks for Pastebin data.
	if !pkmn.is_a?(Pokemon)
	    species, pkmn_data = pbLoadLivePKData
		  setBattleRule("editWildPokemon", pkmn_data)
          pkmn = GameData::Species.get_species_form(*species).id
	end
	#---------------------------------------------------------------------------
    foe_party = WildBattle.generate_foes(pkmn)
    # Potentially call a different WildBattle.start-type method instead (for
    # roaming Pokémon, Safari battles, Bug Contest battles)
    if foe_party.length == 1 && can_override
      handled = [nil]
      EventHandlers.trigger(:on_calling_wild_battle, foe_party[0], handled)
      return handled[0] if !handled[0].nil?
    end
    # Perform the battle
    outcome = WildBattle.start_core(*foe_party)
    # Used by the Poké Radar to update/break the chain
    if foe_party.length == 1 && can_override
      EventHandlers.trigger(:on_wild_battle_end, foe_party[0].species, foe_party[0].level, outcome)
    end
    # Return false if the player lost or drew the battle, and true if any other result
    return outcome != 2 && outcome != 5
  end
end