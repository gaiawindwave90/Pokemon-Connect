def pbChooseSpeciesList(default = nil)
  return pbChooseFromGameDataList(:Species, default) do |data|
    next (data.form > 0) ? nil : data.real_name
  end
end

class SuperFusion <  Pokemon
  attr_reader :species1
  attr_reader :species2
  attr_reader :species3
  attr_reader :species4
  attr_reader :species5

  def initialize(species1, species2, species3, species4, species5, level, owner = $player, withMoves = true, recheck_form = true)
    @species1=species1
    @species2=species2
    @species3=species3
    @species4=species4
    @species5=species5

    @species1_data = GameData::Species.get(@species1)
    @species2_data = GameData::Species.get(@species2)
    @species3_data = GameData::Species.get(@species3)
    @species4_data = GameData::Species.get(@species4)
    @species5_data = GameData::Species.get(@species5)

    @species_name = generate_fusion_name()

    super(:DITTO,level,owner,withMoves,recheck_form)
  end



  #def types
    #return [@species1_data.types[0], @species2_data.types[0],@species3_data.types[0],@species4_data.types[0],@species5_data.types[0]]
    #return [:NORMAL]
  #end

  def baseStats
    ret = {}
    GameData::Stat.each_main do |s|
      stat1 = @species1_data.base_stats[s.id]
      stat2 = @species2_data.base_stats[s.id]
      stat3 = @species3_data.base_stats[s.id]
      stat4 = @species4_data.base_stats[s.id]
      stat5 = @species5_data.base_stats[s.id]

      #ret[s.id] = (stat1 + stat2 + stat3 + stat4 + stat5) / 5
      ret[s.id] = (stat1 + stat2 + stat3 + stat4 + stat5) / 3
    end
    return ret
  end

  def name
    return (nicknamed?) ? @name : @species_name
  end

  def speciesName
    return @species_name
  end

  def generate_fusion_name()
    part1 = split_string_with_syllables(@species1_data.name)[0]
    part2 = split_string_with_syllables(@species2_data.name)[1]
    part3 = split_string_with_syllables(@species3_data.name)[2]
    part4 = split_string_with_syllables(@species4_data.name)[3]
    part5 = split_string_with_syllables(@species5_data.name)[4]
    return _INTL("{1}{2}{3}{4}{5}",part1,part2,part3,part4,part5).capitalize!
  end


  def split_string_with_syllables(name)
    syllable_pattern = /[bcdfghjklmnpqrstvwxyz]*[aeiou]+[bcdfghjklmnpqrstvwxyz]*/
    syllables = name.downcase.scan(syllable_pattern)
    first_syllable= syllables.first
    last_syllable = syllables.last
    if syllables.length > 1
      middle_syllable = syllables[1]
    else
      middle_syllable = first_syllable.downcase
    end

    last_syllable.nil? ? first_syllable : last_syllable
    return [first_syllable,middle_syllable,last_syllable]

  end

  def ability_id
    if !@ability
      abil_index = ability_index
      if !@ability # Natural ability or no hidden ability defined
        chosen_poke_for_ability= rand(1..5)
        if chosen_poke_for_ability == 1
          @ability = @species1_data.abilities[abil_index] || @species1_data.abilities[0]
        elsif chosen_poke_for_ability == 2
          @ability = @species2_data.abilities[abil_index] || @species2_data.abilities[0]
        elsif chosen_poke_for_ability == 3
          @ability = @species3_data.abilities[abil_index] || @species3_data.abilities[0]
        elsif chosen_poke_for_ability == 4
          @ability = @species4_data.abilities[abil_index] || @species4_data.abilities[0]
        else
          @ability = @species5_data.abilities[abil_index] || @species5_data.abilities[0]
        end

      end
    end
    return @ability
  end
end

def addNewMultiFusion(pokemon1, pokemon2, pokemon3, pokemon4, pokemon5, level = 5)
  return if !pokemon1
  return if !pokemon2
  return if !pokemon3
  return if !pokemon4
  return if !pokemon5

  if pbBoxesFull?
    pbMessage(_INTL("There's no more room for Pokémon!") + "\1")
    pbMessage(_INTL("The Pokémon Boxes are full and can't accept any more!"))
    return
  end

  pokemon = SuperFusion.new(pokemon1, pokemon2, pokemon3, pokemon4, pokemon5, level)
  pokemon.calc_stats
  pbMessage(_INTL("{1} obtained {2}!", $player.name, pokemon.name) + "\\me[Pkmn get]\\wtnp[80]")
  pbNicknameAndStore(pokemon)
  return true
end
