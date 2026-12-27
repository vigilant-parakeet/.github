#!/usr/bin/env bash
set -euo pipefail

ACTIONLINT_VERSION=1.7.12
SHELLCHECK_VERSION=0.11.0

case "$(uname -s)/$(uname -m)" in
Linux/x86_64)
  os=linux
  actionlint_arch=amd64
  actionlint_sha=8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8
  shellcheck_arch=x86_64
  shellcheck_sha=8c3be12b05d5c177a04c29e3c78ce89ac86f1595681cab149b65b97c4e227198
  ;;
Linux/aarch64)
  os=linux
  actionlint_arch=arm64
  actionlint_sha=325e971b6ba9bfa504672e29be93c24981eeb1c07576d730e9f7c8805afff0c6
  shellcheck_arch=aarch64
  shellcheck_sha=12b331c1d2db6b9eb13cfca64306b1b157a86eb69db83023e261eaa7e7c14588
  ;;
Darwin/x86_64)
  os=darwin
  actionlint_arch=amd64
  actionlint_sha=5b44c3bc2255115c9b69e30efc0fecdf498fdb63c5d58e17084fd5f16324c644
  shellcheck_arch=x86_64
  shellcheck_sha=3c89db4edcab7cf1c27bff178882e0f6f27f7afdf54e859fa041fca10febe4c6
  ;;
Darwin/arm64)
  os=darwin
  actionlint_arch=arm64
  actionlint_sha=aba9ced2dee8d27fecca3dc7feb1a7f9a52caefa1eb46f3271ea66b6e0e6953f
  shellcheck_arch=aarch64
  shellcheck_sha=56affdd8de5527894dca6dc3d7e0a99a873b0f004d7aabc30ae407d3f48b0a79
  ;;
*)
  echo "actionlint.sh: unsupported platform $(uname -s)/$(uname -m)" >&2
  exit 1
  ;;
esac

bin="${XDG_CACHE_HOME:-$HOME/.cache}/actionlint-${ACTIONLINT_VERSION}-shellcheck-${SHELLCHECK_VERSION}-${os}-${actionlint_arch}"

sha256() {
  if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1
}

download() {
  local url=$1 sha=$2 file=$3
  curl -fsSL --retry 5 --retry-all-errors --retry-delay 5 -o "$file" "$url"
  if [ "$(sha256 "$file")" != "$sha" ]; then
    echo "actionlint.sh: checksum mismatch for $url" >&2
    exit 1
  fi
}

# Renames the directory unless another run already created the target. macOS's mv has no -T.
rename_dir() {
  if [ "$os" = linux ]; then
    mv -T "$1" "$2"
  else
    perl -e 'rename $ARGV[0], $ARGV[1] or exit 1' "$1" "$2"
  fi
}

if [ ! -x "$bin/actionlint" ] || [ ! -x "$bin/shellcheck" ]; then
  mkdir -p "$(dirname "$bin")"
  tmp=$(mktemp -d "${bin}.XXXXXX")
  trap 'rm -rf "$tmp"' EXIT
  download "https://github.com/rhysd/actionlint/releases/download/v${ACTIONLINT_VERSION}/actionlint_${ACTIONLINT_VERSION}_${os}_${actionlint_arch}.tar.gz" \
    "$actionlint_sha" "$tmp/actionlint.tar.gz"
  download "https://github.com/koalaman/shellcheck/releases/download/v${SHELLCHECK_VERSION}/shellcheck-v${SHELLCHECK_VERSION}.${os}.${shellcheck_arch}.tar.xz" \
    "$shellcheck_sha" "$tmp/shellcheck.tar.xz"
  tar -xzf "$tmp/actionlint.tar.gz" -C "$tmp" actionlint
  tar -xJf "$tmp/shellcheck.tar.xz" -C "$tmp" --strip-components=1 "shellcheck-v${SHELLCHECK_VERSION}/shellcheck"
  mkdir "$tmp/bin"
  install -m 0755 "$tmp/actionlint" "$tmp/shellcheck" "$tmp/bin/"
  rename_dir "$tmp/bin" "$bin" 2>/dev/null || [ -x "$bin/shellcheck" ]
  rm -rf "$tmp"
  trap - EXIT
fi

exec "$bin/actionlint" -shellcheck="$bin/shellcheck" "$@"
