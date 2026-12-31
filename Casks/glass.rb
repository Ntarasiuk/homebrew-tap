cask "glass" do
  arch arm: "arm64", intel: "x86_64"

  version "0.30.2"
  sha256 arm:   "2c6d4c79e697b8bf0e5239f2a0170801969f3aa43e96baf922c739ce11a67fab",
         intel: "f8d65871f76f7a08e572e6d75f66cfc849765c4e1864089d87c5220bb4a32800"

  url "https://github.com/Ntarasiuk/glass/releases/download/v#{version}/glass-#{version}-darwin-#{arch}.tar.gz"
  name "Glass"
  desc "Low-latency remote desktop, in any browser"
  homepage "https://glassdesk.dev/"

  livecheck do
    url :url
    strategy :github_latest
  end

  # `glass update` and the Glass app update ~/.glass in place.
  auto_updates true
  depends_on macos: :ventura

  binary "#{Dir.home}/.glass/bin/glass"
  # Where `curl -fsSL glassdesk.dev | sh` puts it too: the Glass app, the background
  # service and `glass update` expect it there.
  artifact "glass", target: "#{Dir.home}/.glass"

  # Glass is signed with its own certificate but not notarized, so macOS won't run a
  # quarantined copy. The download has been checked against the sha256 above.
  preflight_steps do
    run "/usr/bin/xattr", args:           ["-dr", "com.apple.quarantine", "{{staged_path}}/glass"],
                          writable_paths: "glass"
  end

  # After an upgrade, or taking over a curl install: restart the background service onto this
  # version. Nothing to do when Glass isn't set up or is turned off.
  postflight_steps do
    run "/bin/sh", args: ["-c", <<~SH]
      job="gui/$(/usr/bin/id -u)/dev.glassdesk.host"
      /bin/launchctl print "$job" >/dev/null 2>&1 || exit 0
      /bin/launchctl kickstart -k "$job" >/dev/null 2>&1
      /bin/sleep 3
      /bin/launchctl print "$job" 2>/dev/null | /usr/bin/grep -q "^.state = running" && exit 0
      echo "Glass's background service didn't start. Start it with: glass setup" >&2
    SH
  end

  # Stops the running service. Upgrades run this too, so it stays registered for
  # postflight_steps to start again (Homebrew's sandbox can't register it afresh); without
  # its program it can't start. zap removes it.
  uninstall_postflight_steps do
    run "/bin/sh", args: ["-c", <<~SH]
      /bin/launchctl kill SIGTERM "gui/$(/usr/bin/id -u)/dev.glassdesk.host" 2>/dev/null || true
    SH
  end

  zap launchctl: "dev.glassdesk.host",
      delete:    "/Library/Audio/Plug-Ins/HAL/GlassMicrophone.driver",
      trash:     [
        "~/.config/glass",
        "~/Applications/Glass.app",
        "~/Library/Logs/Glass",
      ]

  caveats <<~EOS
    Set Glass up with:
      glass setup

    Or add the Glass app to ~/Applications and set it up there:
      glass app --install && open ~/Applications/Glass.app

    Already installed Glass with curl? Let Homebrew take it over (settings are kept):
      brew install --cask --force ntarasiuk/tap/glass
  EOS
end
