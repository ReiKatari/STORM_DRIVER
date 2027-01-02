#!/usr/bin/env bash
set -euo pipefail

NDK_DIR="${ANDROID_NDK_HOME:-}"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --ndk) NDK_DIR="$2"; shift 2 ;;
    *) shift ;;
  esac
done

if [ -z "$NDK_DIR" ]; then
  echo "Error: specify Android NDK via --ndk or ANDROID_NDK_HOME"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
JOBS="${STORM_BUILD_JOBS:-2}"
echo "Building STORM DRIVER 14.1.0 (Mesa 27.0.0 Turnip / PanVK / RADV) with NDK: $NDK_DIR (jobs=$JOBS)"

meson setup build-android   --cross-file "$SCRIPT_DIR/android-aarch64.ini"   -Dbuildtype=release   -Dplatforms=android   -Dplatform-sdk-version=35   -Dandroid-stub=true   -Dgallium-drivers=   -Dvulkan-drivers=freedreno,panfrost,amd   -Dfreedreno-kmds=kgsl   -Dglx=disabled   -Degl=disabled   -Dgles1=disabled   -Dgles2=disabled   -Dcpp_rtti=false

ninja -C build-android -j "$JOBS"
