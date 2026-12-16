# SPDX-FileCopyrightText: 2026 Rohan R
# SPDX-License-Identifier: Apache-2.0

cask "markall-rust" do
  version "0.1.0"
  sha256 "253a30ca5a32b39da2a01f10a318e8b2127e7350076349ed8711a24520f27caf"

  url "https://github.com/rotsl/MarkAll/releases/download/markall-macos-v#{version}/markall-macos-#{version}-arm64.zip"
  name "MarkAll Rust"
  desc "Local split-view editor with live mathematical plots"
  homepage "https://github.com/rotsl/MarkAll/"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "MarkAll Rust.app"
end
