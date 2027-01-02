{ lib, pkgs }:
let
  # A helper function to fetch Modrinth packages from some constraints, precomputing their hashes.
  # This is deterministic if all arguments are provided. Otherwise, it defaults to picking the latest stable version.
  fetchModrinth =
    {
      project,
      gameVersion,
      loader,
      # One-of "alpha", "beta", or "release". If no channel or version is provided, the channel is assumed to be "release" (stable).
      channel ? null,
      # When a version is provided, fetchModrinth will pick it and error if ambiguous (i.e. from version numbers shared between channels).
      # If a version is not provided, fetchModrinth will pick the most recent version. This relies upon Modrinth's ordering of releases.
      version ? null,
    }:
    let
      # NOTE: impure builtins.fetchurl respects Nix's tarball-ttl (default 1 hour)
      url = "https://api.modrinth.com/v2/project/${project}/version";
      filters = [
        "include_changelog=false"
        "loaders=%5B%22${loader}%22%5D"
        "game_versions=%5B%22${gameVersion}%22%5D"
      ];
      versions =
        builtins.fetchurl {
          url = url + "?" + (lib.concatStringsSep "&" filters);
          name = "modrinth-${project}-${loader}-${gameVersion}-${
            if version == null then "latest" else version
          }.json";
        }
        |> builtins.readFile
        |> builtins.fromJSON;
      matches =
        versions
        |> builtins.filter (
          v:
          (version == null || v.version_number == version)
          && (channel == null || v.version_type == channel)
          && (channel != null || version != null || v.version_type == "release")
        );
      versionName = if version == null then "<latest>" else version;
      channelName = if channel == null then "stable" else channel;
      release =
        lib.throwIf (matches == [ ])
          "${project} has no ${channelName} ${loader} build ${versionName} for ${gameVersion}"
          (
            lib.throwIf (version != null && builtins.length matches != 1) (
              if channel == null then
                "${project} has ambiguous version ${versionName}; provide channel (\"alpha\", \"beta\", \"release\") to identify"
              else
                "${project} ${versionName} on channel ${channelName} is ambiguously identified; use pkgs.fetchurl { url, hash } directly"
            ) matches
            |> builtins.head
          );
      file = release.files |> lib.findFirst (f: f.primary or false) (release.files |> builtins.head);
    in
    pkgs.fetchurl {
      url = file.url;
      sha512 = file.hashes.sha512;
    };
in
fetchModrinth
