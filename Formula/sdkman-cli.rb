class SdkmanCli < Formula
  desc "SDKMAN! the Software Development Kit Manager"
  homepage "https://sdkman.io"
  url "https://github.com/sdkman/sdkman-cli/releases/download/5.24.1/sdkman-cli-5.24.1.zip"
  sha256 "4f81e288a7fa11708546253a8f551a4612b4444816360e7494831b7d370ac18c"
  license "Apache-2.0"

  resource "sdkman_cli_native" do
    on_macos do
      on_arm do
        url "https://github.com/sdkman/sdkman-cli-native/releases/download/v0.8.1/sdkman-cli-native-0.8.1-aarch64-apple-darwin.zip"
        sha256 "df94afbf4ee17dcdc5213cc07554d5d825dbf12c2e89c321ec7c6890017ea4fc"
      end
      on_intel do
        url "https://github.com/sdkman/sdkman-cli-native/releases/download/v0.8.1/sdkman-cli-native-0.8.1-x86_64-apple-darwin.zip"
        sha256 "70050a97c820cdde03f12f72de72e43d455af6b3f1a74e43940607522ccd07fa"
      end
    end
    on_linux do
      on_arm do
        url "https://github.com/sdkman/sdkman-cli-native/releases/download/v0.8.1/sdkman-cli-native-0.8.1-aarch64-unknown-linux-gnu.zip"
        sha256 "d4cd5fbcf8b0f08e1cf241c41856ea4ea14248e64e002c0d830d74438fecc7e4"
      end
      on_intel do
        url "https://github.com/sdkman/sdkman-cli-native/releases/download/v0.8.1/sdkman-cli-native-0.8.1-x86_64-unknown-linux-gnu.zip"
        sha256 "1dd6bd1f38291d8f6b6316e1902482069903c644f88a98cc390f16a5d3476423"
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
