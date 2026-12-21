let
  # Sites allowed to override browser keyboard shortcuts even though the
  # profile blocks that globally ("permissions.default.shortcuts" = 2 in
  # default.nix). Entries are origins including the scheme, as used by the
  # site permission "Override Keyboard Shortcuts".
  shortcutAllowOrigins = [
    "https://docs.google.com"
    "https://www.figma.com"
    "https://penpot.ns-siokon.f5.si"
    "https://penpot.siokon.net"
  ];

  # Per-permission allow lists for the enterprise policies below. Entries
  # are origins including the scheme, matching the schema pattern
  # "^([Ff][Ii][Ll][Ee]://.*|[Hh][Tt][Tt][Pp][Ss]?://[^/]+/?)$" — scheme
  # and host only, no path. Every origin the service uses must be listed
  # separately, including subdomains.
  cameraAllowOrigins = [
    "https://ptb.discord.com"
    "https://fluxer.com"
    "https://app.slack.com"
    "https://app.zoom.us"
    "https://meet.google.com"
  ];
  micAllowOrigins = [
    "https://ptb.discord.com"
    "https://fluxer.com"
    "https://app.slack.com"
    "https://app.zoom.us"
    "https://meet.google.com"
  ];
  screenShareAllowOrigins = [
    "https://ptb.discord.com"
    "https://fluxer.com"
    "https://app.slack.com"
    "https://app.zoom.us"
    "https://meet.google.com"
  ];
in
{
  inherit shortcutAllowOrigins cameraAllowOrigins micAllowOrigins screenShareAllowOrigins;

  # policies.json Permissions, consumed by programs.firefox.policies in
  # default.nix. The policy writes each origin into the permission manager
  # as an ALLOW entry on every startup, so the listed sites skip the
  # prompt; every other site keeps the default "ask" behaviour (the
  # profile no longer sets permissions.default.camera/microphone, and
  # "media.getusermedia.screensharing.enabled" stays at its default of
  # true, without which screen capture would be rejected outright).
  #
  # Key names are case sensitive and come from Firefox's
  # policies-schema.json: "Allow" (not "allow") and "ScreenShare" (not
  # "ScreenSharing"). "ScreenShare" needs Firefox 142+. BlockNewRequests
  # and Locked are deliberately absent: they would turn the default from
  # "ask" into "block".
  policies.Permissions = {
    Camera.Allow = cameraAllowOrigins;
    Microphone.Allow = micAllowOrigins;
    ScreenShare.Allow = screenShareAllowOrigins;
  };

  # AutoConfig JavaScript appended to mozilla.cfg through the nixpkgs
  # Firefox wrapper's extraPrefs argument. Firefox evaluates it with
  # chrome privileges on every startup, after the profile is ready, and
  # grants the "shortcuts" permission to each origin the same way the
  # site permission UI would. policies.json cannot express this: its
  # Permissions policy has no Shortcuts key, so per-origin exceptions
  # have to be written to the permission manager directly. Camera,
  # microphone and screen sharing do have policy keys, so they live in
  # policies.Permissions above instead of here.
  #
  # The script only adds permissions. Removing an origin from the list
  # above does not revoke it; use the site permission UI once if needed.
  # Every failure is contained so AutoConfig can never abort startup.
  shortcutAllowPrefs = ''
    // Allow the origins from permissions.nix to override keyboard
    // shortcuts even though permissions.default.shortcuts blocks them.
    (function () {
      try {
        var Cc = Components.classes;
        var Ci = Components.interfaces;
        var perms = Cc["@mozilla.org/permissionmanager;1"].getService(
          Ci.nsIPermissionManager
        );
        var ssm = Cc["@mozilla.org/scriptsecuritymanager;1"].getService(
          Ci.nsIScriptSecurityManager
        );
        var origins = ${builtins.toJSON shortcutAllowOrigins};
        origins.forEach(function (origin) {
          try {
            perms.addFromPrincipal(
              ssm.createContentPrincipalFromOrigin(origin),
              "shortcuts",
              perms.ALLOW_ACTION,
              perms.EXPIRE_NEVER
            );
          } catch (e) {
            Components.utils.reportError(
              "firefox: could not allow shortcut override for " + origin + ": " + e
            );
          }
        });
      } catch (e) {
        try {
          Components.utils.reportError("firefox extraPrefs: " + e);
        } catch (e2) {}
      }
    })();
  '';
}
