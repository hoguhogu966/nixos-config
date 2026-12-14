{ pkgs, ... }:
let
  # nixpkgs release-26.05 regression (NixOS/nixpkgs#595119): buildMozillaMach
  # was cherry-picked to use nss_esr_3_125 (3.125.1) for every Firefox below
  # 154, but Firefox 140 ESR only compiles against the mozpkix API of
  # nss_esr (3.112.x). In NSS 3.125 TrustDomain::CheckRevocation takes 7
  # parameters instead of 6 and NetscapeStepUpMatchesServerAuth is gone, so
  # the cert verifier translation units fail to compile. Zotero is the only
  # consumer of Firefox 140 ESR here, so pin the NSS that master and
  # nixpkgs-unstable still use until the fix lands upstream.
  firefox-esr-140-unwrapped = pkgs.firefox-esr-140-unwrapped.override {
    nss_esr_3_125 = pkgs.nss_esr;
  };
in
{
  # Backport Zotero's fix for ESR 140.15+ rejecting chrome-created blob URLs.
  home.packages = [
    (
      (pkgs.zotero.override {
        inherit firefox-esr-140-unwrapped;
      }).overrideAttrs
        (old: {
          patches = (old.patches or [ ]) ++ [ ./hidden-browser-parent-load.patch ];
        })
    )
  ];
}
