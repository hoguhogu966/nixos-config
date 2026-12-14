{
  lib,
  buildGo127Module,
  pkgs,
}:
buildGo127Module {
  pname = "gitea-cli";
  version = "2.1.0";

  src = pkgs.fetchFromGitea {
    domain = "gitea.com";
    owner = "gitea";
    repo = "cli";
    rev = "v2.1.0";
    hash = "sha256-RWQ+LRgZH0atFF9FkrxBRFncHSa8lL08KpbWuvWzXKQ=";
  };

  subPackages = [ "cmd/gt" ];
  vendorHash = "sha256-HC/vkzbsWDA80R1L43AX+NMt6dHuzTOaCG929RWdwlo=";
  ldflags = [ "-X=gitea.dev/cli/internal/version.Version=2.1.0" ];

  meta = {
    description = "Official command-line client for Gitea";
    homepage = "https://gitea.com/gitea/cli";
    mainProgram = "gt";
    license = lib.licenses.mit;
  };
}
