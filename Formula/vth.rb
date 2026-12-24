# Rendered by .github/workflows/release.yml and pushed to
# devops247-online/homebrew-tap as Formula/vth.rb.
class Vth < Formula
  desc "Vault token helper: one token per VAULT_ADDR in the OS keychain"
  homepage "https://github.com/devops247-online/vth"
  url "https://github.com/devops247-online/vth/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "6f73914b1f6379fbaf694fdcd852a3936054a06003c0e34afd5b7b177d906ded"
  license "MIT"
  head "https://github.com/devops247-online/vth.git", branch: "main"

  depends_on "go" => :build

  def install
    ldflags = "-s -w -X github.com/devops247-online/vth/cmd.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"vth", "completion")
  end

  def caveats
    <<~EOS
      To make the vault CLI use vth, run once:
        vth enable
      and make sure VAULT_TOKEN is not exported in your shell profile.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vth --version")
    assert_match "#compdef vth", (zsh_completion/"_vth").read

    # Token-helper round trip on the encrypted-file backend (no keychain prompts).
    ENV["VTH_BACKEND"] = "file"
    ENV["VTH_FILE_PASSPHRASE"] = "test"
    ENV["VTH_FILE_PATH"] = "#{testpath}/store.enc"
    ENV["VAULT_ADDR"] = "https://vault.example.com:8200"
    pipe_output("#{bin}/vth store", "s.test-token\n", 0)
    assert_equal "s.test-token", shell_output("#{bin}/vth get")
    assert_match "https://vault.example.com:8200", shell_output("#{bin}/vth list")
    system bin/"vth", "erase"
    assert_empty shell_output("#{bin}/vth get")
  end
end
