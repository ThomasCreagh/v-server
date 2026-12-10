let
  vServer = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBhNZM28V6roYyube1Xs5CKUiuEPIgRxAXoEZLEadlZL root@nixos";
  # owner's personal key (on their computer): recovery key, can decrypt every secret if the host key is lost
  tom = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIENbTFvT06FmDkvIoYiBsI7nD5fvDIIGD+Zkug55k6Hu";
  all = [ vServer tom ];
in {
  "secrets/stalwartAdmin.age".publicKeys = all;
  "secrets/wireguard.age".publicKeys = all;
  "secrets/monitor-smtp.age".publicKeys = all;
  "secrets/borg-ssh.age".publicKeys = all;
  "secrets/borg-pass.age".publicKeys = all;
}
