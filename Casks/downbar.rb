cask "downbar" do
  version "1.1.0"
  sha256 "6677f7e9196ca1bb4b666799af43cc9a54c331ee74578932fdb86ff40b7d135c"

  url "https://downbar.app/dl/Downbar-#{version}.dmg"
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
