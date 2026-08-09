

class Pokemon
	attr_accessor :purified
	attr_accessor :shadow
	
	# make pokemon a shadow pokemon
	def makeShadow
		@shadow = true
		@purified = false
	end
	
	# check if pokemon is shadow, overriding the base script
	def shadowPokemon?
		return @shadow
	end
	
	# check if pokemon is purified
	def purifiedPokemon?
		return @purified
	end
	
	def makePurified
		if @shadow == true
		  @shadow = false
		  @purified = true
		  #boost iv's when purified
		  GameData::Stat.each_main do |s|
			@iv[s.id]       = 31
			end
		end
    end
	
	def heartStage
		return 0
	end
end

class Battle::Battler

	alias new__shadowPokemon? shadowPokemon?
	def shadowPokemon?; return @pokemon.shadowPokemon?; end

end

class Battle::Move

	alias :__pbCalcDamage_saver :pbCalcDamage
	def pbCalcDamage(user, target, numTargets = 1)
		return if statusMove?
		if target.damageState.disguise || target.damageState.iceFace
		  target.damageState.calcDamage = 1
		  return
		end
		if user.shadowPokemon? 
			atk_shadowMultiplier = 1.2
		else
			atk_shadowMultiplier = 1
		end
		if target.shadowPokemon?
			def_shadowMultiplier = 0.8
		else
			def_shadowMultiplier = 1
		end
		max_stage = Battle::Battler::STAT_STAGE_MAXIMUM
		stageMul = Battle::Battler::STAT_STAGE_MULTIPLIERS
		stageDiv = Battle::Battler::STAT_STAGE_DIVISORS
		# Get the move's type
		type = @calcType   # nil is treated as physical
		# Calculate whether this hit deals critical damage
		target.damageState.critical = pbIsCritical?(user, target)
		# Calcuate base power of move
		baseDmg = pbBaseDamage(@power, user, target)
		# Calculate user's attack stat
		atk, atkStage = pbGetAttackStats(user, target)
		if !target.hasActiveAbility?(:UNAWARE) || @battle.moldBreaker
			atkStage = max_stage if target.damageState.critical && atkStage < max_stage
			atk = (atk.to_f * atk_shadowMultiplier * stageMul[atkStage] / stageDiv[atkStage]).floor
		end
		# Calculate target's defense stat
		defense, defStage = pbGetDefenseStats(user, target)
		if !user.hasActiveAbility?(:UNAWARE)
			defStage = max_stage if target.damageState.critical && defStage > max_stage
			defense = (defense.to_f * def_shadowMultiplier * stageMul[defStage] / stageDiv[defStage]).floor
		end
		# Calculate all multiplier effects
		multipliers = {
		  :power_multiplier        => 1.0,
		  :attack_multiplier       => 1.0,
		  :defense_multiplier      => 1.0,
		  :final_damage_multiplier => 1.0
		}
		pbCalcDamageMultipliers(user, target, numTargets, type, baseDmg, multipliers)
		# Main damage calculation
		baseDmg = [(baseDmg * multipliers[:power_multiplier]).round, 1].max
		 # custom if shadow pokemon
		atk     = [(atk * multipliers[:attack_multiplier]).round, 1].max
		defense = [(defense * multipliers[:defense_multiplier]).round, 1].max
		damage  = ((((2.0 * user.level / 5) + 2).floor * baseDmg * atk / defense).floor / 50).floor + 2
		damage  = [(damage * multipliers[:final_damage_multiplier]).round, 1].max
		target.damageState.calcDamage = damage
	end
end

class Battle

	alias :__shadowPbGainEvsOne :pbGainEVsOne
	def pbGainEVsOne(idxParty, defeatedBattler)
		pkmn = pbParty(0)[idxParty]   # The Pokémon gaining EVs from defeatedBattler
		evYield = defeatedBattler.pokemon.evYield
		# Num of effort points pkmn already has
		evTotal = 0
		GameData::Stat.each_main { |s| evTotal += pkmn.ev[s.id] }
		# Modify EV yield based on pkmn's held item
		if !Battle::ItemEffects.triggerEVGainModifier(pkmn.item, pkmn, evYield)
		  Battle::ItemEffects.triggerEVGainModifier(@initialItems[0][idxParty], pkmn, evYield)
		end
		# Double EV gain because of Pokérus
		if pkmn.pokerusStage >= 1   # Infected or cured
		  evYield.each_key { |stat| evYield[stat] *= 2 }
		end
		
		GameData::Stat.each_main do |s|
			evGain = evYield[s.id].clamp(0, Pokemon::EV_STAT_LIMIT - pkmn.ev[s.id])
			evGain = evGain.clamp(0, Pokemon::EV_LIMIT - evTotal)
			pkmn.ev[s.id] += evGain
			evTotal += evGain
		end
		
	end
end

class PokemonSummary_Scene

alias :__drawPageOne_saver :drawPageOne
def drawPageOne
    overlay = @sprites["overlay"].bitmap
    base   = Color.new(248, 248, 248)
    shadow = Color.new(104, 104, 104)
    dexNumBase   = (@pokemon.shiny?) ? Color.new(248, 56, 32) : Color.new(64, 64, 64)
    dexNumShadow = (@pokemon.shiny?) ? Color.new(224, 152, 144) : Color.new(176, 176, 176)
    # Write various bits of text
    textpos = [
      [_INTL("Dex No."), 238, 86, :left, base, shadow],
      [_INTL("Species"), 238, 118, :left, base, shadow],
      [@pokemon.speciesName, 435, 118, :center, Color.new(64, 64, 64), Color.new(176, 176, 176)],
      [_INTL("Type"), 238, 150, :left, base, shadow],
      [_INTL("OT"), 238, 182, :left, base, shadow],
      [_INTL("ID No."), 238, 214, :left, base, shadow]
    ]
    # Write the Regional/National Dex number
    dexnum = 0
    dexnumshift = false
    if $player.pokedex.unlocked?(-1)   # National Dex is unlocked
      dexnum = @nationalDexList.index(@pokemon.species_data.species) || 0
      dexnumshift = true if Settings::DEXES_WITH_OFFSETS.include?(-1)
    else
      ($player.pokedex.dexes_count - 1).times do |i|
        next if !$player.pokedex.unlocked?(i)
        num = pbGetRegionalNumber(i, @pokemon.species)
        break if num <= 0
        dexnum = num
        dexnumshift = true if Settings::DEXES_WITH_OFFSETS.include?(i)
        break
      end
    end
    if dexnum <= 0
      textpos.push(["???", 435, 86, :center, dexNumBase, dexNumShadow])
    else
      dexnum -= 1 if dexnumshift
      textpos.push([sprintf("%03d", dexnum), 435, 86, :center, dexNumBase, dexNumShadow])
    end
    # Write Original Trainer's name and ID number
    if @pokemon.owner.name.empty?
      textpos.push([_INTL("RENTAL"), 435, 182, :center, Color.new(64, 64, 64), Color.new(176, 176, 176)])
      textpos.push(["?????", 435, 214, :center, Color.new(64, 64, 64), Color.new(176, 176, 176)])
    else
      ownerbase   = Color.new(64, 64, 64)
      ownershadow = Color.new(176, 176, 176)
      case @pokemon.owner.gender
      when 0
        ownerbase = Color.new(24, 112, 216)
        ownershadow = Color.new(136, 168, 208)
      when 1
        ownerbase = Color.new(248, 56, 32)
        ownershadow = Color.new(224, 152, 144)
      end
      textpos.push([@pokemon.owner.name, 435, 182, :center, ownerbase, ownershadow])
      textpos.push([sprintf("%05d", @pokemon.owner.public_id), 435, 214, :center,
                    Color.new(64, 64, 64), Color.new(176, 176, 176)])
    end
    # Write Exp text
    endexp = @pokemon.growth_rate.minimum_exp_for_level(@pokemon.level + 1)
    textpos.push([_INTL("Exp. Points"), 238, 246, :left, base, shadow])
    textpos.push([@pokemon.exp.to_s_formatted, 488, 278, :right, Color.new(64, 64, 64), Color.new(176, 176, 176)])
    textpos.push([_INTL("To Next Lv."), 238, 310, :left, base, shadow])
    textpos.push([(endexp - @pokemon.exp).to_s_formatted, 488, 342, :right, Color.new(64, 64, 64), Color.new(176, 176, 176)])
    # Draw all text
    pbDrawTextPositions(overlay, textpos)
    # Draw Pokémon type(s)
    @pokemon.types.each_with_index do |type, i|
      type_number = GameData::Type.get(type).icon_position
      type_rect = Rect.new(0, type_number * 28, 64, 28)
      type_x = (@pokemon.types.length == 1) ? 402 : 370 + (66 * i)
      overlay.blt(type_x, 146, @typebitmap.bitmap, type_rect)
    end
    # Draw Exp bar
    if @pokemon.level < GameData::GrowthRate.max_level
      w = @pokemon.exp_fraction * 128
      w = ((w / 2).round) * 2
      pbDrawImagePositions(overlay,
                           [["Graphics/UI/Summary/overlay_exp", 362, 372, 0, 0, w, 6]])
    end
  end

	alias :__drawPageTwo_saver :drawPageTwo
	def drawPageTwo
		overlay = @sprites["overlay"].bitmap
		red_text_tag = shadowc3tag(RED_TEXT_BASE, RED_TEXT_SHADOW)
		black_text_tag = shadowc3tag(BLACK_TEXT_BASE, BLACK_TEXT_SHADOW)
		memo = ""
		# Write nature
		showNature = true
		nature_name = red_text_tag + @pokemon.nature.name + black_text_tag
		if @pokemon.shadowPokemon?
		  shadow_text = red_text_tag + "Shadow Pokemon" + black_text_tag
		  memo += _INTL(shadow_text) + "\n"
		end
		memo += _INTL("{1} nature.", nature_name) + "\n"
		# Write date received
		if @pokemon.timeReceived
		  date  = @pokemon.timeReceived.day
		  month = pbGetMonthName(@pokemon.timeReceived.mon)
		  year  = @pokemon.timeReceived.year
		  memo += black_text_tag + _INTL("{1} {2}, {3}", date, month, year) + "\n"
		end
		# Write map name Pokémon was received on
		mapname = pbGetMapNameFromId(@pokemon.obtain_map)
		mapname = @pokemon.obtain_text if @pokemon.obtain_text && !@pokemon.obtain_text.empty?
		mapname = _INTL("Faraway place") if nil_or_empty?(mapname)
		memo += red_text_tag + mapname + "\n"
		# Write how Pokémon was obtained
		mettext = [
		  _INTL("Met at Lv. {1}.", @pokemon.obtain_level),
		  _INTL("Egg received."),
		  _INTL("Traded at Lv. {1}.", @pokemon.obtain_level),
		  "",
		  _INTL("Had a fateful encounter at Lv. {1}.", @pokemon.obtain_level)
		][@pokemon.obtain_method]
		memo += black_text_tag + mettext + "\n" if mettext && mettext != ""
		# If Pokémon was hatched, write when and where it hatched
		if @pokemon.obtain_method == 1
		  if @pokemon.timeEggHatched
			date  = @pokemon.timeEggHatched.day
			month = pbGetMonthName(@pokemon.timeEggHatched.mon)
			year  = @pokemon.timeEggHatched.year
			memo += black_text_tag + _INTL("{1} {2}, {3}", date, month, year) + "\n"
		  end
		  mapname = pbGetMapNameFromId(@pokemon.hatched_map)
		  mapname = _INTL("Faraway place") if nil_or_empty?(mapname)
		  memo += red_text_tag + mapname + "\n"
		  memo += black_text_tag + _INTL("Egg hatched.") + "\n"
		else
		  memo += "\n"   # Empty line
		end
		# Write characteristic
		if showNature
		  best_stat = nil
		  best_iv = 0
		  stats_order = [:HP, :ATTACK, :DEFENSE, :SPEED, :SPECIAL_ATTACK, :SPECIAL_DEFENSE]
		  start_point = @pokemon.personalID % stats_order.length   # Tiebreaker
		  stats_order.length.times do |i|
			stat = stats_order[(i + start_point) % stats_order.length]
			if !best_stat || @pokemon.iv[stat] > @pokemon.iv[best_stat]
			  best_stat = stat
			  best_iv = @pokemon.iv[best_stat]
			end
		  end
		  characteristics = {
			:HP              => [_INTL("Loves to eat."),
								 _INTL("Takes plenty of siestas."),
								 _INTL("Nods off a lot."),
								 _INTL("Scatters things often."),
								 _INTL("Likes to relax.")],
			:ATTACK          => [_INTL("Proud of its power."),
								 _INTL("Likes to thrash about."),
								 _INTL("A little quick tempered."),
								 _INTL("Likes to fight."),
								 _INTL("Quick tempered.")],
			:DEFENSE         => [_INTL("Sturdy body."),
								 _INTL("Capable of taking hits."),
								 _INTL("Highly persistent."),
								 _INTL("Good endurance."),
								 _INTL("Good perseverance.")],
			:SPECIAL_ATTACK  => [_INTL("Highly curious."),
								 _INTL("Mischievous."),
								 _INTL("Thoroughly cunning."),
								 _INTL("Often lost in thought."),
								 _INTL("Very finicky.")],
			:SPECIAL_DEFENSE => [_INTL("Strong willed."),
								 _INTL("Somewhat vain."),
								 _INTL("Strongly defiant."),
								 _INTL("Hates to lose."),
								 _INTL("Somewhat stubborn.")],
			:SPEED           => [_INTL("Likes to run."),
								 _INTL("Alert to sounds."),
								 _INTL("Impetuous and silly."),
								 _INTL("Somewhat of a clown."),
								 _INTL("Quick to flee.")]
		  }
		  memo += black_text_tag + characteristics[best_stat][best_iv % 5] + "\n"
		end
		# Write all text
		drawFormattedTextEx(overlay, 232, 86, 268, memo)
	end


end

def pbChooseShadowPokemon
	pbChoosePokemon(1, 2, proc { |pkmn| pkmn.able? && pkmn.shadowPokemon?})
end

def pbHyperModeObedience(move)
    return true
end