# SPDX-FileCopyrightText: 2026 Rohan R
# SPDX-License-Identifier: Apache-2.0

cask "markall-rust" do
  version "0.1.0"
  sha256 "7c7255b1f04eafab6093feeff87b7482d9c4fd6798015b9a89bf81eb6975804e"

  url "https://github.com/rotsl/homebrew-tap/releases/download/markall-macos-v#{version}/markall-macos-#{version}-arm64.zip"
  name "MarkAll Rust"
  desc "Local split-view editor with live mathematical plots"
  homepage "https://crates.io/crates/markall-macos"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "MarkAll Rust.app"
end
