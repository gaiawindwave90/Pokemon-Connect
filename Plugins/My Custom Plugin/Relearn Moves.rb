#===============================================================================
# Screen class for handling egg and TM moves
#===============================================================================
class MoveRelearnerScreen
  def pbStartScreen(pkmn,moves=nil)
    if moves == nil
      moves = pbGetRelearnableMoves(pkmn)
    end
    if $PokemonSystem.special_moves == 0
    baby = pkmn.species_data.get_baby_species
    eggmoves = pkmn.species_data.get_egg_moves
    tmmoves = pkmn.species_data.tutor_moves
    moves = moves | eggmoves = eggmoves | tmmoves = tmmoves
    end
    @scene.pbStartScene(pkmn, moves)
    loop do
      move = @scene.pbChooseMove
      if !pkmn
        @scene.pbEndScene
        return false
      end
      if move
        if @scene.pbConfirm(_INTL("Teach {1}?", GameData::Move.get(move).name))
          if pbLearnMove(pkmn, move)
            @scene.pbEndScene
            return true
          end
        end
      elsif @scene.pbConfirm(_INTL("Give up trying to teach a new move to {1}?", pkmn.name))
        @scene.pbEndScene
        return false
      end
    end
  end
  end
#===============================================================================