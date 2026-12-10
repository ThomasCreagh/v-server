# v-server (VPS) NixOS config

Two NixOS flake servers, both on nixpkgs-unstable with agenix secrets:

- **v-server** (this repo, `/etc/nixos`): Hetzner VPS, 91.98.237.217 / 2a01:4f8:1c1a:5f50::1. Public entry point:
  nginx (TLS for every domain), Stalwart mail, Gatus uptime alerts, WireGuard hub, NAT port forwards.
- **h-server** (home, repo `ThomasCreagh/h-server`): 192.168.26.7 on `wg0`. Runs the apps; nginx here proxies to it
  over the tunnel. All of its internet traffic goes through this VPS.

Claude sessions run on this VPS as root (desktop app over SSH). The owner has no physical access to h-server most
of the time, so a broken tunnel or firewall change can lock everyone out. Don't break anything that keeps the
tunnel, SSH or networking up.

## Layout

- `flake.nix`: lists the modules in `config/`. A new module must be added there.
- `config/nginx.nix`: one vhost per domain. Proxied apps point at `http://192.168.26.7:<port>`.
- `config/networking.nix`: firewall, WireGuard (`wg0`, VPS = 192.168.26.1), NAT forwards (Minecraft 25565 → h-server).
  DNS (port 53) is only open on `wg0`.
- `config/gatus.nix`: uptime checks. Email alerts go from monitor@0x74.net to alerts@0x74.net via Stalwart.
  Add an endpoint for every new public service.
- `config/beszel.nix`: Beszel agent. The hub runs on h-server (monitor.0x74.net) and connects in over `wg0`.
- `config/stalwart.nix`: mail. Sending is only allowed from an account's own address.
- `secrets/`: agenix files. Recipients are in `secrets/secrets.nix`.

## Applying changes

- Test first: `nixos-rebuild test --flake .#v-server`, check the sites and the tunnel, then
  `nixos-rebuild switch --flake .#v-server`.
- `./rebuild` (the owner's script) does `git add .`, switch, commits and **pushes to GitHub**.
  The repo is public, so never put secrets in plain files.
- Only commit or push when the owner asks. Commits made by hand use the attribution trailer.
- Auto-upgrade runs nightly at about 04:40. It updates the nixpkgs and agenix inputs, rewrites `flake.lock` and
  reboots if the kernel changed.
- Quick health checks:
  - curl each vhost.
  - `nc -zw3 192.168.26.7 22` for the tunnel.
  - `curl -s 127.0.0.1:8085/api/v1/endpoints/statuses` for Gatus.
- After testing with `systemd-run`, run `systemctl reset-failed 'run-*'` so leftover units don't show as failed
  in Beszel.

## Secrets

- `./create-secret <name> <value>`. Newer agenix writes `secrets/secrets/<name>.age`; the script moves it.
- Or encrypt directly: `age -r "<host ssh key from secrets.nix>" -o secrets/<name>.age` (age via
  `nix build --no-link --print-out-paths --impure --expr '(builtins.getFlake "/etc/nixos").inputs.nixpkgs.legacyPackages.x86_64-linux.age'`).
- Generate passwords with `tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 32`. openssl isn't installed.
- Never print secret values. The owner reads them with `sudo cat /run/agenix/<name>`.

## h-server access

- `ssh tom@192.168.26.7`. `tom` has **no sudo** for Claude, and h-server's `/etc/nixos` is root-owned.
- Workflow:
  1. Edit and build in the staging clone `~/nixos-staging`. Reset it first with
     `git fetch /etc/nixos main && git reset --hard FETCH_HEAD`.
  2. Build with `nix build --no-link .#nixosConfigurations.h-server.config.system.build.toplevel`.
  3. Check `nix store diff-closures /run/current-system <out>`.
  4. Hand the owner a `cp` command and they run `./rebuild` as root.
- Write files locally and `scp` them. Heredocs over SSH break on quoting, and h-server has no python3.
- Logs are readable as `tom` (wheel): `journalctl -u <unit>`.

## DNS

- Cloudflare, records **DNS only** (grey cloud), A + AAAA pointing at this VPS.
- The Cloudflare plugin is signed in on this VPS, but only sessions started after the sign-in have its tools.
- A new vhost needs its DNS record before the nginx/ACME switch, otherwise the certificate request fails.

## Gotchas found so far

- Minecraft (h-server): the NixOS module's seccomp filter killed Paper (SIGSYS) on `fchown` and on spark's
  `perf_event_open`. The fix is `@chown` re-added plus `SystemCallErrorNumber = "EPERM"`.
- OpenCloud production (7.x) uploads go through the public URL, so they fail until DNS for the domain resolves.
- Testing a NAT forward from the VPS itself shows closed, because DNAT doesn't apply to local traffic. Test from
  h-server over `wlan0` instead (its route to 91.98.237.217 uses wlan0).
- Stalwart and other admin APIs: the fallback admin password is in `/run/agenix/stalwartAdmin`.

## Privacy

These servers hold the owner's and their family's personal data: mail, photos, files, passwords and backups.

- Work on configuration, logs, service health and disk usage only.
- Never open, read, list in detail, copy or search the contents of:
  - mailboxes (`/var/lib/stalwart-mail*`)
  - photos (`/srv/storage/immich`)
  - user files (`/srv/storage/opencloud`)
  - password vaults (`/var/lib/vaultwarden`, `/srv/storage/backup/*`)
  - phone backups (`/srv/storage/backup/seedvault`)
- Sizes from `du`/`df` are fine. If a task truly needs to look inside, stop and ask the owner first.
