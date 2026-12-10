# JDownloader 2 — NixOS / Home Manager flake

Packages [JDownloader 2](https://jdownloader.org/jdownloader2) from the
official self-updating launcher jar, plus a Home Manager module, a NixOS
module and a daily GitHub Actions workflow that bumps the launcher when
upstream publishes a new build.

## Layout

```
flake.nix                        flake outputs (packages, overlays, modules)
sources.nix                      jar URL, build-date version and hash
packages/jdownloader2.nix        the package derivation
packages/jdownloader2-wrapper.sh runtime wrapper (seeds a writable jar)
packages/jdownloader2.desktop    desktop entry
modules/home-manager.nix         Home Manager module
modules/nixos.nix                NixOS module
scripts/update.sh                refreshes sources.nix from upstream
.github/workflows/update.yml     daily update workflow
```

## Usage

Add the flake as an input and follow `nixpkgs`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    jdownloader2.url = "github:Atlas-BES/jdownloader-flake";
    jdownloader2.inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

### Home Manager

```nix
{
  imports = [ inputs.jdownloader2.homeManagerModules.default ];

  programs.jdownloader2.enable = true;
  # programs.jdownloader2.headless = true;   # servers, use MyJDownloader
}
```

### NixOS

```nix
{
  imports = [ inputs.jdownloader2.nixosModules.default ];

  programs.jdownloader2.enable = true;
}
```

### Without the modules

```sh
nix run github:Atlas-BES/jdownloader-flake
nix build github:Atlas-BES/jdownloader-flake#jdownloader2
```

Or use the overlay:

```nix
{
  nixpkgs.overlays = [ inputs.jdownloader2.overlays.default ];
  environment.systemPackages = [ pkgs.jdownloader2 ];
}
```

## Notes

- JDownloader is **unfree** software. The flake's own `nixpkgs` instance sets
  `allowUnfree = true`; if you consume the package through the overlay, make
  sure your configuration does too.
- JDownloader updates itself at runtime. The jar in the store is only a seed;
  the wrapper copies it to `${XDG_DATA_HOME:-~/.local/share}/jdownloader` (or
  `$JDOWNLOADER_HOME`) where the updater can write `Core.jar`, `update/`, etc.
- Set `JDOWNLOADER_JVM_OPTS` to pass extra JVM flags, e.g.
  `JDOWNLOADER_JVM_OPTS="-Xmx2g"`.

## Updating

`installer.jdownloader.org/JDownloader.jar` is overwritten in place, so there
is no version number to compare. `scripts/update.sh` derives a version from
the jar's build date (newest zip entry) and compares the content hash:

```sh
./scripts/update.sh            # rewrite sources.nix if upstream changed
nix build .#jdownloader2       # verify
```

The workflow runs that script every day at 04:17 UTC, builds the package,
runs `nix flake check`, and commits `sources.nix` if anything changed. It can
also be triggered manually from the Actions tab.