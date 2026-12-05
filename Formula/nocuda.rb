# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Rohan R
class Nocuda < Formula
  desc "Experimental CUDA-independent compute runtime"
  homepage "https://github.com/rotsl/homebrew-tap"
  version "0.1.2"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/rotsl/homebrew-tap/releases/download/v0.1.2/nocuda-0.1.2-darwin-arm64.tar.gz"
    sha256 "706496b31b7560c4e3f1744eb439d51fd8f154748047ddaf55905c8cc4f70ec3"
  end
  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/rotsl/homebrew-tap/releases/download/v0.1.2/nocuda-0.1.2-linux-x86_64.tar.gz"
    sha256 "83098f2fc25dd0158824a7c939ed8726ec72519c7e1e4d827ddd1d2ecce3de76"
  end

  def install
    bin.install "bin/nocuda"
    (prefix/"licenses").install "LICENSE", "NOTICE", "THIRD_PARTY_NOTICES.md", "third-party"
    doc.install "INSTALL.md", "DEPENDENCIES.md", "DEPENDENCY-INVENTORY.json", "BUILD-INFO.json"
  end

  test do
    assert_equal "nocuda 0.1.2", shell_output("#{bin}/nocuda --version").strip
    system bin/"nocuda", "self-test", "--backend", "cpu"
  end
end
