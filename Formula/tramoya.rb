# Generada por ops/cicd/canales.mjs (tramoya-dev/tramoya) al publicar la versión 0.4.0: no editar a mano.
class Tramoya < Formula
  desc "Local web UI to orchestrate Claude Code sessions"
  homepage "https://tramoya.dev"
  version "0.4.0"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.4.0/tramoya-0.4.0-osx-arm64.tar.gz"
      sha256 "7c0a3d7e2b5151958f550168337803bc9f0b14aa9b112b698c78a9125327467c"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.4.0/tramoya-0.4.0-osx-x64.tar.gz"
      sha256 "72750de66bc1057f513dafd50f514f8d7f278b75cbc1b5760fcac4b48770e5bd"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.4.0/tramoya-0.4.0-linux-arm64.tar.gz"
      sha256 "7a9fa7dfb094ed2bf1e66b1adf775f5b65ad7c11dc1658b5a5c69630bd4d488b"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.4.0/tramoya-0.4.0-linux-x64.tar.gz"
      sha256 "37a771ddc0e32e7768832e99dd4821af771ecce8a0b682f25c4263d5de9ec920"
    end
  end

  def install
    libexec.install Dir["*"]
    (bin/"tramoya").write <<~SH
      #!/bin/bash
      # Lanzador de Tramoya (Homebrew). Opciones: --port N, --no-browser, --foreground.
      exec "#{opt_libexec}/iniciar-tramoya.sh" "$@"
    SH
  end

  # Recuento sin telemetría: una petición al marcador de la versión, 5 s como mucho y sin reintentos. Al actualizar,
  # la versión anterior sigue en el Cellar hasta la limpieza: así se distingue de una instalación nueva.
  def post_install
    return if ENV["HOMEBREW_TRAMOYA_NO_COUNT"] == "1" || ENV["TRAMOYA_NO_COUNT"] == "1"

    mark = rack.subdirs.count > 1 ? "actualizacion.txt" : "instalacion-nueva.txt"
    url = "https://github.com/tramoya-dev/releases/releases/download/v#{version}/#{mark}"
    return if quiet_system "curl", "-fsSL", "-m", "5", "-A", "Tramoya-Installer", "-o", File::NULL, url

    opoo "No se pudo contar la instalación (#{mark}); no afecta a nada."
  end

  def caveats
    <<~EOS
      Abre Tramoya con: tramoya   (opciones: --port N, --no-browser)
      Los datos están fuera de Homebrew y no se tocan al actualizar ni al desinstalar:
        macOS: ~/Library/Application Support/Tramoya   ·   Linux: ~/.local/share/Tramoya
      Homebrew no activa el arranque al iniciar sesión.
      Si macOS bloquea el programa (Gatekeeper; Tramoya no está firmado), permítelo en
      Ajustes del Sistema → Privacidad y seguridad, o ejecuta:
        xattr -dr com.apple.quarantine #{opt_libexec}
    EOS
  end

  test do
    assert_predicate libexec/"server/Tramoya", :executable?
    assert_equal version.to_s, (libexec/"VERSION").read.strip
  end
end
