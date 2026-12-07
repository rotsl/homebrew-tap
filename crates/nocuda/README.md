# noCUDA

Experimental CUDA-independent compute runtime.

This crate contains the public distribution launcher, not the
core noCUDA implementation. It downloads an existing compiled
release and verifies pinned SHA-256 checksums before execution.

## Developer preview

This distribution corresponds to noCUDA v0.1.2.

## Supported platforms

- macOS ARM64
- Linux x86-64

The launcher requires curl and an internet connection for its
initial binary download.

## Installation

After publication:

    cargo install nocuda --locked

## Validation

    nocuda --version
    nocuda self-test --backend cpu

## Homebrew

    brew install rotsl/tap/nocuda

## Licences

The complete platform-specific licence and notice bundle is
retained in the downloaded distribution.

Display its location using:

    nocuda --distribution-licenses

The launcher is licensed under Apache-2.0.

## Releases

https://github.com/rotsl/homebrew-tap/releases

## Cargo Binstall

Direct precompiled-binary installation through Cargo Binstall
is not supported in this developer preview.

The direct installation test successfully installed the
noCUDA executable, but did not retain the accompanying
licence and third-party notice bundle.

Use the supported installation route:

    cargo install nocuda --locked

The public launcher verifies the pinned release archive
and executable SHA-256 checksums and retains the
distribution licence bundle.

Cargo Binstall source-compilation fallback has not been
validated as a supported installation method.
