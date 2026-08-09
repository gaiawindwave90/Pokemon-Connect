###################################################
# Rainbow Outline Effect — Standalone — Pokémon Essentials v21.1
#
# Draws a pulsing 8-directional rainbow silhouette outline around any Pokémon
# that has the cosmetic flag set.
#
#################################################
# HOW TO USE
#################################################
#
#  1. PER-POKÉMON COSMETIC FLAG (works exactly like shininess)
#     Set the flag on any Pokémon object. It is saved with the Pokémon.
#
#       pokemon.rainbow_outline = true    # give it the outline
#       pokemon.rainbow_outline = false   # remove it
#       pokemon.rainbow_outline?          # check if it has one (returns bool)
#
#     Example — give the player's lead Pokémon a rainbow outline:
#       $player.party[0].rainbow_outline = true
#
#     Example — give a freshly encountered wild Pokémon a rainbow outline:
#       (place in a PBS/event script before starting the battle)
#       pkmn = Pokemon.new(:CHARIZARD, 50)
#       pkmn.rainbow_outline = true
#
#  2. GLOBAL SWITCH OVERRIDE (works for all Pokémon in battle)
#     Flip Game Switch #RAINBOW_OUTLINE_SWITCH_ID (default: 100) to ON.
#     While the switch is ON, EVERY Pokémon in battle shows the outline,
#     regardless of whether their individual flag is set.
#
#     Turn it on via an event command or a script call:
#       $game_switches[RAINBOW_OUTLINE_SWITCH_ID] = true
#       $game_switches[RAINBOW_OUTLINE_SWITCH_ID] = false
#
#  3. BATTLE RULE  (per-battle override)
#     Call setBattleRule before starting any battle to force the outline
#     on for that battle only — regardless of the global switch.
#
#       setBattleRule("rainbowOutline")
#
#     This mirrors how vanilla Essentials rules like "noexp" work.
#
###################################################
# CONFIGURATION — edit these values to taste
###################################################

RAINBOW_OUTLINE_SWITCH_ID = 100   # Game Switch that globally enables the effect
RAINBOW_OUTLINE_BORDER    = 3     # Outline thickness in pixels

###################################################
# Pokemon — cosmetic flag (parallel to Pokemon#shiny / Pokemon#shiny=)
###################################################
class Pokemon
  # True if this individual Pokémon has the rainbow outline cosmetic active.
  # Stored in @rainbow_outline; persists through save/load automatically.
  def rainbow_outline?
    return @rainbow_outline == true
  end

  # Convenience alias so both `pkmn.rainbow_outline` and
  # `pkmn.rainbow_outline?` work for reading the flag.
  alias rainbow_outline rainbow_outline?

  # Assign true or false, exactly like `pokemon.shiny = true`.
  def rainbow_outline=(val)
    @rainbow_outline = (val ? true : false)
  end
end

###################################################
# Battle rule — "rainbowOutline"
# Registering the rule key stops Essentials raising an "unknown rule" error
# when setBattleRule("rainbowOutline") is called.
###################################################
module Battle::Rules
  # v21.1 stores rules in a plain Hash; no registration method is needed.
  # The rule key is read directly from @battle.rules inside Battle::Scene.
  # This module block is intentionally left empty — just documenting intent.
end

###################################################
# Battle::Scene — rainbow outline rendering
###################################################
class Battle::Scene

  # ---------------------------------------------------------------------------
  # Rainbow colour palette — 8 hue stops cycling:
  #   red → orange → yellow → green → cyan → blue → violet → magenta
  # Each entry is [dim_color, bright_color] with alpha baked in.
  # ---------------------------------------------------------------------------
  RAINBOW_OUTLINE_HUES = begin
    raw = [
      [[255,  60,  60], [255, 130, 130]],   # red
      [[255, 140,   0], [255, 190,  80]],   # orange
      [[220, 220,   0], [240, 240,  80]],   # yellow
      [[ 80, 210,  60], [140, 240, 110]],   # green
      [[  0, 210, 210], [ 80, 240, 240]],   # cyan
      [[ 60, 100, 255], [110, 150, 255]],   # blue
      [[160,  60, 255], [200, 120, 255]],   # violet
      [[255,  60, 200], [255, 130, 220]],   # magenta
    ]
    raw.map do |(dr, dg, db), (br, bg, bb)|
      [Color.new(dr, dg, db,  90),    # dim  (used when fading between hues)
       Color.new(br, bg, bb, 255)]    # bright (the rendered outline colour)
    end
  end

###################################################
# Helper — is the outline effect active for this battle?
# Returns true when the global switch is ON or the battle rule is set.
###################################################
  def rainbow_outline_globally_enabled?
    return true if $game_switches && $game_switches[RAINBOW_OUTLINE_SWITCH_ID]
    # @battle.rules is a Hash in Essentials v21.1 (keys are lowercase strings).
    return true if @battle.respond_to?(:rules) &&
                   @battle.rules.is_a?(Hash) &&
                   @battle.rules["rainbowOutline"]
    return false
  end

###################################################
# Helper — should THIS battler slot receive an outline this frame?
# A Pokémon qualifies if:
#   - the global switch / battle rule is on (affects all battlers), OR
#   - its individual rainbow_outline? flag is true.
###################################################
  def rainbow_outline_eligible?(battler)
    return false unless battler && battler.pokemon
    return true  if rainbow_outline_globally_enabled?
    return true  if battler.pokemon.respond_to?(:rainbow_outline?) &&
                    battler.pokemon.rainbow_outline?
    return false
  end

###################################################
  # Lazy initialiser — runs on every pbUpdate call until all eligible battlers
  # have had their outline sprites created.
###################################################
  def rainbow_outline_lazy_init
    return if @rainbow_outline_initialized
    @rainbow_outline_data ||= {}

    all_ready = true
    @battle.battlers.each_with_index do |battler, i|
      next unless rainbow_outline_eligible?(battler)
      next if @rainbow_outline_data[i]   # already spawned for this slot

      pkmn_sprite = @sprites["pokemon_#{i}"]
      # Retry each frame until the sprite and its bitmap are both available.
      unless pkmn_sprite && !pkmn_sprite.disposed? &&
             pkmn_sprite.bitmap && !pkmn_sprite.bitmap.disposed?
        all_ready = false
        next
      end
      rainbow_outline_spawn(i)
    end

    # Mark fully initialized only once every eligible battler is ready.
    @rainbow_outline_initialized = all_ready &&
      @battle.battlers.each_with_index.all? do |battler, i|
        !rainbow_outline_eligible?(battler) || @rainbow_outline_data[i]
      end
  end

###################################################
# Spawn the 8 outline sprites for one battler slot.
###################################################
  def rainbow_outline_spawn(battler_index)
    pkmn_sprite = @sprites["pokemon_#{battler_index}"]
    return unless pkmn_sprite && !pkmn_sprite.disposed?

    b      = RAINBOW_OUTLINE_BORDER
    pkmn_z = (pkmn_sprite.z rescue 30).to_i

    # 4 cardinal + 4 diagonal offsets fill in the full silhouette rim.
    offsets = [
      [ 0, -b], [ 0,  b], [ b,  0], [-b,  0],
      [ b, -b], [-b, -b], [ b,  b], [-b,  b],
    ]

    outline_sprites = []
    offsets.each do |(dx, dy)|
      spr         = Sprite.new(@viewport)
      spr.bitmap  = pkmn_sprite.bitmap
      spr.ox      = pkmn_sprite.ox      rescue 0
      spr.oy      = pkmn_sprite.oy      rescue 0
      spr.zoom_x  = pkmn_sprite.zoom_x  rescue 1.0
      spr.zoom_y  = pkmn_sprite.zoom_y  rescue 1.0
      spr.mirror  = pkmn_sprite.mirror  rescue false
      spr.x       = pkmn_sprite.x + dx
      spr.y       = pkmn_sprite.y + dy
      spr.z       = pkmn_z - 1   # one layer behind — only the rim is visible
      spr.opacity = 220
      # Setting Color with alpha=255 on a Sprite replaces every non-transparent
      # pixel with a flat solid tint, producing the coloured silhouette effect.
      spr.color   = Color.new(255, 0, 0, 255)   # colour is overwritten each frame
      outline_sprites.push({ sprite: spr, dx: dx, dy: dy })
    end

    @rainbow_outline_data[battler_index] = {
      sprites: outline_sprites,
      hue_idx: rand(RAINBOW_OUTLINE_HUES.size),
      timer:   0,
    }
  end

###################################################
# Per-frame update — called from pbUpdate every frame.
###################################################
  def rainbow_outline_update
    # Always try to init so sprites are ready the instant the effect turns on.
    rainbow_outline_lazy_init

    return unless @rainbow_outline_data
    hue_count = RAINBOW_OUTLINE_HUES.size

    @rainbow_outline_data.each do |battler_index, data|
      pkmn_sprite = @sprites["pokemon_#{battler_index}"]
      next unless pkmn_sprite && !pkmn_sprite.disposed?

      # Determine visibility: battler must still be eligible AND sprite visible.
      battler  = @battle.battlers[battler_index]
      show     = pkmn_sprite.visible && rainbow_outline_eligible?(battler)

      data[:sprites].each do |entry|
        spr = entry[:sprite]
        next if spr.disposed?
        spr.visible = show
      end

      next unless show

      # Advance rainbow hue every 5 frames for a smooth colour cycle 
      data[:timer] += 1
      if data[:timer] >= 5
        data[:hue_idx] = (data[:hue_idx] + 1) % hue_count
        data[:timer]   = 0
      end

      _dim, bright = RAINBOW_OUTLINE_HUES[data[:hue_idx]]
      outline_color = Color.new(bright.red, bright.green, bright.blue, 255)

      bmp       = pkmn_sprite.bitmap
      bmp_valid = bmp && !bmp.disposed?
      pkmn_z    = (pkmn_sprite.z rescue 30).to_i

      data[:sprites].each do |entry|
        spr = entry[:sprite]
        next if spr.disposed?

        # Sync bitmap and transform every frame so animated sprites and
        # zoom changes (e.g. fainting shrink) are picked up automatically.
        if bmp_valid
          spr.bitmap = bmp
          spr.ox     = pkmn_sprite.ox     rescue 0
          spr.oy     = pkmn_sprite.oy     rescue 0
          spr.zoom_x = pkmn_sprite.zoom_x rescue 1.0
          spr.zoom_y = pkmn_sprite.zoom_y rescue 1.0
          spr.mirror = pkmn_sprite.mirror rescue false
        end
        spr.x     = pkmn_sprite.x + entry[:dx]
        spr.y     = pkmn_sprite.y + entry[:dy]
        spr.z     = pkmn_z - 1
        spr.color = outline_color
      end
    end
  end

###################################################
# Dispose — clean up all outline sprites and free memory.
###################################################
  def rainbow_outline_clear
    return unless @rainbow_outline_data
    @rainbow_outline_data.each_value do |data|
      data[:sprites].each do |entry|
        entry[:sprite].dispose unless entry[:sprite].disposed?
      end
    end
    @rainbow_outline_data.clear
    @rainbow_outline_initialized = false
  end

###################################################
# Hooks — pbUpdate alias only.
# (See load-order note at the top for why pbInitSprites is not aliased.)
###################################################
  alias rainbow_outline_orig_pbUpdate pbUpdate
  def pbUpdate(cw = nil)
    begin
      rainbow_outline_orig_pbUpdate(cw)
    rescue ArgumentError
      rainbow_outline_orig_pbUpdate
    end
    rainbow_outline_update
  end

  # `dispose` is not defined in all Essentials builds, so guard with
  # method_defined? — a bare `alias` would raise NameError at load time.
  if method_defined?(:dispose)
    alias rainbow_outline_orig_dispose dispose
    def dispose
      rainbow_outline_clear
      rainbow_outline_orig_dispose
    end
  else
    def dispose
      rainbow_outline_clear
    end
  end
end
