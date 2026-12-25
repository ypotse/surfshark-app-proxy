# Surfshark VPN Only For Claude, Claude Code, And Codex

This setup avoids the macOS system proxy. It uses a Surfshark manual WireGuard
configuration through `wireproxy`, then launches only selected apps with
`HTTP_PROXY` and `HTTPS_PROXY` pointed at the local proxy.

## What This Does

- Non-launched apps keep using your normal connection.
- Claude Desktop launched with `./claude-desktop-vpn.sh` uses Surfshark.
- Claude Code launched with `./claude-vpn.sh` uses Surfshark.
- Codex launched with `./codex-vpn.sh` uses Surfshark.
- Google Chrome launched with `./chrome-vpn.sh` uses Surfshark for an isolated ChatGPT session.
- Brave Browser launched with `./brave-vpn.sh` uses Surfshark for an isolated ChatGPT session.
- macOS System Settings > Network > Proxies stays untouched.

## Requirements

1. Download a Surfshark WireGuard configuration file from:
   `my.surfshark.com` > VPN > Manual setup > Desktop or mobile > WireGuard.
2. Put the downloaded `.conf` file in this folder as:
   `sg-sng.conf`
   Or keep it elsewhere and run `VPN_WG_CONFIG=/path/to/your.conf ./run-wireproxy.sh`.
3. Install `wireproxy` using the steps below.

Do not commit or share `sg-sng.conf`; it contains VPN credentials.

## Install Wireproxy

This Mac is Apple Silicon, so use the `darwin_arm64` release:

```sh
cd /path/to/surfshark-app-proxy

mkdir -p bin tmp

curl -L \
  -o tmp/wireproxy_darwin_arm64.tar.gz \
  https://github.com/windtf/wireproxy/releases/download/v1.1.2/wireproxy_darwin_arm64.tar.gz

tar -xzf tmp/wireproxy_darwin_arm64.tar.gz -C bin

chmod +x bin/wireproxy

./bin/wireproxy --version
```

If macOS blocks the downloaded binary, remove its quarantine flag:

```sh
xattr -dr com.apple.quarantine /path/to/surfshark-app-proxy/bin/wireproxy
```

Optionally verify the local config. This also resolves the Surfshark hostname,
so it requires normal DNS/network access:

```sh
cd /path/to/surfshark-app-proxy
./bin/wireproxy -n -c wireproxy.conf
```

If this reports `no such host`, check that DNS works in that Terminal session
and that `sg-sng.conf` still contains the Surfshark endpoint.

For an Intel Mac, use the matching `darwin_amd64` asset from the same release
instead of `darwin_arm64`.

## Run

Start the local Surfshark-backed proxy:

```sh
./run-wireproxy.sh
```

In a second terminal, verify that direct traffic and proxy traffic show
different public IPs:

```sh
./check-proxy.sh
```

# Surfshark App Proxy

Surfshark App Proxy gives you an app-scoped VPN on macOS. It starts a local
HTTP/SOCKS proxy backed by Surfshark WireGuard through `wireproxy`, then launches
only the apps you choose through that proxy.

Your normal macOS network settings stay unchanged.

## What It Does

- Keeps non-launched apps on your normal connection.
- Launches Claude Code, Claude Desktop, and Codex through Surfshark.
- Launches isolated Chrome or Brave sessions for ChatGPT through Surfshark.
- Avoids touching macOS System Settings > Network > Proxies.

## Included Scripts

- `run-wireproxy.sh`: starts the local Surfshark-backed proxy.
- `wireproxy-ctl.sh`: shows wireproxy status and stops a running proxy process.
- `check-proxy.sh`: compares your direct IP with the proxied IP.
- `claude-vpn.sh`: launches Claude Code through the proxy.
- `claude-desktop-vpn.sh`: launches Claude Desktop through the proxy.
- `codex-vpn.sh`: launches Codex through the proxy.
- `chrome-vpn.sh`: launches an isolated Chrome session through the proxy.
- `brave-vpn.sh`: launches an isolated Brave session through the proxy.

## Requirements

1. Download a Surfshark WireGuard configuration from:
    `my.surfshark.com` > VPN > Manual setup > Desktop or mobile > WireGuard.
2. Save the downloaded config as `./surfshark.conf`, or keep it elsewhere and run:

```sh
VPN_WG_CONFIG=/path/to/your.conf ./run-wireproxy.sh
```

3. Install `wireproxy` locally in `./bin` or globally on your `PATH`.

Do not commit or share your real WireGuard config. This repo includes
`.gitignore` rules to keep local `.conf` files, `bin/`, and `tmp/` out of git.

## Install Wireproxy

Download the release that matches your Mac architecture:

```sh
mkdir -p bin tmp

case "$(uname -m)" in
   arm64) asset=wireproxy_darwin_arm64.tar.gz ;;
   x86_64) asset=wireproxy_darwin_amd64.tar.gz ;;
   *) echo "Unsupported architecture: $(uname -m)"; exit 1 ;;
esac

curl -L \
   -o "tmp/$asset" \
   "https://github.com/windtf/wireproxy/releases/download/v1.1.2/$asset"

tar -xzf "tmp/$asset" -C bin
chmod +x bin/wireproxy

./bin/wireproxy --version
```

If macOS blocks the downloaded binary, remove its quarantine flag:

```sh
xattr -dr com.apple.quarantine ./bin/wireproxy
```

Optional config check:

```sh
./bin/wireproxy -n -c wireproxy.conf
```

## Run

Start the local Surfshark-backed proxy:

```sh
./run-wireproxy.sh
```

Check whether `wireproxy` is still running, or stop it after the shell that
started it is gone:

```sh
./wireproxy-ctl.sh status
./wireproxy-ctl.sh stop
```

Or point it at a config outside the repo:

```sh
VPN_WG_CONFIG=/path/to/your.conf ./run-wireproxy.sh
```

In a second terminal, verify that direct traffic and proxy traffic have different
public IPs:

```sh
./check-proxy.sh
```

Launch apps through Surfshark:

```sh
./claude-vpn.sh
./claude-desktop-vpn.sh
./codex-vpn.sh
./chrome-vpn.sh
./brave-vpn.sh
```

All launchers default to `http://127.0.0.1:25345`. To route any app through a
separate `wireproxy` instance (for example, a second region on port `25347`),
override `VPN_HTTP_PROXY`:

```sh
VPN_HTTP_PROXY=http://127.0.0.1:25347 ./claude-desktop-vpn.sh
VPN_HTTP_PROXY=http://127.0.0.1:25347 ./brave-vpn.sh
```

The browser launchers use separate user data directories, so you may need to sign
in to ChatGPT separately from your normal Chrome or Brave profile.

## Sharing This Repo

This repo is intended to be safe to commit after keeping your real WireGuard
config out of git.

- Keep your real config in `surfshark.conf` locally, or store it outside the repo.
- Do not commit `bin/` or `tmp/`.
- Use `surfshark.conf.example` as a reference only.

## Notes

- Claude Desktop and Codex should be fully quit before launching with their VPN
   scripts, otherwise macOS may focus an existing non-proxied process.
- Chrome and Brave are launched as separate app instances with their own user data
   directories, so they stay isolated from your normal browser session.
