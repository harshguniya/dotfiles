{
  config,
  ...
}:
{
  sops.secrets =
    let
      sshDir = "${config.home.homeDirectory}/.ssh";
    in
    {
      github-key = {
        path = "${sshDir}/github";
        mode = "0600";
      };
      github-pub-key = {
        path = "${sshDir}/github.pub";
      };
      signing-key = {
        path = "${sshDir}/key";
        mode = "0600";
      };
      signing-pub-key = {
        path = "${sshDir}/key.pub";
      };
    };
}
