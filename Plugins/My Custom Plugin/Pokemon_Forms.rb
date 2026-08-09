#===============================================================================
#===============================================================================
MultipleForms.register(:MARSHADOW, {
  "getFormOnLeavingBattle" => proc { |pkmn, battle, usedInBattle, endBattle|
    next 0
  }
})

MultipleForms.register(:KECLEON, {
  "getFormOnLeavingBattle" => proc { |pkmn, battle, usedInBattle, endBattle|
    next 0
  }
})

MultipleForms.register(:ARCEUS, {
  "getForm" => proc { |pkmn|
    next nil if !pkmn.hasAbility?(:MULTITYPE)
    typeArray = {
      1  => [:FISTPLATE,   :FIGHTINIUMZ],
      2  => [:SKYPLATE,    :FLYINIUMZ],
      3  => [:TOXICPLATE,  :POISONIUMZ],
      4  => [:EARTHPLATE,  :GROUNDIUMZ],
      5  => [:STONEPLATE,  :ROCKIUMZ],
      6  => [:INSECTPLATE, :BUGINIUMZ],
      7  => [:SPOOKYPLATE, :GHOSTIUMZ],
      8  => [:IRONPLATE,   :STEELIUMZ],
      9  => [:MYSTERYPLATE,:UNKNOWIUMZ],
      10 => [:FLAMEPLATE,  :FIRIUMZ],
      11 => [:SPLASHPLATE, :WATERIUMZ],
      12 => [:MEADOWPLATE, :GRASSIUMZ],
      13 => [:ZAPPLATE,    :ELECTRIUMZ],
      14 => [:MINDPLATE,   :PSYCHIUMZ],
      15 => [:ICICLEPLATE, :ICIUMZ],
      16 => [:DRACOPLATE,  :DRAGONIUMZ],
      17 => [:DREADPLATE,  :DARKINIUMZ],
      18 => [:PIXIEPLATE,  :FAIRIUMZ],
      21 => [:SPACEPLATE,  :COSMIUMZ],
      22 => [:FISSIONPLATE,:NUCLIUMZ],
      24 => [:LUSTERPLATE,:LIGHTIUMZ],
      25 => [:PULSEPLATE,:AURIUMZ],
      26 => [:CLEARPLATE,:CRYSTIUMZ]
    }
    ret = 0
    typeArray.each do |f, items|
      items.each do |item|
        next if !pkmn.hasItem?(item)
        ret = f
        break
      end
      break if ret > 0
    end
    next ret
  }
})

MultipleForms.register(:SILVALLY, {
  "getForm" => proc { |pkmn|
    next nil if !pkmn.hasAbility?(:RKSSYSTEM)
    typeArray = {
      1  => [:FIGHTINGMEMORY],
      2  => [:FLYINGMEMORY],
      3  => [:POISONMEMORY],
      4  => [:GROUNDMEMORY],
      5  => [:ROCKMEMORY],
      6  => [:BUGMEMORY],
      7  => [:GHOSTMEMORY],
      8  => [:STEELMEMORY],
      9  => [:UNKNOWNMEMORY],
      10 => [:FIREMEMORY],
      11 => [:WATERMEMORY],
      12 => [:GRASSMEMORY],
      13 => [:ELECTRICMEMORY],
      14 => [:PSYCHICMEMORY],
      15 => [:ICEMEMORY],
      16 => [:DRAGONMEMORY],
      17 => [:DARKMEMORY],
      18 => [:FAIRYMEMORY],
      21 => [:COSMICMEMORY],
      22 => [:NUCLEARMEMORY],
      24 => [:LIGHTMEMORY],
      25 => [:AURAMEMORY],
      26 => [:CRYSTALMEMORY]
    }
    ret = 0
    typeArray.each do |f, items|
      items.each do |item|
        next if !pkmn.hasItem?(item)
        ret = f
        break
      end
      break if ret > 0
    end
    next ret
  }
})


#===============================================================================
# Regional forms
# These species don't have visually different regional forms, but they need to
# evolve into different forms depending on the location where they evolve.
#===============================================================================

# Miragean forms
MultipleForms.register(:LOTINY, {
  "getForm" => proc { |pkmn|
      next 1 if pkmn.species_data.has_flag?("DefaultForm_1")
      next 0
  }
})

MultipleForms.copy(:LOTINY, :MINPLI)