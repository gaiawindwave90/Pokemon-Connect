
module PBEffects
  # Starting at 5000 because I dunno!
  Dummy        = 9000 #made this because why?
  PowerCrouch        = 9001 
  PurityCoat        = 9010 
  Eternity        = 9002 
  ZeoDisable        = 9003 
  Immobilize        = 9004 
  Reformation        = 9005 
  LuminousFlash        = 9006
  CosmicGas        = 9007
  Disorient        = 9008
  FissionField        = 9009
end


module Battle::DebugVariables

#Battlers
BATTLER_EFFECTS[PBEffects::Dummy]        =     {name: "Dummy: Don't use this!",                default: false}
BATTLER_EFFECTS[PBEffects::PowerCrouch]        = {name: "Power Crouch applies this round",                default: false}
BATTLER_EFFECTS[PBEffects::PurityCoat]        = {name: "Purity Coat applies this round",                default: false}
BATTLER_EFFECTS[PBEffects::Eternity]        = {name: "Eternity applies this round",                default: false}
BATTLER_EFFECTS[PBEffects::Immobilize]        = {name: "State of Immobilization",                         default: 0}
BATTLER_EFFECTS[PBEffects::ZeoDisable]        = {name: "State of Disabling Zeo Powers",                         default: 0}
BATTLER_EFFECTS[PBEffects::Reformation]        = {name: "State of Reformation",                           default: 0}
BATTLER_EFFECTS[PBEffects::Disorient]        = {name: "How long disorienting lasts",                           default: 0}
BATTLER_EFFECTS[PBEffects::LuminousFlash]        = {name: "Luminous Flash number of rounds remaining",
default: 0}

#Sides
SIDE_EFFECTS[PBEffects::CosmicGas]        = {name: "Cosmic Gas duration",
default: 0}
SIDE_EFFECTS[PBEffects::FissionField]        = {name: "Fission Field exists",
default: false}

end


class Battle::Battler
alias custom_pbInitEffects pbInitEffects
  def pbInitEffects(batonPass)
    custom_pbInitEffects(batonPass)
    @effects[PBEffects::PowerCrouch]                = false
    @effects[PBEffects::PurityCoat]                = false
    @effects[PBEffects::Eternity]                = false
    @effects[PBEffects::ZeoDisable]                = 0
    @effects[PBEffects::Immobilize]                = 0
    @effects[PBEffects::Reformation]                = 0
    @effects[PBEffects::LuminousFlash]    = 0
    @effects[PBEffects::Disorient]    = 0

  
  end
  
  end