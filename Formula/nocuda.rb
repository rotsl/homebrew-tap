# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Rohan R
class Nocuda < Formula
  desc "Experimental CUDA-independent compute runtime"
  homepage "https://github.com/rotsl/homebrew-tap"
  version "0.1.1"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/rotsl/homebrew-tap/releases/download/v0.1.1/nocuda-0.1.1-darwin-arm64.tar.gz"
    sha256 "b62081a765a158d34f5fc2e0d285259f6820bf630616c2c79c697d6c2ac1aa92"
  end
  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/rotsl/homebrew-tap/releases/download/v0.1.1/nocuda-0.1.1-linux-x86_64.tar.gz"
    sha256 "f916c3823fbbeb2fda6313bc490e561bbdfa270d9ec30c64749c80bb5bdb7a6e"
  end

  def install
    bin.install "bin/nocuda"
    (prefix/"licenses").install "LICENSE", "NOTICE", "THIRD_PARTY_NOTICES.md", "third-party"
    doc.install "INSTALL.md", "DEPENDENCIES.md", "DEPENDENCY-INVENTORY.json", "BUILD-INFO.json"
  end

  test do
    assert_equal "nocuda 0.1.1", shell_output("#{bin}/nocuda --version").strip
    system bin/"nocuda", "self-test", "--backend", "cpu"
  end
end
