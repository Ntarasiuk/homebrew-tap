cask "downbar" do
  version "1.0.1"
  sha256 "3ffcab136a16cac57c5e80eac27ab3ba81f23a48ca8355f3fcf7270e16633925"

  url "https://downbar.app/dl/Downbar-#{version}.dmg"
  name "Downbar"
  desc "Menu-bar monitor for 110+ public status pages"
  homepage "https://downbar.app/"

  # /dl/latest 302s to the current versioned DMG; read the version
  # from the redirect target.
  livecheck do
    url "https://downbar.app/dl/latest"
    strategy :header_match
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
