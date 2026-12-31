{
  callPackage,
  lib,
  writeShellScriptBin,
  minecraft-server,
  jre_headless,
  loaderVersion,
  loaderDrv,
  loader ? (
    callPackage loaderDrv {
      inherit loaderVersion jre_headless;
      gameVersion = minecraft-server.version;
    }
  ),
  extraJavaArgs ? "",
  extraMinecraftArgs ? "",
}:
let
  pname = "minecraft-server";
  version = "${minecraft-server.version}-${loader.loaderName}-${loader.loaderVersion}";
  passthru = {
    inherit loader;
    java = jre_headless;
  };
in
(writeShellScriptBin "minecraft-server" "exec ${lib.getExe jre_headless} -D${loader.propertyPrefix}.gameJarPath=${minecraft-server}/lib/minecraft/server.jar ${extraJavaArgs} $@ -jar ${loader}/lib/minecraft/launch.jar nogui ${extraMinecraftArgs}")
// passthru
// {
  inherit pname version passthru;
  name = "${pname}-${version}";
}
