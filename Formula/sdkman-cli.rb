class SdkmanCli < Formula
  desc "SDKMAN! the Software Development Kit Manager"
  homepage "https://sdkman.io"
  url "https://github.com/sdkman/sdkman-cli/releases/download/5.24.2/sdkman-cli-5.24.2.zip"
  sha256 "f13b8546756d5f88cac9ea0533e1dcb667bc5509c05e337c8fe2a8784dd7248c"
  license "Apache-2.0"

  resource "sdkman_cli_native" do
    on_macos do
      on_arm do
        url "https://github.com/sdkman/sdkman-cli-native/releases/download/v0.8.2/sdkman-cli-native-0.8.2-aarch64-apple-darwin.zip"
        sha256 "a6b1e0af445bef34f1c0714e0117c869cb7238d6bd4e844d0b40cf3933b687ae"
      end
      on_intel do
        url "https://github.com/sdkman/sdkman-cli-native/releases/download/v0.8.2/sdkman-cli-native-0.8.2-x86_64-apple-darwin.zip"
        sha256 "267e270a7c3c23b9c32746f9c1cde38b91d2948cf989e76e5af366959df08eb1"
      end
    end
    on_linux do
      on_arm do
        url "https://github.com/sdkman/sdkman-cli-native/releases/download/v0.8.2/sdkman-cli-native-0.8.2-aarch64-unknown-linux-gnu.zip"
        sha256 "4cef21fa0763a926ecd906a03edc8fe652328aeda5715c8e4f4c7dcfc70d289e"
      end
      on_intel do
        url "https://github.com/sdkman/sdkman-cli-native/releases/download/v0.8.2/sdkman-cli-native-0.8.2-x86_64-unknown-linux-gnu.zip"
        sha256 "6d57f389b928cbae6ed90811a035b01047a56653274e05c8df2ce968689a4112"
      end
    end
  end

  def install
    libexec.install Dir["*"]

    %w[tmp ext etc var candidates].each { |dir| mkdir libexec/dir }

    system "curl", "-s", "https://api.sdkman.io/2/candidates/all", "-o", libexec/"var/candidates"

    (libexec/"etc/config").write <<~EOS
      sdkman_auto_answer=false
      sdkman_auto_complete=true
      sdkman_auto_env=false
      sdkman_beta_channel=false
      sdkman_colour_enable=true
      sdkman_curl_connect_timeout=7
      sdkman_curl_max_time=10
      sdkman_debug_mode=false
      sdkman_insecure_ssl=false
      sdkman_rosetta2_compatible=false
      sdkman_selfupdate_feature=false
      sdkman_native_enable=true
    EOS

    (libexec/"var/version").write version
    (libexec/"var/version_native").write resource("sdkman_cli_native").version

    (libexec/"var/platform").write "darwinarm64" if OS.mac? && Hardware::CPU.arm?
    (libexec/"var/platform").write "darwinx64" if OS.mac? && Hardware::CPU.intel?
    (libexec/"var/platform").write "linuxarm64" if OS.linux? && Hardware::CPU.arm?
    (libexec/"var/platform").write "linuxx64" if OS.linux? && Hardware::CPU.intel?

    libexec.install resource("sdkman_cli_native") 
  end

  test do
    assert_match /SDKMAN!\nscript: #{version}\nnative: #{resource("sdkman_cli_native").version}/, shell_output("export SDKMAN_DIR=#{libexec} && source #{libexec}/bin/sdkman-init.sh && sdk version")
  end

  def caveats
    <<~EOS
      Add the following to your shell profile e.g. ~/.profile or ~/.zshrc:
        export SDKMAN_DIR=$(brew --prefix sdkman-cli)/libexec
        [[ -s "${SDKMAN_DIR}/bin/sdkman-init.sh" ]] && source "${SDKMAN_DIR}/bin/sdkman-init.sh"
    EOS
  end
end
