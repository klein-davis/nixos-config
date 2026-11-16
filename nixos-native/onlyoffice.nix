{ pkgs, ... }: {
  # OnlyOffice DocumentServer (web editing backend). The module also brings up
  # nginx (port 80), PostgreSQL and RabbitMQ. It has no file manager of its own:
  # point an integrator (Nextcloud, Seafile, ...) at http://<host>/ with the JWT
  # secret from /var/lib/onlyoffice-secrets/jwt.
  services.onlyoffice = {
    enable = true;
    hostname = "localhost";
    securityNonceFile = "/var/lib/onlyoffice-secrets/nonce.conf";
    jwtSecretFile = "/var/lib/onlyoffice-secrets/jwt";
  };

  # Generate the secrets once so they never land in the Nix store.
  systemd.services.onlyoffice-secrets = {
    wantedBy = [ "multi-user.target" ];
    before = [ "nginx.service" "onlyoffice-docservice.service" "onlyoffice-converter.service" ];
    requiredBy = [ "nginx.service" "onlyoffice-docservice.service" ];
    serviceConfig = { Type = "oneshot"; RemainAfterExit = true; };
    path = [ pkgs.openssl ];
    script = ''
      d=/var/lib/onlyoffice-secrets
      install -d -m 750 -g onlyoffice $d
      # hex only: nginx treats `$` in the nonce as a variable
      [ -f $d/nonce.conf ] || echo "set \$secure_link_secret \"$(openssl rand -hex 32)\";" > $d/nonce.conf
      [ -f $d/jwt ] || openssl rand -hex 32 > $d/jwt
      chgrp onlyoffice $d/nonce.conf $d/jwt
      chmod 640 $d/nonce.conf $d/jwt
    '';
  };

  # Reachable over Tailscale only, like rustdesk.
  # networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 80 ];
}
