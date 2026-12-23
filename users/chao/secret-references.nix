{
  posting = import ../../modules/users/chao/posting/secret-references.nix;
  wayvnc.wayvncPassword = {
    name = "wayvnc-password";
    reference = "op://Development/chao/password";
  };
  aws = builtins.mapAttrs (name: reference: { inherit name reference; })
    (import ../../modules/users/chao/aws/secret-references.nix);
  frp = {
    frpToken = { name = "frp-token"; reference = "op://Development/FRP/token"; };
    frpDashboardPassword = { name = "frp-dashboard-password"; reference = "op://Development/chao/password"; };
  };
  podman = {
    podmanPassword = { name = "podman-password"; reference = "op://Development/chao/password"; };
    podmanJm2epubApiKey = { name = "podman-jm2epub-api-key"; reference = "op://Development/JM2EPUB/api key"; };
    podmanCookieCloudKey = { name = "podman-cookie-cloud-key"; reference = "op://Development/Cookie Cloud/key"; };
    podmanCookieCloudPassword = { name = "podman-cookie-cloud-password"; reference = "op://Development/Cookie Cloud/password"; };
    podmanGithubToken = { name = "podman-github-token"; reference = "op://Development/GitHub Personal Access Token/token"; };
  };
  rclone = import ../../modules/users/chao/rclone/secret-references.nix;
}
