{
  lib,
  mkTextileServer,
  vanillaServers,
}:

let
  game_locks = lib.importJSON ./game_locks.json;
  loader_locks = lib.importJSON ./loader_locks.json;

  inherit (lib.our) escapeVersion latestVersion;

  latestLoaderVersion = latestVersion loader_locks;

  mkServer =
    gameVersion:
    let
      vanilla-server = vanillaServers."vanilla-${escapeVersion gameVersion}";
    in
    mkTextileServer {
      loaderVersion = latestLoaderVersion;
      loaderDrv = ./loader.nix;
      minecraft-server = vanilla-server;
      jre_headless = vanilla-server.java;
    };

  gameVersions = lib.attrNames game_locks;
  latestGameVersion = latestVersion game_locks;

  packagesRaw = lib.genAttrs gameVersions mkServer;
  packages = lib.mapAttrs' (
    version: drv: lib.nameValuePair "quilt-${escapeVersion version}" drv
  ) packagesRaw;
in
lib.recurseIntoAttrs (
  packages
  // {
    quilt = builtins.getAttr "quilt-${escapeVersion latestGameVersion}" packages;
  }
)
