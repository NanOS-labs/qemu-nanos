#!/usr/bin/env bash
# build-qemu.sh [configure|build|all] — build clean upstream QEMU master with virgl + cocoa GL.
# Master already has akihikodaki's texture-borrowing (upstreamed) + cocoa ANGLE GL, so no fork
# patches needed. Links against the brew-installed virglrenderer/angle/libepoxy. venus/vulkan OFF
# (not needed for virgl GL ES; saves disk + avoids MoltenVK).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HERE/qemu-src"
STAGE="${1:-all}"
ANGLE=$(brew --prefix startergo/angle/angle)
EPOXY=$(brew --prefix startergo/libepoxy/libepoxy)
VIRGL=$(brew --prefix startergo/virglrenderer/virglrenderer)
export PKG_CONFIG_PATH="$VIRGL/lib/pkgconfig:$EPOXY/lib/pkgconfig:$ANGLE/lib/pkgconfig:$(brew --prefix)/lib/pkgconfig:${PKG_CONFIG_PATH:-}"

configure() {
  cd "$SRC"
  echo "== QEMU configure (virgl+cocoa+opengl, venus off) =="
  ./configure \
    --prefix="$HERE/install" \
    --target-list=x86_64-softmmu \
    --enable-virglrenderer --enable-opengl --enable-cocoa \
    --disable-gtk --disable-sdl --disable-vnc \
    --disable-guest-agent --disable-guest-agent-msi \
    --disable-docs --disable-tools \
    --disable-vhost-user --disable-vhost-kernel \
    --disable-libssh --disable-curl --disable-vde --disable-spice \
    --disable-capstone 2>&1 | tail -40 || true
}

build() {
  cd "$SRC/build"
  echo "== ninja build qemu-system-x86_64 =="
  ninja qemu-system-x86_64 2>&1 | tail -30
  echo "== result =="
  ls -la "$SRC/build/qemu-system-x86_64" 2>/dev/null || find "$SRC/build" -name 'qemu-system-x86_64' -maxdepth 2
}

case "$STAGE" in
  configure) configure ;;
  build)     build ;;
  all)       configure; build ;;
esac
