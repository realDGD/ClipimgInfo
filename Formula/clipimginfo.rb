class Clipimginfo < Formula
  desc "Restore file references for MacShot screenshots on macOS"
  homepage "https://github.com/realDGD/ClipimgInfo"
  url "https://github.com/realDGD/ClipimgInfo/releases/download/v0.2.0/ClipimgInfo-source-0.2.0.tar.gz"
  sha256 "5206aad0ca3181e32382a4e9765ed7f078823a1e29cabf9e8eaafafce6083f55"

  depends_on macos: :ventura

  def install
    clt = "/Library/Developer/CommandLineTools"
    odie "Install Apple's Command Line Tools with `xcode-select --install`." unless File.executable?("#{clt}/usr/bin/swift")

    ENV["DEVELOPER_DIR"] = clt
    ENV.prepend_path "PATH", "/usr/bin"
    swift = Utils.safe_popen_read("/usr/bin/xcrun", "swift", "--version")
    odie "Update Apple's Command Line Tools to a version that supplies Swift 6 or later." if swift[/Swift version (\d+)/, 1].to_i < 6

    # Homebrew's build sandbox already encloses the SwiftPM manifest process.
    inreplace "Scripts/build-app.sh", "swift build --configuration", "swift build --disable-sandbox --configuration"

    output = buildpath/"homebrew-build"
    system "/bin/zsh", "Scripts/build-app.sh", output
    libexec.install output/"ClipimgInfo.app"

    launcher = bin/"clipimginfo"
    launcher.write <<~SH
      #!/bin/sh
      exec /usr/bin/open -a "#{opt_libexec}/ClipimgInfo.app" --args --settings "$@"
    SH
    launcher.chmod 0o755
  end

  test do
    app = libexec/"ClipimgInfo.app"
    assert_predicate bin/"clipimginfo", :executable?
    assert_predicate app/"Contents/MacOS/ClipimgInfo", :executable?
    system "/usr/bin/codesign", "--verify", "--strict", app
    app_version = Utils.safe_popen_read(
      "/usr/bin/plutil", "-extract", "CFBundleShortVersionString", "raw", app/"Contents/Info.plist"
    ).strip
    assert_equal version.to_s, app_version
  end
end
