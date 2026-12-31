{
  callPackage,
  lib,
  pkgs,
  stdenvNoCC,
}:
let
  javaVersions = callPackage ../pkgs/java-versions.nix { };

  assertJava =
    label: expected: server:
    let
      expectedPath = "${expected}";
      directPath = "${server.java}";
      passthruPath = "${server.passthru.java}";
    in
    assert lib.assertMsg (
      expectedPath == directPath && expectedPath == passthruPath
    ) "jdk-selection: ${label} expected '${expectedPath}', got '${directPath}' / '${passthruPath}'";
    true;

  assertLoaderJava =
    label: expected: server:
    let
      expectedPath = "${expected.out or expected}";
      actualInputs = map (x: "${x}") server.loader.nativeBuildInputs;
    in
    assert lib.assertMsg (
      actualInputs == [ expectedPath ]
    ) "jdk-selection: ${label} loader expected '${expectedPath}', got '${toString actualInputs}'";
    true;

  velocity34Name = lib.findFirst (lib.hasPrefix "velocity-3_4_0-") null (
    lib.attrNames pkgs.velocityServers
  );
  paperMcVersion = drv: lib.head (lib.splitString "-" drv.version);

  checks = [
    (lib.assertMsg (lib.all (j: lib.hasInfix "headless" j.name) [
      javaVersions.jdk11
      javaVersions.jdk17
      javaVersions.jdk21
      javaVersions.jdk25
    ]) "jdk11+ must resolve to headless packages")
    (lib.assertMsg (javaVersions.getLatest 8 == javaVersions.jdk8) "Java 8 must resolve to jdk8")
    (assertJava "vanilla-server" javaVersions.latest pkgs.vanilla-server)
    (assertJava "vanilla-1_8_9" javaVersions.jdk8 pkgs.vanillaServers.vanilla-1_8_9)
    (assertJava "fabric-server" pkgs.vanilla-server.java pkgs.fabric-server)
    (assertLoaderJava "fabric-server" pkgs.vanilla-server.java pkgs.fabric-server)
    (assertJava "quilt-server" pkgs.vanilla-server.java pkgs.quilt-server)
    (assertLoaderJava "quilt-server" pkgs.vanilla-server.java pkgs.quilt-server)
    (assertJava "legacy-fabric-1_8_9" pkgs.vanillaServers.vanilla-1_8_9.java
      pkgs.legacyFabricServers.legacy-fabric-1_8_9
    )
    (assertLoaderJava "legacy-fabric-1_8_9" pkgs.vanillaServers.vanilla-1_8_9.java
      pkgs.legacyFabricServers.legacy-fabric-1_8_9
    )
    (assertJava "neoforge-server" pkgs.vanilla-server.java pkgs.neoforge-server)
    (assertJava "paper-server" (javaVersions.getPaperRecommended (
      paperMcVersion pkgs.paper-server
    )) pkgs.paper-server)
    (assertJava "paper-1_19_4" javaVersions.jdk17 pkgs.paperServers.paper-1_19_4)
    (assertJava "purpur-server" (javaVersions.getPaperRecommended (
      paperMcVersion pkgs.purpur-server
    )) pkgs.purpur-server)
    (assertJava "velocity-server" javaVersions.latest pkgs.velocity-server)
    (assertJava "velocity-3_4_0" javaVersions.jdk21 pkgs.velocityServers.${velocity34Name})
  ];
in
assert lib.all lib.id checks;
stdenvNoCC.mkDerivation {
  name = "jdk-selection-check";
  phases = [ "installPhase" ];
  installPhase = ''mkdir "$out"'';
}
