<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Rohan R
-->

# noCUDA — Homebrew and Cargo Distribution

**noCUDA** is an experimental CUDA-independent compute runtime.

This repository provides public, precompiled noCUDA CLI binaries for supported macOS and Linux platforms, a Homebrew formula, and a Rust distribution launcher published on crates.io.

The core noCUDA implementation is maintained in a private development repository. **The private implementation source is not included in this public distribution.**

## Installation

### Option 1: Homebrew

Install noCUDA using the public Homebrew tap:

```bash
brew install rotsl/tap/nocuda
```

Verify the installation:

```bash
nocuda --version
nocuda self-test --backend cpu
```

Upgrade:

```bash
brew upgrade rotsl/tap/nocuda
```

Uninstall:

```bash
brew uninstall rotsl/tap/nocuda
```

Review the formula before trusting it. On Homebrew versions requiring explicit trust, trust only this formula.

### Option 2: Cargo (crates.io)

Install the public Rust distribution launcher:

```bash
cargo install nocuda --locked
```

Alternatively, install the exact published version:

```bash
cargo install nocuda --version 0.1.2 --locked
```

Verify the installation:

```bash
nocuda --version
nocuda self-test --backend cpu
```

Inspect the installed distribution's licence directory:

```bash
nocuda --distribution-licenses
```

**How the Cargo distribution works:**

The Cargo package contains a public Rust launcher, not the private noCUDA runtime implementation. On first execution, the launcher:

1. Determines the supported operating system and architecture.
2. Downloads the appropriate precompiled binary archive from a versioned public GitHub release using `curl`.
3. Verifies the pinned SHA-256 archive checksum.
4. Extracts the distribution and verifies the executable checksum.
5. Retains the accompanying licence and third-party notice bundle.
6. Executes the verified noCUDA binary.

The first execution requires an internet connection and `curl`. Subsequent executions can use the cached binary.

The current Cargo distribution is available at:

**https://crates.io/crates/nocuda**

## Supported Platforms

| Platform | Architecture | Distribution |
|---|---|---|
| macOS | Apple Silicon ARM64 | Homebrew and Cargo |
| Linux | x86-64, GNU libc | Homebrew and Cargo |
| Windows | — | Not supported |

The Linux build baseline is Ubuntu 22.04.

The macOS binary uses Apple system frameworks and an ad-hoc signature. It is not Developer ID signed or notarised.

Compatibility with every operating-system version or configuration is not guaranteed. Do not disable platform security checks to install this package.

## Commands

Check the installed version:

```bash
nocuda --version
```

List available devices:

```bash
nocuda devices
```

Inspect the host environment:

```bash
nocuda doctor
```

Display runtime capabilities:

```bash
nocuda capabilities
```

Run CPU validation:

```bash
nocuda self-test --backend cpu
```

On supported Apple Silicon systems, test the Metal backend:

```bash
nocuda self-test --backend metal --require-gpu --strict
```

Display available CLI options:

```bash
nocuda --help
```

## Current Capabilities and Limitations

noCUDA is a **developer preview**, not a complete CUDA replacement.

Within the tested scope:

- CPU execution is supported.
- Predefined FP32 Metal operations are supported on compatible Apple Silicon systems.
- CPU self-tests include vector addition, matrix multiplication, reduction, softmax, synchronisation and cleanup.
- The Linux distribution provides accelerator diagnostics and incomplete backend interfaces.
- General CUDA application compatibility is not implemented.
- Native NVIDIA GPU computation is not implemented.
- TPU computation is not implemented.
- Not all GPU operations or configurations are supported.

A successful installation or CPU self-test does not establish general CUDA compatibility.

## Release Verification

Versioned release archives are available from:

https://github.com/rotsl/homebrew-tap/releases

The public distribution uses SHA-256 checksums to verify released artifacts.

The Cargo launcher validates pinned archive and executable hashes before running the downloaded runtime.

The released binary distributions include their licence and dependency documentation, together with internal file-integrity manifests.

### Validated release

- **Version:** `0.1.2`
- **macOS:** ARM64
- **Linux:** x86-64
- **Cargo registry:** crates.io
- **Installation:** `cargo install nocuda --locked`

Both macOS ARM64 and Linux x86-64 registry installation tests passed in the production release workflow.

[View the v0.1.2 publication workflow](https://github.com/rotsl/homebrew-tap/actions/runs/47934642848)

## Licences and Third-Party Notices

The public noCUDA Rust distribution launcher is licensed under **Apache License 2.0**.

The precompiled runtime includes separate platform-specific licence and third-party dependency notices.

The distributed licence bundle can be located using:

```bash
nocuda --distribution-licenses
```

### block 0.1.6 — Missing notice disposition

During the recorded upstream investigation of `block` version `0.1.6`:

- The package declared the MIT licence.
- The declared author was Steven Sheldon.
- The upstream version tag and corresponding revision were identified.
- A standalone original copyright and permission notice was not recovered.
- The documented notice disposition is **NO NOTICE FOUND**.

Upstream repository:

https://github.com/SSheldon/rust-block

Identified upstream revision:

`47178790cfc9d4a8b092051d8b413b78bd31254a`

I accepted documenting the missing-notice exception for distribution.

This classification does not create a replacement licence, waive upstream obligations or establish independent legal compliance.

See the [public third-party notices](crates/nocuda/THIRD_PARTY_NOTICES.md) for the recorded evidence and disposition.

## Cargo Binstall

Direct precompiled-binary installation using `cargo binstall` is **not supported** in this developer preview.

The tested direct Binstall installation did not retain the required licence and third-party notice bundle.

Use the supported Cargo installation method instead:

```bash
cargo install nocuda --locked
```

This builds the public launcher and allows it to download, verify and retain the complete platform-specific distribution.

Cargo Binstall's source-compilation fallback has not been validated as a supported installation method.

## Repository Layout

```text
homebrew-tap/
├── .github/
│   └── workflows/
├── Formula/
│   └── nocuda.rb
├── crates/
│   └── nocuda/
│       ├── Cargo.toml
│       ├── Cargo.lock
│       ├── LICENSE
│       ├── NOTICE
│       ├── THIRD_PARTY_NOTICES.md
│       ├── README.md
│       └── src/
│           ├── main.rs
│           └── release.rs
├── scripts/
│   └── crates/
├── LICENSE
├── NOTICE
└── README.md
```

The repository provides the distribution infrastructure. It is not the private development workspace.

## Public Distribution Links

- **Crates.io:** https://crates.io/crates/nocuda
- **Homebrew formula:** [Formula/nocuda.rb](Formula/nocuda.rb)
- **GitHub releases:** https://github.com/rotsl/homebrew-tap/releases
- **Public Cargo launcher:** [crates/nocuda](crates/nocuda)
- **Third-party notices:** [crates/nocuda/THIRD_PARTY_NOTICES.md](crates/nocuda/THIRD_PARTY_NOTICES.md)
- **Production publication validation:** https://github.com/rotsl/homebrew-tap/actions/runs/47934642848

## Development Status

noCUDA remains experimental. The distribution and installation checks are intended to establish artifact integrity and functionality within the tested scope, not production readiness or complete API compatibility.

**Current public release: v0.1.2 — Developer Preview.**

## MarkAll for Apple silicon

[MarkAll](https://github.com/rotsl/MarkAll/tree/devel/Rust) is a local text editor for M-series Macs running macOS 14 or later. Open a document in Split view or choose **Example** to try a live plot. The Rust engine runs calculations on the CPU. The app sends no telemetry.

### Cargo and crates.io

The Rust package is named `markall-macos`. With Rust 1.85 or later and the Xcode Command Line Tools installed, build the preview directly from the development branch.

```sh
git -c init.defaultObjectFormat=sha256 clone --single-branch --branch devel --depth 1 https://github.com/rotsl/MarkAll.git
cargo install --locked --path MarkAll/Rust
markall-macos --version
```

Once version 0.1.0 is published on crates.io, install it with `cargo install --locked markall-macos --version 0.1.0`.

### Homebrew

The [app cask](Casks/markall-rust.rb) and [command-line formula](Formula/markall-macos.rb) require the macOS archives from the upcoming `markall-macos-v0.1.0` [MarkAll release](https://github.com/rotsl/MarkAll/releases). Until those files are available, use the Cargo command above.

After release, install the app with `brew install --cask rotsl/tap/markall-rust` or the command-line package with `brew install rotsl/tap/markall-macos`. Both include the same editor.
