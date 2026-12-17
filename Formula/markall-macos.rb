# SPDX-FileCopyrightText: 2026 Rohan R
# SPDX-License-Identifier: Apache-2.0

class MarkallMacos < Formula
  desc "Local split-view editor with live mathematical plots"
  homepage "https://crates.io/crates/markall-macos"
  url "https://github.com/rotsl/homebrew-tap/releases/download/markall-macos-v0.1.0/markall-macos-0.1.0-arm64.tar.gz"
  version "0.1.0"
  sha256 "45ce89a0d6c8c5702bd4e54dabf4cd1a103cc65aa36fd8581bad2f9546b7dc81"
  license "Apache-2.0"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    bin.install "bin/markall-macos"
    pkgshare.install "Examples"
    (prefix/"licenses").install "LICENSE", "NOTICE", "licenses"
  end

  test do
    assert_path_exists pkgshare/"Examples/00 Start here.ma"
    assert_equal "markall-macos #{version}", shell_output("#{bin}/markall-macos --version").strip
    (testpath/"model.ma").write "~~~computed\na = 2 + 3\n~~~\n"
    assert_match "a = 5", shell_output("#{bin}/markall-macos --inspect model.ma")
  end
end
