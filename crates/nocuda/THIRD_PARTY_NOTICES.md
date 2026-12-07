# noCUDA binary distribution notices

The complete platform-specific licence bundle is preserved in the installed distribution.


## darwin-arm64

<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Rohan R
-->

# Third-party notices

noCUDA original code is Copyright 2026 Rohan R, Apache-2.0.

## Dependencies

- serde: MIT OR Apache-2.0. Copyright serde contributors.
- serde_json: MIT OR Apache-2.0. Copyright serde contributors.

## Referenced upstream projects (architectural inspiration, not vendored)

These projects informed the design of noCUDA. Their source is not vendored in this repository; metal-rs is also a Cargo dependency. See `docs/upstream-research.md` for the full list with
licences and inspection revisions.

- Mesa / NVK / NAK (MIT) - NVIDIA compiler and Vulkan driver research.
- Nouveau DRM (GPL-2.0) - open NVIDIA kernel driver research.
- QuixiAI nvdriver - independent NVIDIA userspace research.
- tinygrad / TinyGPU (MIT) - portable GPU backend research.
- ZLUDA (see the recorded revision and licence in `docs/upstream-research.md`) - CUDA API translation research.
- mlx, metal-rs, objc2 (see upstream licence notices) - Apple Silicon research.

Where a referenced project is GPL or LGPL, noCUDA does not incorporate its
source; it implements the necessary interfaces independently under Apache-2.0.

## Optional backend dependencies

The Metal build uses metal and objc directly, with block retained as a transitive dependency; Vulkan uses ash, and the NVIDIA
feature declares libc. Consult the resolved Cargo.lock and each dependency's
upstream licence and copyright notices, including transitive dependencies.
This list is not a complete redistribution licence inventory.


## linux-x86_64

<!--
SPDX-License-Identifier: Apache-2.0
Copyright 2026 Rohan R
-->

# Third-party notices

noCUDA original code is Copyright 2026 Rohan R, Apache-2.0.

## Dependencies

- serde: MIT OR Apache-2.0. Copyright serde contributors.
- serde_json: MIT OR Apache-2.0. Copyright serde contributors.

## Referenced upstream projects (architectural inspiration, not vendored)

These projects informed the design of noCUDA. Their source is not vendored in this repository; metal-rs is also a Cargo dependency. See `docs/upstream-research.md` for the full list with
licences and inspection revisions.

- Mesa / NVK / NAK (MIT) - NVIDIA compiler and Vulkan driver research.
- Nouveau DRM (GPL-2.0) - open NVIDIA kernel driver research.
- QuixiAI nvdriver - independent NVIDIA userspace research.
- tinygrad / TinyGPU (MIT) - portable GPU backend research.
- ZLUDA (see the recorded revision and licence in `docs/upstream-research.md`) - CUDA API translation research.
- mlx, metal-rs, objc2 (see upstream licence notices) - Apple Silicon research.

Where a referenced project is GPL or LGPL, noCUDA does not incorporate its
source; it implements the necessary interfaces independently under Apache-2.0.

## Optional backend dependencies

The Metal build uses metal and objc directly, with block retained as a transitive dependency; Vulkan uses ash, and the NVIDIA
feature declares libc. Consult the resolved Cargo.lock and each dependency's
upstream licence and copyright notices, including transitive dependencies.
This list is not a complete redistribution licence inventory.
