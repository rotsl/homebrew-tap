<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Rohan R
-->

# noCUDA Homebrew distribution

noCUDA is an experimental CUDA-independent compute runtime. This tap distributes precompiled CLI binaries for Apple Silicon macOS and x86-64 GNU/Linux. The private development workspace is not required.

## Installation

```sh
brew install rotsl/tap/nocuda
nocuda --version
nocuda self-test --backend cpu
```

On supported Apple Silicon systems:

```sh
nocuda self-test --backend metal --require-gpu --strict
```

Use `brew upgrade rotsl/tap/nocuda` to update and `brew uninstall rotsl/tap/nocuda` to remove the package. Review the formula before trusting it. On Homebrew versions requiring explicit trust, trust only this formula.

## Scope

Developer preview. CPU execution and predefined FP32 Metal operations are supported within the tested scope. The Linux build includes accelerator diagnostics and incomplete backend interfaces. Native NVIDIA and TPU computation and general CUDA application compatibility are not implemented. Linux requires GNU libc; the build baseline is Ubuntu 22.04. The macOS binary uses Apple system frameworks and an ad-hoc signature; it is not Developer ID signed or notarised. Compatibility with every OS version or configuration is not claimed. Do not disable platform security checks to install this package.

Package archives and SHA-256 checksums are attached to versioned releases. Licence and dependency notices are installed with the package. Homebrew is the supported public distribution channel.
