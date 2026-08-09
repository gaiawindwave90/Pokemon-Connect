#===============================================================================
# Fight Menu rewrites.
#===============================================================================
# Rewrites code related to the visuals of the fight menu.
#-------------------------------------------------------------------------------
class Battle::Scene::FightMenu < Battle::Scene::MenuBase

alias maebug1990_refreshButtonNames refreshButtonNames
  def refreshButtonNames
    moves = (@battler) ? @battler.moves : []
    if !USE_GRAPHICS
      commands = []
      [4, moves.length].max.times do |i|
        commands.push((moves[i]) ? moves[i].display_name(@battler) : "-")
      end
      @cmdWindow.commands = commands
      return
    end
    @overlay.bitmap.clear
    textPos = []
    @buttons.each_with_index do |button, i|
      next if !@visibility["button_#{i}"]
      x = button.x - self.x + (button.src_rect.width / 2)
      y = button.y - self.y + 14
      moveNameBase = TEXT_BASE_COLOR
      if GET_MOVE_TEXT_COLOR_FROM_MOVE_BUTTON && moves[i].display_type(@battler)
        moveNameBase = button.bitmap.get_pixel(10, button.src_rect.y + 34)
      end
      base   = @customUI ? @base_color   : moveNameBase
      shadow = @customUI ? @shadow_color : TEXT_SHADOW_COLOR
      textPos.push([moves[i].short_name, x, y, :center, base, shadow])
    end
    pbDrawTextPositions(@overlay.bitmap, textPos)
  end

end


################################################################################
################################################################################
# 
# Battle::Move class changes.
# 
################################################################################
################################################################################
################################################################################
class Battle::Move

  # New move flags for abilities.
  def auroraMove?
    return @flags.any? { |f| f[/^Aurora$/i] } || Settings::AURORA_MOVES.include?(@id)
  end
  
  def spinningMove?
    return @flags.any? { |f| f[/^Spinning$/i] } || Settings::SPINNING_MOVES.include?(@id)
  end
  
  def lightMove?
    return @flags.any? { |f| f[/^Light$/i] } || Settings::LIGHT_MOVES.include?(@id)
  end

  #-----------------------------------------------------------------------------
  # Aliased to add Wonderous Body and other effects.
  #-----------------------------------------------------------------------------  
  alias custom_pbCalcTypeModSingle pbCalcTypeModSingle
  def pbCalcTypeModSingle(moveType, defType, user, target)
  ret = custom_pbCalcTypeModSingle(moveType, defType, user, target)
 
 if Effectiveness.ineffective_type?(moveType, defType) #Inaffective
#Wonderous Body 
      if user.hasActiveAbility?(:WONDEROUSBODY) && moveType == :PSYCHIC && defType == :DARK
        ret = Effectiveness::NORMAL_EFFECTIVE_MULTIPLIER
      end
#Knowledge Eye
      if user.hasActiveAbility?(:KNOWLEDGEEYE)
        ret = Effectiveness::NORMAL_EFFECTIVE_MULTIPLIER
      end
#Affecto Force 
      if user.hasActiveAbility?(:AFFECTOFORCE1)
        ret = Effectiveness::SUPER_EFFECTIVE_MULTIPLIER
      end
#Antithesis
      if user.hasActiveAbility?(:ANTITHESIS)
        ret = Effectiveness::SUPER_EFFECTIVE_MULTIPLIER
      end
#Add here
## elsif Effectiveness.normal_type?(moveType, defType) #Normal
 elsif Effectiveness.not_very_effective_type?(moveType, defType) #Not Very Effective
#Antithesis
      if user.hasActiveAbility?(:ANTITHESIS)
        ret = Effectiveness::SUPER_EFFECTIVE_MULTIPLIER
      end
 elsif Effectiveness.super_effective_type?(moveType, defType) #Super Effective
#Antithesis
      if user.hasActiveAbility?(:ANTITHESIS)
        ret = Effectiveness::NOT_VERY_EFFECTIVE_MULTIPLIER
      end
#####	  
    end		
#end here 
    return ret
  end


alias custom_pbCalcTypeMod pbCalcTypeMod
def pbCalcTypeMod(moveType, user, target)
    ret = Effectiveness::NORMAL_EFFECTIVE_MULTIPLIER
    return ret if !moveType
    return ret if moveType == :GROUND && target.pbHasType?(:FLYING) && target.hasActiveItem?(:IRONBALL)
    # Get effectivenesses
    if moveType == :SHADOW
      if target.shadowPokemon?
        ret = Effectiveness::NOT_VERY_EFFECTIVE_MULTIPLIER
      else
        ret = Effectiveness::SUPER_EFFECTIVE_MULTIPLIER
      end
    elsif moveType == :STELLAR #added Stellar cuz why not?
   ret = Effectiveness::SUPER_EFFECTIVE_MULTIPLIER
    else
      target.pbTypes(true).each do |type|
        ret *= pbCalcTypeModSingle(moveType, type, user, target)
      end
      ret *= 2 if target.effects[PBEffects::TarShot] && moveType == :FIRE
    end
    return ret
  end


#Display Types 
  def type_ui_modifiers(battler)
       #
    if @realMove.display_type(battler.pokemon) == :NORMAL and battler.ability == :PIXILATE # check if battler has ability
      return :FAIRY # type to return
    end
    if @realMove.display_type(battler.pokemon) == :NORMAL and battler.ability == :GALVANIZE # check if battler has ability
      return :ELECTRIC # type to return
    end
  if @realMove.display_type(battler.pokemon) == :NORMAL and battler.ability == :AERILATE # check if battler has ability
      return :FLYING # type to return
    end
  if @realMove.display_type(battler.pokemon) == :NORMAL and battler.ability == :REFRIGERATE # check if battler has ability
      return :ICE # type to return
    end
  if @realMove.display_type(battler.pokemon) == :NORMAL and battler.ability == :INTOXICATE # check if battler has ability
      return :POISON # type to return
    end
  if @realMove.display_type(battler.pokemon) == :NORMAL and battler.ability == :CRYSTALLIZE # check if battler has ability
      return :ROCK # type to return
    end
  if battler.ability == :NORMALIZE # check if battler has ability
      return :NORMAL # type to return
    end
  if @realMove.display_type(battler.pokemon) == :WATER and battler.ability == :QUICKFREEZE # check if battler has ability
      return :ICE # type to return
    end
  if soundMove? && battler.ability == :LIQUIDVOICE # Liquid Voice
    return :WATER
end
  if punchingMove? && battler.ability == :BLAZINGFIST # Blazing Fist
    return :FIRE
end
  if bitingMove? && battler.ability == :SINISTERJAWS # Sinister Jaws
    return :DARK
end
  if contactMove? && battler.ability == :HARDHITTER # Hard-Hitter
    return :FIGHTING
end
  if slicingMove? && battler.ability == :CUTTINGEDGE # Cutting Edge
    return :STEEL
end
    end

  

  #-----------------------------------------------------------------------------
  # Aliased to add type displays for certain moves that change type.
  #-----------------------------------------------------------------------------  
  alias custom_display_type display_type
  def display_type(battler)
    case @function_code
    when "UserStealTargetPositiveStatStages"
      if battler.isSpecies?(:MARSHADOW) || battler.effects[PBEffects::TransformSpecies] == :MARSHADOW
        return pbBaseType(battler)
      end 
    when "RaiseUserMainStatsCategoryDependsOnHigherDamageIgnoreTargetAbilitySpecialTypeIsUserFirstType",            # Neo Blast
	"RandomIceElectricFire",            # Tri Beam
         "SpecialRandomTypes",              # Extreme Wave
         "CategoryDependsOnHigherDamageTera",              # Tera Blast
         "IceTypeSuperEffectiveAgainstIce",              # Anti-Crystal
         "TypeIsUserSecondType",              # Ivy Cudgel
         "TypeIsUserSecondTypeRemoveScreens",              # Raging Bull
         "ElectricTypeSuperEffectiveAgainstElectric",              # Anti-Thunder
         "FireTypeSuperEffectiveAgainstFire",              # Anti-Fire
         "TerapagosCategoryDependsOnHigherDamage"              # Tera Starstorm
      return pbBaseType(battler)
    else
      return custom_display_type(battler)
    end
    if type_ui_modifiers(battler)
      return type_ui_modifiers(battler) # get new type if there is one
      end
    return @realMove.display_type(battler.pokemon)
  end
     
  #-----------------------------------------------------------------------------
  # Aliased to add damage displays for certain moves that changes damage.
  #-----------------------------------------------------------------------------  
  alias custom_display_damage display_damage
  def display_damage(battler)
    case @function_code
    when "UserStealTargetPositiveStatStages", "RaiseUserMainStatsCategoryDependsOnHigherDamageIgnoreTargetAbilitySpecialTypeIsUserFirstType"
      return pbBaseDamage(@power, battler, nil)
    end
    return custom_display_damage(battler.pokemon)
  end
  
  #-----------------------------------------------------------------------------
  # Aliased to add category displays for certain moves that changes categories.
  #-----------------------------------------------------------------------------  
  alias custom_display_damage display_damage
  def display_category(battler)
    case @function_code
    when "RaiseUserMainStatsCategoryDependsOnHigherDamageIgnoreTargetAbilitySpecialTypeIsUserFirstType",
     "CategoryDependsOnHigherDamageTera",
	"CategoryDependsOnHigherDamageIgnoreTargetAbilitySuperEffective"
      pbOnStartUse(user, nil)
      return @calcCategory
    end
    return custom_display_category(battler.pokemon)
  end
    
    def display_name(battler); return @realMove.display_name(battler.pokemon) end
  
  #-----------------------------------------------------------------------------
  # Aliased to add a variety of new effects that affect damage calculation.
  #  -Calculates the power of Magic Swipe in Misty Terrain.
  #  -Calculates the power of Mist Flare in Rain.
  #-----------------------------------------------------------------------------
  alias custom_pbCalcDamageMultipliers pbCalcDamageMultipliers
  def pbCalcDamageMultipliers(user, target, numTargets, type, baseDmg, multipliers)
    if @battle.field.terrain == :Misty && user.affectedByTerrain? &&
       @function_code == "BPRaiseWhileMistyTerrain"
      multipliers[:power_multiplier] *= 1.5 if type != :FAIRY
    end
    case user.effectiveWeather
    when :Rain, :HeavyRain
      if @function_code == "BPRaiseWhileRainy"
        multipliers[:final_damage_multiplier] *= (type == :WATER) ? 1 : (type == :FIRE) ? 3 : 1.5
      end
    end
  end
end