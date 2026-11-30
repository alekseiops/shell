# my-changes branch

This branch carries the multi-edge bar adaptation of upstream PR #2076
(`6e75968241e8a47f65fad5c93ac88b180489b991`), tray/Dashboard transition
arbitration, and NixOS packaging fixes.

Fonts, font sizes, design tokens, and the default bar position retain upstream
defaults. There is no hardcoded Hack font, compact-bar preset, wallpaper path,
username, or Qt scale factor. Set those in each host's Home Manager configuration.

## Flake input

After this branch is pushed:

```nix
inputs.caelestia-shell.url = "github:alekseiops/shell/my-changes";
```

Keep the shell's pinned nixpkgs/Quickshell inputs unless updating them deliberately.
They provide the matching Qt version independently of the host's nixpkgs.

## Application launcher

The launcher starts applications with `uwsm app -t service` so they inherit the
user session's environment, including Qt themes and plugin paths. Run the desktop
session under UWSM. The Nix package includes UWSM in its runtime dependencies.
GUI applications use their desktop entry ID; terminal applications retain the
configured terminal, command arguments and working directory.

## Home Manager

```nix
{ inputs, pkgs, ... }:
{
  imports = [ inputs.caelestia-shell.homeManagerModules.default ];

  programs.caelestia = {
    enable = true;
    cli.enable = true;
    settings.bar.position = "top";
  };
}
```

Optional host overrides (these values are examples, not fork defaults):

```nix
programs.caelestia = {
  package = inputs.caelestia-shell.packages.${pkgs.stdenv.hostPlatform.system}.with-cli.override {
    extraFonts = [ pkgs.hack-font ];
  };
  settings = {
    appearance.font.body.family = "Hack";
    appearance.font.body.medium.size = 12;
    bar.padding = 3;
    bar.workspaces.windowIconsRightPadding = 6;
    bar.workspaces.windowIconsSpacing = 8;
  };
  tokens.sizes.bar.innerWidth = 28;
  systemd.environment = [ "QT_SCALE_FACTOR=1" ];
};
```

`settings` generates `shell.json`; `tokens` generates `shell-tokens.json`. Only
specified values are overridden. Both files participate in systemd restart
triggers. Do not also declare these files manually through `xdg.configFile`.

`bar.padding = -1` (the default) derives padding from the existing padding token
and border thickness. Non-negative values override padding on either bar axis.
For a horizontal bar, total height is `tokens.sizes.bar.innerWidth + 2 * bar.padding`
when explicit padding is configured.

`bar.workspaces.windowIconsRightPadding` adds trailing space after application
icons inside each horizontal workspace, including its active highlight. It
defaults to `0`; negative values are treated as `0`. Empty workspaces and vertical
bars retain their original geometry. The available-width calculation includes
this padding when choosing how many application icons fit.

`bar.workspaces.windowIconsSpacing` adds spacing between application icon cells
inside each horizontal workspace. It defaults to `0`, with negative values
treated as `0`. Spacing is added only between icons, so an empty workspace or
one containing a single icon does not grow. It is included in the highlight width
and icon-count budget. For a compact bar with `innerWidth = 28`, start with `8`
to separate glyphs that are wider than their cells. Vertical bars are unchanged.

The Qt wrapper isolates inherited QML/plugin paths and uses Basic controls. It
does not force a scale factor, so `systemd.environment` can set it per host.

## NixOS password authentication

The Nix package uses `/etc/pam.d/quickshell` for password authentication. Enable
the corresponding policy in the NixOS configuration, separately from Home Manager:

```nix
{
  imports = [ inputs.caelestia-shell.nixosModules.default ];
  programs.caelestia.enable = true;
}
```

An existing `security.pam.services.quickshell = {};` declaration is sufficient
instead of importing this module. The generic QML source retains the upstream
PAM defaults; the substitution happens only when building the Nix package.

The CLI and community greeter remain upstream dependencies. This branch does not
install a display manager or copy any host-specific greeter configuration.
