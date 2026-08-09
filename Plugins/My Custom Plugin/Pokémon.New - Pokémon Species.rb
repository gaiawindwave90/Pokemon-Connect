class Pokemon
  attr_accessor :sparkle
  attr_accessor :modexp

  # Maximum length a Pokémon's nickname can be
  MAX_NAME_SIZE = 35
  
  #=============================================================================
  # Print Attributes.
  #=============================================================================
   def print_all_attributes
    echoln("Species: #{@species}")
    echoln("Forced Form: #{@forced_form}")
    echoln("Time Form Set: #{@time_form_set}")
    echoln("Experience: #{@exp}")
    echoln("Steps to Hatch: #{@steps_to_hatch}")
    echoln("HP: #{@hp}")
    echoln("Status: #{@status}")
    echoln("Status Count: #{@statusCount}")
    echoln("Shiny: #{@shiny}")
    echoln("Super Shiny: #{@super_shiny}")
    echoln("Sparkle: #{@sparkle}")

    echoln("Ability: #{@ability}")
    echoln("Abilities hash: #{getAbilityList()}")

    echoln("Ability Index: #{@ability_index}")

    move1, move2, move3, move4 = "", "", "", ""

    move1 = @moves[0].id if @moves[0]
    move2 = @moves[1].id if @moves[1]
    move3 = @moves[2].id if @moves[2]
    move4 = @moves[3].id if @moves[3]

    echoln("Moves: #{move1} #{move2} #{move3} #{move4}")
    echoln("First Moves: #{@first_moves}")
    echoln("Ribbons: #{@ribbons}")
    echoln("Cool: #{@cool}, Beauty: #{@beauty}, Cute: #{@cute}, Smart: #{@smart}, Tough: #{@tough}, Sheen: #{@sheen}")
    echoln("Pokerus: #{@pokerus}")
    echoln("Happiness: #{@happiness}")
    echoln("Poke Ball: #{@poke_ball}")
    echoln("Markings: #{@markings}")
    echoln("IV: #{@iv}")
    echoln("IV Maxed: #{@ivMaxed}")
    echoln("EV: #{@ev}")
    echoln("Total HP: #{@totalhp}, Attack: #{@attack}, Defense: #{@defense}, Sp. Attack: #{@spatk}, Sp. Defense: #{@spdef}, Speed: #{@speed}")
    echoln("Owner: #{@owner}")
    echoln("Obtain Method: #{@obtain_method}")
    echoln("Obtain Map: #{@obtain_map}")
    echoln("Obtain Text: #{@obtain_text}")
    echoln("Obtain Level: #{@obtain_level}")
    echoln("Hatched Map: #{@hatched_map}")
    echoln("Fused: #{@fused}")
    echoln("Personal ID: #{@personalID}")
    # Add other attribute print statements here
end
  
  
  #=============================================================================
  # Gender
  #=============================================================================

  # @return [0, 1, 2] this Pokémon's gender (0 = male, 1 = female, 2 = genderless)
  def gender
    if !@gender
      if species_data.single_gendered?
	  ratio = species_data.gender_ratio
        case ratio
        when :AlwaysMale   then @gender = 0
        when :AlwaysFemale then @gender = 1
        when :Genderless then @gender = 2
        else                    @gender = 3
        end
      else
        female_chance = GameData::GenderRatio.get(species_data.gender_ratio).female_chance
        @gender = ((@personalID & 0xFF) < female_chance) ? 1 : 0
      end
    end
    return @gender
  end
  
  def predict_gender(ratio)
    ratio = species_data.gender_ratio
    case ratio
    when :AlwaysMale then
      outcome_ratio = 0
    when :AlwaysFemale then
      outcome_ratio = 1
    when :Genderless then
      outcome_ratio = 2
    else
      female_chance = GameData::GenderRatio.get(species_data.gender_ratio).female_chance
      outcome_ratio = ((@personalID & 0xFF) < female_chance) ? 1 : 0
    end
  return outcome_ratio
  end

  # Sets this Pokémon's gender to a particular gender (if possible).
  # @param value [0, 1] new gender (0 = male, 1 = female, 2 = genderless)
  def gender=(value)
    return if singleGendered?
    @gender = value if value.nil? || value == 0 || value == 1 || value == 2
  end
  
  def forceMale
    @gender = 0
  end

  def forceFemale
    @gender = 1
  end

  def forceGenderless
    @gender = 2
  end

  def force_gender=(value)
    @gender = value
  end

    # Makes this Pokémon genderless.
  def makeGenderless; self.gender = 2; end
 
  # @return [Boolean] whether this Pokémon is genderless
  def genderless?; return self.gender == 2; end
  
   # @return [Boolean] whether this Pokémon is a banana
  def banana?; return self.gender == 3; end
  
  #=============================================================================
  # Sparkleness
  #=============================================================================

  # @return [Boolean] whether this Pokémon is sparkling
  def sparkle?
    return @sparkle
  end
  
 #-------------------------------------------------------------------------------------------
  
  #=============================================================================

  #=============================================================================
  # Other
  #=============================================================================
  
  # @return [String] the species name of this Pokémon
  def base_exp
    return @modexp if @modexp
    return species_data.base_exp.clone
  end
  
    def base_exp=(value)
    @modexp = value
  end
  

  #=============================================================================
  # Pokémon creation
  #=============================================================================
  # Creates a new Pokémon... Oh wow! What's that!?
  alias custom_initialize initialize  
  def initialize(*args)
    custom_initialize(*args)
    @sparkle           = false
    @modexp               = nil
  end
end