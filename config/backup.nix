{ config, ... }:

{
  # Nightly encrypted Borg backup of the mail store to the Hetzner Storage Box (Helsinki).
  # Sub-account u745829-sub2 only sees /v-server/; h-server uses its own sub-account.
  services.borgbackup.jobs.storagebox = {
    repo = "ssh://u745829-sub2@u745829-sub2.your-storagebox.de:23/./borg";
    paths = [
      "/var/lib/stalwart-mail"
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
    ];
    encryption = {
      mode = "repokey-blake2";
      passCommand = "cat ${config.age.secrets.borg-pass.path}";
    };
    environment.BORG_RSH = "ssh -i ${config.age.secrets.borg-ssh.path} -o StrictHostKeyChecking=yes";
    extraArgs = [ "--remote-path=borg-1.4" ];
    compression = "auto,zstd";
    doInit = true;
    # before the nightly auto-upgrade (about 04:40)
    startAt = "*-*-* 03:15:00";
    # RocksDB isn't safe to copy while it's being written, so mail stops for the minute the archive takes
    # (other servers retry). postHook also starts it, so it comes back if anything fails.
    preHook = "systemctl stop stalwart";
    postCreate = "systemctl start stalwart";
    postHook = "systemctl start stalwart";
    prune.keep = {
      daily = 7;
      weekly = 4;
      monthly = 6;
    };
  };

  programs.ssh.knownHosts.storagebox = {
    hostNames = [ "[u745829-sub2.your-storagebox.de]:23" ];
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIICf9svRenC/PLKIL9nk6K/pxQgoiFC41wTNvoIncOxs";
  };

  age.secrets.borg-ssh.file = ../secrets/borg-ssh.age;
  age.secrets.borg-pass.file = ../secrets/borg-pass.age;
}
