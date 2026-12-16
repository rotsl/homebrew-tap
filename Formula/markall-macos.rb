# SPDX-FileCopyrightText: 2026 Rohan R
# SPDX-License-Identifier: Apache-2.0

class MarkallMacos < Formula
  desc "Local split-view editor with live mathematical plots"
  homepage "https://github.com/rotsl/MarkAll"
  url "https://github.com/rotsl/MarkAll/releases/download/markall-macos-v0.1.0/markall-macos-0.1.0-arm64.tar.gz"
  version "0.1.0"
  sha256 "2020df9766af7dad443420b3895f66078af28623075acc462dc87ae46e61c971"
  license "Apache-2.0"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    bin.install "bin/markall-macos"
    (prefix/"licenses").install "LICENSE", "NOTICE", "licenses"
  end

  test do
    assert_equal "markall-macos #{version}", shell_output("#{bin}/markall-macos --version").strip
    (testpath/"model.ma").write "~~~computed\na = 2 + 3\n~~~\n"
    assert_match "a = 5", shell_output("#{bin}/markall-macos --inspect model.ma")
  end
end
