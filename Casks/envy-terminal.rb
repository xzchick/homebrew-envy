cask "envy-terminal" do
  version "0.2.2"
  sha256 "ce4e4f8cec4e6c2f6f7ab6d1d7636d87146c6784cf2e07ff2ed457c15f1d2c9a"

  url "https://github.com/xzchick/envy-terminal/releases/download/v#{version}/envy-terminal-v#{version}-macos-arm64.tar.gz",
      verified: "github.com/xzchick/envy-terminal/"
  name "ENVY Terminal"
  desc "Local AI in your Terminal: fast and deep models, PDF search, cited research"
  homepage "https://github.com/xzchick/envy-terminal"

  depends_on arch: :arm64
  depends_on formula: "ollama"

  # The launchers find the app relative to their own folder, so the commands are
  # small wrappers that call them in place instead of bare symlinks.
  start_shim = "#{staged_path}/envy.wrapper.sh"
  setup_shim = "#{staged_path}/envy-setup.wrapper.sh"
  binary start_shim, target: "envy"
  binary setup_shim, target: "envy-setup"

  preflight do
    bundle = "#{staged_path}/envy-terminal-v#{version}-macos-arm64"
    File.write start_shim, "#!/bin/sh\nexec '#{bundle}/start-envy.sh' \"$@\"\n"
    File.write setup_shim, "#!/bin/sh\nexec '#{bundle}/setup-envy.sh' \"$@\"\n"
    FileUtils.chmod 0755, [start_shim, setup_shim]
  end

  caveats <<~EOS
    Run once to download the local model, Qwen4 35B-A3B (about 37 GB;
    it needs Ollama 0.40.21 or newer and about 48 GB of memory):

      envy-setup

    Then start ENVY Terminal any time with:

      envy

    It runs its own Ollama on 127.0.0.1:11435 with cloud models off.
    These builds are not notarized, so macOS may block them the first time:

      xattr -dr com.apple.quarantine "#{staged_path}"
  EOS
end
