#!/usr/bin/env bash
# Puts ffmpeg 6.1 from Ubuntu's archive, which the Hub's tests make and read
# their sample Media Files with, on the job's PATH, unpacked in
# ~/.cache/ffmpeg, which ci.yml caches. It never installs a package: apt and
# dpkg wait for their lock, which a new runner's unattended-upgrades can hold
# for minutes. Only when the folder isn't cached yet does it download from
# the archive, and then only the packages the runner image hasn't got.
set -euo pipefail

root="$HOME/.cache/ffmpeg"

if [ ! -x "$root/usr/bin/ffmpeg" ]; then
  debs="$(mktemp -d)"
  mkdir -p "$debs/partial"
  sudo apt-get update -qq
  sudo apt-get install -y -qq --no-install-recommends --download-only \
    -o Dir::Cache::archives="$debs" ffmpeg
  for deb in "$debs"/*.deb; do dpkg-deb -x "$deb" "$root"; done
fi

# Every folder of the libraries unpacked, for ffmpeg to find them in.
libraries="$(find "$root" -name 'lib*.so*' -printf '%h\n' | sort -u | paste -sd :)"
echo "$root/usr/bin" >> "$GITHUB_PATH"
echo "LD_LIBRARY_PATH=$libraries${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" >> "$GITHUB_ENV"
LD_LIBRARY_PATH="$libraries" "$root/usr/bin/ffmpeg" -version | head -n 1
