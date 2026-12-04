# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Rohan R
class Nocuda < Formula
  desc "Experimental CUDA-independent compute runtime"
  homepage "https://github.com/rotsl/homebrew-tap"
  version "0.1.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/rotsl/homebrew-tap/releases/download/v0.1.0/nocuda-0.1.0-darwin-arm64.tar.gz"
    sha256 "c3ee2a3c9ae6f69c8ffcdd14bcb43be726df167d1a501a5e12bc3cb19d9e9508"
  end
  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/rotsl/homebrew-tap/releases/download/v0.1.0/nocuda-0.1.0-linux-x86_64.tar.gz"
    sha256 "82b3480c2c7413715051e05dc4e43b3713d135fe7ebb316649b6135549c7458d"
  end

  def install
    bin.install "bin/nocuda"
    (prefix/"licenses").install "LICENSE", "NOTICE", "THIRD_PARTY_NOTICES.md", "third-party"
    doc.install "INSTALL.md", "DEPENDENCIES.md", "DEPENDENCY-INVENTORY.json", "BUILD-INFO.json"
  end

  test do
    assert_equal "nocuda 0.1.0", shell_output("#{bin}/nocuda --version").strip
    system bin/"nocuda", "self-test", "--backend", "cpu"
  end
end
