# SPDX-FileCopyrightText: 2026 Rohan R
# SPDX-License-Identifier: Apache-2.0

class MarkallMacos < Formula
  desc "Local split-view editor with live mathematical plots"
  homepage "https://github.com/rotsl/MarkAll"
  url "https://github.com/rotsl/MarkAll/releases/download/markall-macos-v0.1.0/markall-macos-0.1.0-arm64.tar.gz"
  version "0.1.0"
  sha256 "e80a390017dfe8d6721a51aa03c71cbfffa8820523578804c02e9f4efaa0fe14"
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
