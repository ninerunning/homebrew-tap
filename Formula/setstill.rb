# Homebrew formula for the setstill CLI.
#
# This file lives in the product repo so it versions with the code; the published
# copy belongs in the tap repo as:
#     ninerunning/homebrew-tap/Formula/setstill.rb
# which makes it installable as `brew install ninerunning/tap/setstill`.
#
# Binaries are built by scripts/package-cli.sh, which also drops them into
# site/public/dl/ for deployment. Keep binaries OUT of the tap repo: it is cloned
# by every user, and a single committed tarball turns a 30 KB clone into megabytes.
# Update `url` and the two sha256 values from dist/cli/<version>/SHA256SUMS.
#
# PUBLISHED BUT NOT YET SERVING: the tap is live (github.com/ninerunning/homebrew-tap),
# so `brew tap` and `brew trust` work today, but the URLs below 404 until
# setstill.net is deployed with the tarballs from scripts/package-cli.sh under /dl/.
# sha256 is the trust anchor, not the domain, so these can be moved to any host
# without weakening verification. Homebrew 7 also refuses to load a third-party tap
# formula until `brew trust ninerunning/tap` has run, once per machine.
# Everything except the deployment is final: version 2.0.0 and both sha256 values
# come from scripts/package-cli.sh on 2026-12-26, and the archives are reproducible
# (two consecutive runs produce byte-identical tarballs).
#
# Version policy: the CLI and the embedded engine share one semver line, starting
# at 2.0.0 to match the app's major. The app's marketing version moves on its own
# store cadence (2.2.0 today, embedding engine 2.0.x); the engine version in
# `doctor --json` and in project.setstill is the identity that actually matters.
#
# Local checks (requires Homebrew 7; --online is what catches a dead URL):
#     brew tap ninerunning/tap && brew trust ninerunning/tap
#     brew audit --strict --online --formula ninerunning/tap/setstill
#     brew install ninerunning/tap/setstill && brew test setstill
class Setstill < Formula
  desc "Render App Store, Google Play and HarmonyOS screenshot sets headlessly"
  homepage "https://setstill.net"
  version "2.0.0"
  # The binary is proprietary: free to use, not open source. The tap's own
  # files are MIT; this line is about the thing being installed.
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://setstill.net/dl/setstill-#{version}-arm64-apple-darwin.tar.gz"
      sha256 "a863a301e7c419f98f27b1da2df88eb2f324e4300b23828bb87f8270d0e3e663"
    else
      url "https://setstill.net/dl/setstill-#{version}-x86_64-apple-darwin.tar.gz"
      sha256 "2e3a75691fa20e92c15a0f38def31f7a247d3cf71e5c24b1542e85521a0274f2"
    end
  end

  def install
    bin.install "setstill-#{version}/setstill" => "setstill"
  end

  def caveats
    <<~EOS
      The CLI is free and needs no account. Store delivery (App Store Connect,
      Google Play) stays in the Mac app, behind your own API keys; the CLI renders
      and never uploads.

      First run, to confirm the embedded engine is working:
        setstill doctor --json --engine bundled

      CLI and engine share a version line (2.x). The app's version is a separate
      store version; check the engine field, not the app's, when you need to know
      which renderer produced an image.
    EOS
  end

  test do
    assert_match "setstill", shell_output("#{bin}/setstill --version")
    assert_match "engine", shell_output("#{bin}/setstill --version")
    assert_match "\"ok\": true", shell_output("#{bin}/setstill doctor --json --engine bundled")
  end
end
