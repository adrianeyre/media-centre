#!/usr/bin/env bash
# Installs ffmpeg, which the Hub's tests make and read their sample Media
# Files with, from the .deb files kept in ~/.cache/apt-debs (ci.yml caches
# that folder for the runner image). Only when they aren't there yet does it
# ask Ubuntu's archive, which can take minutes, and keep what it downloads.
set -euo pipefail

debs="$HOME/.cache/apt-debs"

# Nothing here reads a man page; rebuilding their index is apt's slowest step.
sudo rm -f /var/lib/man-db/auto-update

if ! compgen -G "$debs/*.deb" > /dev/null; then
  mkdir -p "$debs/partial"
  sudo apt-get update -qq
  sudo apt-get install -y -qq --no-install-recommends --download-only \
    -o Dir::Cache::archives="$debs" ffmpeg
  sudo chown -R "$(id -u):$(id -g)" "$debs"
fi

sudo apt-get install -y -qq --no-install-recommends "$debs"/*.deb > /dev/null
ffmpeg -version | head -n 1
