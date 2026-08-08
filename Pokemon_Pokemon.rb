class Pokemon
  attr_accessor :types
  attr_accessor :evolock
  attr_accessor :imported
  attr_accessor :exported
  attr_accessor :egg_groups
  attr_accessor :egg_moves
  attr_accessor :special_moves
  attr_accessor :hiddenPowerType
  attr_accessor :hiddenPowerBase
  attr_accessor :hiddenPowerCategory
  attr_accessor :hiddenPowerAccuracy
  attr_accessor :sparkle
  attr_accessor :modexp
  attr_accessor :dexid
  attr_accessor :movetutor
  attr_accessor :egg_moves
  attr_accessor :levelmoves
  attr_accessor :basestats
  attr_accessor :bst

  # Max total HP Base Power
  HP_BASE_POWER_LIMIT = 125
  # Maximum length a Pokémon's nickname can be
  MAX_NAME_SIZE = 65
  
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
    echoln("Types: #{@types}")
    echoln("Base Stats: #{baseStats}")
    echoln("Breeding Groups: #{@egg_groups}")
    echoln("Hidden Power Type: #{@hiddenPowerType}")
    echoln("Hidden Power BP: #{@hiddenPowerBase}")
    echoln("Hidden Power Accuracy: #{@hiddenPowerAccuracy}")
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
  # Mystery Power Attributes
  #=============================================================================
  def hiddenPowerType
    return @hiddenPowerType
  end
  
  def hiddenPowerType=(value)
    @hiddenPowerType = value
  end
  
  def hiddenPowerBase
    return @hiddenPowerBase
end
  
  def hiddenPowerBase=(value)
    @hiddenPowerBase = value
  end
  
  def hiddenPowerAccuracy
    return @hiddenPowerAccuracy
  end
  
  def hiddenPowerAccuracy=(value)
    @hiddenPowerAccuracy = value
  end

  def hiddenPowerCategory=(value)
    @hiddenPowerCategory = value
  end

  #=============================================================================
  #Egg Groups
  #=============================================================================
  
  def egg_groups
    return @egg_groups if @egg_groups
    return species_data.egg_groups.clone
  end
  
  def egg_groups=(value)
    @egg_groups = value
  end

  #=============================================================================
  #Types
  #=============================================================================
  def types
  ret = species_data.types.clone
    if hasAbility?(:MULTITYPE) && !isSpecies?(:ARCEUS)
      typeArray = {
         :FIGHTING => :FISTPLATE,
         :FLYING   => :SKYPLATE,
         :POISON   => :TOXICPLATE,
         :GROUND   => :EARTHPLATE,
         :ROCK     => :STONEPLATE,
         :BUG      => :INSECTPLATE,
         :GHOST    => :SPOOKYPLATE,
         :STEEL    => :IRONPLATE,
         :FIRE     => :FLAMEPLATE,
         :WATER    => :SPLASHPLATE,
         :GRASS    => :MEADOWPLATE,
         :ELECTRIC => :ZAPPLATE,
         :PSYCHIC  => :MINDPLATE,
         :ICE      => :ICICLEPLATE,
         :DRAGON   => :DRACOPLATE,
         :DARK     => :DREADPLATE,
         :FAIRY    => :PIXIEPLATE,
         :STELLAR  => :LEGENDPLATE,
         :QMARKS   => :MYSTERYPLATE,
         :COSMIC   => :SPACEPLATE,
         :NUCLEAR   => :FISSIONPLATE
      }
    elsif hasAbility?(:RKSSYSTEM) && !isSpecies?(:SILVALLY)
      typeArray = {
         :FIGHTING => :FIGHTINGMEMORY,
         :FLYING   => :FLYINGMEMORY,
         :POISON   => :POISONMEMORY,
         :GROUND   => :GROUNDMEMORY,
         :ROCK     => :ROCKMEMORY,
         :BUG      => :BUGMEMORY,
         :GHOST    => :GHOSTMEMORY,
         :STEEL    => :STEELMEMORY,
         :FIRE     => :FIREMEMORY,
         :WATER    => :WATERMEMORY,
         :GRASS    => :GRASSMEMORY,
         :ELECTRIC => :ELECTRICMEMORY,
         :PSYCHIC  => :PSYCHICMEMORY,
         :ICE      => :ICEMEMORY,
         :DRAGON   => :DRAGONMEMORY,
         :DARK     => :DARKMEMORY,
         :FAIRY    => :FAIRYMEMORY,
         :STELLAR  => :MULTIMEMORY,
         :QMARKS    => :UNKNOWNMEMORY,
         :COSMIC    => :COSMICMEMORY,
         :NUCLEAR    => :NUCLEARMEMORY
      }
    end
    if typeArray && typeArray.length>0
      typeArray.each do |f, item|
        next if !hasItem?(item)
        if PluginManager.installed?("Multitype UI")
          ret.push(f) unless ret.include?(f)
        else
          ret = [f] unless ret.include?(f)
        end
      end
    end
    ret.uniq!
    return @types if @types
    return ret
  end
  
  def types=(value)
    @types = value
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
  
  #=============================================================================
  # Evolution Locks
  #=============================================================================

  # @return [Boolean] whether this Pokémon is evolution-locked.
  
  def evolock=(value)
    @evolock=value
  end

  def evolocked?
    if @evolock
      return @evolock
    else
      return 0
    end
  end
  
  #=============================================================================
  # Moves
  #=============================================================================
  # Includes event moves of both fused pokemon and all pre-evolutions
  # @return [Array<Symbol>] a list of this Pokemon's event moves
  def getSpecialMoveList
      return get_special_moves(self.species)
  end

  # recursive helper function for getEventMoveList
  # @return [Array<Symbol>] the event moves of given species and its pre-evolutions
  def get_special_moves(species)
    moves = SPECIAL_MOVES.fetch(species, [])
    prev_species = GameData::Species.get(species).get_previous_species
    if species.to_s == prev_species.to_s
      return moves
    end
    return get_special_moves(prev_species) | moves
  end
 #-------------------------------------------------------------------------------------------
   def getEventMoveList
      return get_event_moves(self.species)
  end

  # recursive helper function for getEventMoveList
  # @return [Array<Symbol>] the event moves of given species and its pre-evolutions
  def get_event_moves(species)
    moves = EVENT_MOVES.fetch(species, [])
    prev_species = GameData::Species.get(species).get_previous_species
    if species.to_s == prev_species.to_s
      return moves
    end
    return get_event_moves(prev_species) | moves
  end
 #-------------------------------------------------------------------------------------------

  def can_relearn_egg_move?
    return false if egg? || shadowPokemon?
    getEggMoveList.each { |m| return true if !hasMove?(m) }
    return false
  end
  
  #=============================================================================
  #=============================================================================
  #=============================================================================
  # Stat calculations
  #=============================================================================

  # @return [Hash<Integer>] this Pokémon's base stats, a hash with six key/value pairs
  def baseStats
    this_base_stats = species_data.base_stats
    ret = {}
    GameData::Stat.each_main { |s| ret[s.id] = this_base_stats[s.id] }
 x = ret.clone
     if hasAbility?(:ULTRASHIFT)
      ret[:HP]          = x[:HP] + 20
      ret[:ATTACK]          = x[:ATTACK] + 20
      ret[:DEFENSE]         = x[:DEFENSE] + 20
      ret[:SPECIAL_ATTACK]  = x[:SPECIAL_ATTACK] + 20
      ret[:SPECIAL_DEFENSE] = x[:SPECIAL_DEFENSE] + 20
      ret[:SPEED]           = x[:SPEED] + 20
    end
    return @bst if @bst
    return ret
    return x if @basestats
  end
  
  # Recalculates this Pokémon's stats.
  def calc_stats (basestat = nil)
    base_stats = basestat.is_a?(Array) ? basestat.clone : self.baseStats
    this_level = self.level
    this_IV    = self.calcIV
    # Format stat multipliers due to nature
    nature_mod = {}
    GameData::Stat.each_main { |s| nature_mod[s.id] = 100 }
    this_nature = self.nature_for_stats
    if this_nature
      this_nature.stat_changes.each { |change| nature_mod[change[0]] += change[1] }
    end
    # Calculate stats
    stats = {}
    GameData::Stat.each_main do |s|
      if s.id == :HP
        stats[s.id] = calcHP(base_stats[s.id], this_level, this_IV[s.id], @ev[s.id])
      else
        stats[s.id] = calcStat(base_stats[s.id], this_level, this_IV[s.id], @ev[s.id], nature_mod[s.id])
      end
    end
    hp_difference = stats[:HP] - @totalhp
    @totalhp = stats[:HP]
    self.hp = [@hp + hp_difference, 1].max if @hp > 0 || hp_difference > 0
    @attack  = stats[:ATTACK]
    @defense = stats[:DEFENSE]
    @spatk   = stats[:SPECIAL_ATTACK]
    @spdef   = stats[:SPECIAL_DEFENSE]
    @speed   = stats[:SPEED]
  end
  
  

  #=============================================================================
  # Status
  #=============================================================================

  # Sets the Pokémon's health.
  # @param value [Integer] new HP value
  def hp=(value)
    @hp = value.clamp(0, @totalhp)
    heal_status if @hp == 0
    @ready_to_evolve = false if @hp == 0
  end
  
  
  #=============================================================================
  # Other
  #=============================================================================
  
 def player_owned?()
    return @owner.id == trainer.id || @obtain_method == 2 || @obtain_method == 4 || self.imported?
  end

  def pkID
    return species_data.id
  end

  # @return [String] the species name of this Pokémon
  def base_exp
    return @modexp if @modexp
    return species_data.base_exp.clone
  end
  
    def base_exp=(value)
    @modexp = value
  end
  
  
    def move_tutor
    return @movetutor if @movetutor
    return species_data.tutor_moves.clone
  end
  
    def move_tutor=(value)
    @movetutor = value
  end
  
  
      def egg_moves
    return @egg_moves if @egg_moves
    return species_data.egg_moves.clone
  end
  
    def egg_moves=(value)
    @egg_moves = value
  end


  def imported
    return @imported
  end

  def imported=(value)
    @imported=value
  end

  def imported?
    if @imported
      return @imported
    else
      @imported=false
      return @imported
    end
  end

  # The core method that performs evolution checks. Needs a block given to it,
  # which will provide either a GameData::Species ID (the species to evolve
  # into) or nil (keep checking).
  # @return [Symbol, nil] the ID of the species to evolve into
  def check_evolution_internal
    return nil if egg? || shadowPokemon?
    return nil if evolock == 1
    return nil if hasItem?(:EVERSTONE)
    return nil if hasAbility?(:BATTLEBOND)
    species_data.get_evolutions(true).each do |evo|   # [new_species, method, parameter, boolean]
      next if evo[3]   # Prevolution
      ret = yield self, evo[0], evo[1], evo[2]   # pkmn, new_species, method, parameter
      return ret if ret
    end
    return nil
  end

  #=============================================================================
  # Pokémon creation
  #=============================================================================
  # Creates a new Pokémon... Oh wow! What's that!?
  alias custom_initialize initialize  
  def initialize(*args)
    custom_initialize(*args)
    @hiddenPowerType    = :NORMAL
    @hiddenPowerBase    = 80
    @hiddenPowerAccuracy    = 100
    @hiddenPowerCategory    = 1
    @sparkle           = false
    @types               = nil
    @egg_groups          = nil
    @modexp               = nil
    #@imported             = false
    @evolock  = 0
    @bst  = nil
    @basestats  = nil
  end
end