#!/usr/bin/env bash
# The Debian spelling of a pre-release version, in .deb files built by Briefcase (run by release.yml).
#
#     scripts/deb_prerelease.sh dist/*.deb
#
# Briefcase writes Python's version into the package (Version: 0.4.0b1), which Debian ranks ABOVE 0.4.0: the
# release would not install over the test version. Debian's "~" ranks below: 0.4.0~b1 < 0.4.0. Each .deb whose
# version is a pre-release (aN, bN, rcN, .devN) is rebuilt with that version; the others are left as they are.
set -euo pipefail

for deb in "$@"; do
  version=$(dpkg-deb -f "$deb" Version)
  debian=$(echo "$version" | sed -E 's/^([0-9]+(\.[0-9]+)*)\.?((a|b|rc|dev)[0-9]*)/\1~\3/')
  if [ "$debian" = "$version" ]; then
    echo "$deb: version $version (not a pre-release)"
    continue
  fi
  tmp=$(mktemp -d)
  dpkg-deb -R "$deb" "$tmp/pkg"
  sed -i -E "s/^Version: .*/Version: $debian/" "$tmp/pkg/DEBIAN/control"
  dpkg-deb --root-owner-group -Zzstd -b "$tmp/pkg" "$tmp/new.deb" > /dev/null
  mv "$tmp/new.deb" "$deb"
  rm -rf "$tmp"
  echo "$deb: version $version -> $(dpkg-deb -f "$deb" Version)"
done
