# Generada por ops/cicd/canales.mjs (tramoya-dev/tramoya) al publicar la versión 0.3.1: no editar a mano.
class Tramoya < Formula
  desc "Local web UI to orchestrate Claude Code sessions"
  homepage "https://tramoya.dev"
  version "0.3.1"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.3.1/tramoya-0.3.1-osx-arm64.tar.gz"
      sha256 "1e3ec03490d131c1b822e1b3008f3e316f8602bf7d37b9e363b8c6cced6e925f"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.3.1/tramoya-0.3.1-osx-x64.tar.gz"
      sha256 "0a98ce8bf37a7050ef084800d3200cf81c730040f38434bcabdad8d2afeed048"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.3.1/tramoya-0.3.1-linux-arm64.tar.gz"
      sha256 "f307d7f75bc27e0ef4bf6fca975731e9379c07f0d0784d168ba46ee32fc2eb18"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.3.1/tramoya-0.3.1-linux-x64.tar.gz"
      sha256 "61bb0e5ddfccab4c917c8c5c9058608cfe6768008e2019f69137d71d7f62fba1"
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
