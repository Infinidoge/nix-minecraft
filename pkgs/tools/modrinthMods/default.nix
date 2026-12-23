{
  lib,
  pkgs,
  fetchModrinth,
}:
let
  # A helper function to merge together all the provided Modrinth mods.
  # Mods can be either a string (denoting the project) or an attribute set.
  # The default arguments will be provided to all mods. (The loader and game version are useful to set this way.)
  modrinthMods =
    defaultArgs: mods:
    pkgs.linkFarmFromDrvs "mods" (
      map (
        mod: fetchModrinth (defaultArgs // (if builtins.isAttrs mod then mod else { project = mod; }))
      ) mods
    );
in
modrinthMods
