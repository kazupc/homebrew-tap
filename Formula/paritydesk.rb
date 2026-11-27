# Builds paritydesk from the tagged source, so Homebrew never installs a
# downloaded, unsigned binary that Gatekeeper could quarantine (paritydesk
# has no Developer ID and is not notarized). The template lives in
# packaging/homebrew/paritydesk.rb in kazupc/paritydesk; to update, set
# the version in url and the sha256 of that tarball
# (curl -fsSL <url> | shasum -a 256).
class Paritydesk < Formula
  desc "Switch the Claude desktop app between accounts on one Mac"
  homepage "https://github.com/kazupc/paritydesk"
  url "https://github.com/kazupc/paritydesk/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "70c9579b7349cf35932dce0e15fecc3e09a25ad2a21cb1d4eee9ca6542a27f46"
  license "MIT"
  head "https://github.com/kazupc/paritydesk.git", branch: "main"

  depends_on "go" => :build
  depends_on :macos

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -s -w -buildid=
      -X github.com/kazupc/paritydesk/internal/cli.Version=#{version}
      -X github.com/kazupc/paritydesk/internal/cli.Commit=homebrew
    ]
    system "go", "build", *std_go_args(ldflags: ldflags), "./cmd/paritydesk"
    generate_completions_from_executable(bin/"paritydesk", "completion")
  end

  def caveats
    <<~EOS
      Run `paritydesk init` once before the first switch.
      paritydesk is unofficial and not affiliated with Anthropic.
    EOS
  end

  test do
    # Only prints the version: never touches Claude or its data.
    assert_match version.to_s, shell_output("#{bin}/paritydesk version")
  end
end
