# SPDX-FileCopyrightText: 2026 Rohan R
# SPDX-License-Identifier: Apache-2.0

class MarkallMacos < Formula
  desc "Local split-view editor with live mathematical plots"
  homepage "https://crates.io/crates/markall-macos"
  url "https://github.com/rotsl/homebrew-tap/releases/download/markall-macos-v0.2.0/markall-macos-0.2.0-arm64.tar.gz"
  version "0.2.0"
  sha256 "08cf499a75b7c4d52861bd706908bf5cad0197ed7d10eae5bd4ff3bd8958cf5f"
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
