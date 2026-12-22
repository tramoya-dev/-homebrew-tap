# Generada por ops/cicd/canales.mjs (tramoya-dev/tramoya) al publicar la versión 0.3.0: no editar a mano.
class Tramoya < Formula
  desc "Local web UI to orchestrate Claude Code sessions"
  homepage "https://tramoya.dev"
  version "0.3.0"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.3.0/tramoya-0.3.0-osx-arm64.tar.gz"
      sha256 "d0dc07ac73aa1a657045a53478881726601d3b84b1828b382afce5725d632a24"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.3.0/tramoya-0.3.0-osx-x64.tar.gz"
      sha256 "c6228c540faa023d89b8408e85021be836649cbdda4fbd9d7441b1c9740075f6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.3.0/tramoya-0.3.0-linux-arm64.tar.gz"
      sha256 "aacb47e6baf4ce7ab2d900e8602ce2df999412a311e9f1726fef6625c8544fc3"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.3.0/tramoya-0.3.0-linux-x64.tar.gz"
      sha256 "662a33558e0e519714d6d6d284c27512e792f6b28d576edeeadc79b919fc210a"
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
