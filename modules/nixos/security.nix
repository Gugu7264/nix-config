{ pkgs, ... }:
{
  security.polkit.enable = true;

  security.pam = {
    services = {
      sudo = {
        u2fAuth = true;
        fprintAuth = true;
      };
      login.u2fAuth = true;
      polkit-1.u2fAuth = true;
      dankshell = {
        u2fAuth = false;
        fprintAuth = false;
      };
    };
    u2f.settings.cue = true;
  };

  services.fprintd.enable = true;

  # Synaptics sensor leaves fprintd stuck holding its claim after a suspend mid-verify
  # (libfprint#596, #538); SIGTERM hangs 90s, so KILL and let D-Bus respawn it on the next claim
  powerManagement.resumeCommands = ''
    ${pkgs.systemd}/bin/systemctl kill -s KILL fprintd.service || true
  '';
}
