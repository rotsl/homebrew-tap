# SPDX-FileCopyrightText: 2026 Rohan R
# SPDX-License-Identifier: Apache-2.0

cask "markall-rust" do
  version "0.2.0"
  sha256 "a0762a201f9e2dcfee40afea60be53946756944ddb4f6c1f9646ca52d65de003"

  url "https://github.com/rotsl/homebrew-tap/releases/download/markall-macos-v#{version}/markall-macos-#{version}-arm64.zip"
  name "MarkAll Rust"
  desc "Local split-view editor with live mathematical plots"
  homepage "https://crates.io/crates/markall-macos"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "MarkAll Rust.app"
end
