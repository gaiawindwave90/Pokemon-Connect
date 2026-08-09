def pbZMaxUsesOfStatRaisingItem(stat, amt_per_use, pkmn, statmax = 150)
  amt_can_gain = statmax - pkmn.baseStats[stat]
  return [(amt_can_gain.to_f / amt_per_use).ceil, 1].max
end

def pbZUseStatRaisingItem(stat, amt_per_use, qty, pkmn, happiness_type, scene, statmax = 150)
  ret = true
  qty.times do |i|
    if pkmn.baseStats[stat] < statmax
      pkmn.baseStats[stat] = [pkmn.baseStats[stat] + amt_per_use, 1].min
      pkmn.changeHappiness(happiness_type)
    else
      ret = false if i == 0
      break
    end
  end
  if !ret
    scene.pbDisplay(_INTL("It won't have any effect."))
    return false
  end
  pkmn.calc_stats
  scene.pbRefresh
  scene.pbDisplay(_INTL("{1}'s base {2} increased.", pkmn.name, GameData::Stat.get(stat).name))
  return true
end