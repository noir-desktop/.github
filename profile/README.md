<div align="center">

<img src="https://raw.githubusercontent.com/noir-desktop/.github/main/branding/avatar.png" width="160" height="160" alt="Noir Desktop logo: a white n with an amber dot on near-black">

# Noir Desktop

**An ecosystem for Wayland, for Umbriel, Niri and Hyprland.**

Built with [Quickshell](https://quickshell.org) and [Rust](https://www.rust-lang.org). Near-black, one amber accent.

[![Website](https://img.shields.io/badge/WEBSITE-NOIR--DESKTOP.DEV-F5A623?labelColor=18181B&style=flat-square)](https://noir-desktop.dev)
[![License](https://img.shields.io/badge/LICENSE-MIT-F5A623?labelColor=18181B&style=flat-square)](https://opensource.org/license/mit)

</div>

## Why

If you assemble a desktop from separate parts, each part ships its own idea of "dark". A color change then means editing a dozen config files, and some always get missed. A general-purpose launcher or shell adds features you maintain and trust without using. Noir Desktop keeps each app small and draws every color from one palette.

## Who it is for

These are personal projects, built for one setup: CachyOS, with both compositors implemented and tested. Other Wayland setups may work, but they are not tested. The goal is a desktop that fits its maintainer, not feature parity with larger shells.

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
