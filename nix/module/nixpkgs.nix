# DESIGN: The module is currently anemic
#
# It used to make more sense when there was system-level logic to chose a
# Nixpkgs variant.  This used to be the case when there was a "-darwin" release.
#
# A more direct way to accomplish the same task is to consume nix-project
# dependencies directly from flake inputs.  That involves a touch of
# boilerplate, which is perhaps a small justification for keeping this module
# around.

{ lib, ... }:

let

  lookupOpt =
    { inputs', ... }:
    type:
    let
      name = "nixpkgs-${type}";
    in
    inputs'."${name}".legacyPackages or inputs'.nix-project.legacyPackages.nixpkgs."${type}";

in
{
  config = {
    perSystem =
      {
        system,
        inputs',
        ...
      }:
      let
        args = { inherit inputs' system; };
      in
      {
        config._module.args.nixpkgs = lib.mkDefault {
          master = lookupOpt args "master";
          unstable = lookupOpt args "unstable";
          previous = lookupOpt args "previous";
          stable = lookupOpt args "stable";
        };
      };
  };
}
