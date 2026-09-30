cask "downbar" do
  version "1.0.2"
  sha256 "e8fa8b25748bc61d6ba18e3d1469479afd173a1868ff10869c8216c91f1cacd4"

  url "https://downbar.app/dl/Downbar-#{version}-1.dmg"
  name "Downbar"
  desc "Menu-bar monitor for 110+ public status pages"
  homepage "https://downbar.app/"

  # /dl/latest 302s to the current versioned DMG; read the version
  # from the redirect target.
  livecheck do
    url "https://downbar.app/dl/latest"
    strategy :header_match
    regex(/Downbar-(\d+(?:\.\d+)+)(?:-\d+)?\.dmg/i)
  end

  depends_on macos: :sonoma
  depends_on arch: :arm64

  app "Downbar.app"

  zap trash: [
    "~/Library/Containers/com.nathantarasiuk.downbar",
    "~/Library/Preferences/com.nathantarasiuk.downbar.plist",
  ]

  caveats <<~EOS
    Downbar is not yet notarized. If macOS reports the app is damaged,
    reinstall without quarantine:
      brew reinstall --cask --no-quarantine downbar
  EOS
end
