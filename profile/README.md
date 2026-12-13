# Noir Desktop

A Wayland desktop for Linux where the shell, the launcher and the colors are made together. Near-black surfaces, one amber accent.

## Why

If you assemble a desktop from separate parts, each part ships its own idea of "dark". A color change then means editing a dozen config files, and some always get missed. A general-purpose launcher or shell adds features you maintain and trust without using. Noir Desktop keeps each app small and draws every color from one palette.

## Projects

| Repository | What it is | Status |
|---|---|---|
| [noir-palette](https://github.com/noir-desktop/noir-palette) | Terminal Noir: one palette, generated into ports for more than 20 apps (Ghostty, Neovim, VS Code, GTK, btop and others) | `0.4.0`, before 1.0 |
| [noir-launcher](https://github.com/noir-desktop/noir-launcher) | One Wayland shortcut for apps, quick math and your own dotfiles scripts. Rust and GTK4 | Alpha |
| [noir-shell](https://github.com/noir-desktop/noir-shell) | A Quickshell shell for Umbriel/Niri: bottom bar, system panels, calendar and notifications | Early development, not public yet |

## Who it is for

These are personal projects, built for one setup: CachyOS with the [Umbriel](https://github.com/noctalia-dev/umbriel) and [Niri](https://github.com/YaLTeR/niri) compositors, both implemented and tested. Other Wayland setups may work, but they are not tested. The goal is a desktop that fits its maintainer, not feature parity with larger shells.

## Principles

- **One source of color.** The palette repository owns the tokens. Apps read them, they do not copy them.
- **Small on purpose.** An app does a few things and starts fast.
- **Honest status.** Each repository states what works today. Nothing is listed here before it exists.

## Security

Each repository documents the local and network surfaces it opens in its own Security section. Read it before installing.

## Contributing

Each repository explains how to report a problem. Replies are not guaranteed, since these are personal projects.

## License

MIT, in every repository.
