# WaveCom TV a terminálban (iptv-tui)
class IptvTui < Formula
  desc "WaveCom TV in the terminal: live TV, guide, catch-up (IPTV client)"
  homepage "https://github.com/Wavecom-hu/iptv-tui"
  version "1.0.7"
  revision 1

  # macOS-en az mpv NEM Homebrew-függőség: a brew-os mpv kb. 60 csomagot húz maga után, és friss
  # vagy régi macOS-en (ahol a Homebrew nem ad kész csomagot) forrásból fordítana. Helyette a
  # hordozható mpv.app jön a csomaggal; ha a gépen van saját mpv a PATH-on, a program azt használja.
  on_macos do
    on_arm do
      url "https://github.com/Wavecom-hu/iptv-tui/releases/download/v1.0.7/iptv-tui_darwin_arm64.tar.gz"
      sha256 "3ea671e92a722beaa83c7f9b345b4066f7f2661fd98787267d357555927d1799"

      # a natív (arm64) mpv a macOS 14-től fut
      on_sonoma :or_newer do
        resource "mpv" do
          url "https://laboratory.stolendata.net/~djinn/mpv_osx/mpv-arm64-0.40.0.tar.gz"
          sha256 "3170fb709defebaba33e9755297d70dc3562220541de54fc3d494a8309ef1260"
        end
      end
      # macOS 12–13: az inteles mpv (Rosetta kell hozzá)
      on_ventura :or_older do
        resource "mpv" do
          url "https://laboratory.stolendata.net/~djinn/mpv_osx/mpv-0.39.0.tar.gz"
          sha256 "35ec81ad86a97b24956a8d0f4fa1ba2690b44ae7741c920e923620bcd7bd402a"
        end
      end
    end
    on_intel do
      url "https://github.com/Wavecom-hu/iptv-tui/releases/download/v1.0.7/iptv-tui_darwin_amd64.tar.gz"
      sha256 "8d2b6a8db4c58dc543a66faa054e0871d90ab434e53c721eb3d950b19a3b2137"

      resource "mpv" do
        url "https://laboratory.stolendata.net/~djinn/mpv_osx/mpv-0.39.0.tar.gz"
        sha256 "35ec81ad86a97b24956a8d0f4fa1ba2690b44ae7741c920e923620bcd7bd402a"
      end
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Wavecom-hu/iptv-tui/releases/download/v1.0.7/iptv-tui_linux_arm64.tar.gz"
      sha256 "5a13d6c7b13ec420f7bced35056ae7e05f99f282d0f8a9e045493d709b27befa"
    end
    on_intel do
      url "https://github.com/Wavecom-hu/iptv-tui/releases/download/v1.0.7/iptv-tui_linux_amd64.tar.gz"
      sha256 "94386286c948798560270ed8b0ee4af6b7262b599fa59f38d2e0ce36ae640dbe"
    end

    depends_on "mpv"
  end

  def install
    if OS.mac?
      libexec.install "iptv-tui"
      resource("mpv").stage do
        app = Dir["**/mpv.app"].first
        odie "mpv.app nincs a letöltött csomagban" if app.nil?
        system "cp", "-R", app, libexec/"mpv.app"
      end
      # indító: ha nincs saját mpv a PATH-on (és nincs kézzel megadva), a csomagbelit használja
      (bin/"iptv-tui").write <<~SH
        #!/bin/sh
        if [ -z "${WAVETV_MPV:-}" ] && ! command -v mpv >/dev/null 2>&1; then
          export WAVETV_MPV="#{opt_libexec}/mpv.app/Contents/MacOS/mpv"
        fi
        exec "#{opt_libexec}/iptv-tui" "$@"
      SH
      (bin/"iptv-tui").chmod 0755
    else
      bin.install "iptv-tui"
    end
  end

  def caveats
    return unless OS.mac?

    s = <<~EOS
      The mpv player is bundled (#{opt_libexec}/mpv.app); no other packages are needed.
      If you have your own mpv on PATH, iptv-tui uses that instead.
    EOS
    if Hardware::CPU.arm? && MacOS.version <= :ventura
      s += <<~EOS
        On this macOS the bundled mpv is the Intel build and needs Rosetta:
          softwareupdate --install-rosetta --agree-to-license
      EOS
    end
    s
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/iptv-tui --version")
  end
end
