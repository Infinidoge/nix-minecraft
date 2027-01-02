{
  lib,
  mkTextileLoader,
  jre_headless,
  loaderVersion,
  gameVersion,
}:
let
  loader_lock = (lib.importJSON ./loader_locks.json).${loaderVersion};
  game_lock = (lib.importJSON ./game_locks.json).${gameVersion};
in
mkTextileLoader {
  loaderName = "quilt";
  inherit loaderVersion gameVersion jre_headless;
  serverLaunch = "org.quiltmc.loader.impl.launch.server.QuiltServerLauncher";
  inherit (loader_lock) mainClass;
  libraries = loader_lock.libraries ++ game_lock.libraries;
}
