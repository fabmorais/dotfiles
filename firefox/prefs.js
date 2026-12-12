// Firefox default prefs. hosts/common/post.sh symlinks this file into
// /usr/lib/firefox/browser/defaults/preferences/, so it works in every profile,
// even before the first start. A change in about:config/Settings is a user
// value in the profile and wins over these: copy it here to keep it.

// ─── Theme: follow the system GTK dark scheme ─────────────────────────
pref("widget.gtk.follow-system-theme", true);
pref("widget.gtk.theme.preferred-scheme", 1); // 0=light, 1=dark, 2=auto
pref("layout.css.prefers-color-scheme.content-override", 0); // 0=system
pref("ui.systemUsesDarkTheme", 1);
pref("browser.theme.content-theme", 0);
pref("browser.theme.toolbar-theme", 0);
pref("widget.use-xdg-desktop-portal.file-picker", 1);

// ─── Fonts ────────────────────────────────────────────────────────────
pref("font.default.x-western", "sans-serif");
pref("font.name.monospace.x-western", "CaskaydiaCove Nerd Font Mono");
pref("font.name.sans-serif.x-western", "CaskaydiaCove Nerd Font Mono");
pref("font.name.serif.x-western", "CaskaydiaCove Nerd Font");

// ─── Behaviour ────────────────────────────────────────────────────────
pref("browser.aboutConfig.showWarning", false);
pref("browser.startup.page", 3); // restore previous session
pref("browser.download.useDownloadDir", false); // ask where to save
pref("browser.toolbars.bookmarks.visibility", "never");
pref("browser.tabs.groups.smart.enabled", false);
pref("browser.tabs.groups.smart.userEnabled", false);
pref("findbar.highlightAll", true);
pref("accessibility.typeaheadfind.flashBar", 0);
pref("general.autoScroll", true);
pref("general.smoothScroll", true);
pref("middlemouse.paste", false);
pref("intl.accept_languages", "en-us");
pref("dom.events.asyncClipboard.clipboardItem", true);
pref("media.autoplay.default", 5); // block audio and video
pref("media.eme.enabled", true); // DRM (streaming sites)
pref("media.ffmpeg.vaapi.enabled", false);

// ─── New tab: blank, no sponsored/Pocket ──────────────────────────────
pref("browser.newtabpage.enabled", false);
pref("browser.newtabpage.activity-stream.showSponsored", false);
pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
pref("browser.newtabpage.activity-stream.section.highlights.includePocket", false);
pref("browser.newtabpage.activity-stream.asrouter.userprefs.cfr.addons", false);
pref("browser.newtabpage.activity-stream.asrouter.userprefs.cfr.features", false);

// ─── AI features off ──────────────────────────────────────────────────
pref("browser.ml.enable", false);
pref("browser.ml.chat.enabled", false);
pref("browser.ml.chat.menu", false);
pref("browser.ml.chat.page", false);
pref("browser.ml.chat.shortcuts", false);
pref("browser.ml.chat.sidebar", false);
pref("browser.ml.linkPreview.enabled", false);
pref("extensions.ml.enabled", false);

// ─── Telemetry ────────────────────────────────────────────────────────
pref("browser.discovery.enabled", false);
pref("browser.ping-centre.telemetry", false);
pref("browser.newtabpage.activity-stream.feeds.telemetry", false);
pref("browser.newtabpage.activity-stream.telemetry", false);
pref("browser.safebrowsing.downloads.remote.enabled", false);
pref("browser.safebrowsing.downloads.remote.block_potentially_unwanted", false);

// ─── Privacy ──────────────────────────────────────────────────────────
// RFP blocks mic/camera device lists: sites that need them go in
// privacy.resistFingerprinting.exemptedDomains (private overlay).
pref("privacy.resistFingerprinting", true);
pref("privacy.resistFingerprinting.block_mozAddonManager", true);
pref("privacy.resistFingerprinting.randomization.enabled", true);
pref("privacy.fingerprintingProtection", true);
pref("dom.maxHardwareConcurrency", 2);
pref("browser.contentblocking.category", "strict");
pref("privacy.trackingprotection.enabled", true);
pref("privacy.trackingprotection.socialtracking.enabled", true);
pref("privacy.trackingprotection.emailtracking.enabled", true);
pref("privacy.trackingprotection.allow_list.convenience.enabled", false);
pref("privacy.annotate_channels.strict_list.enabled", true);
pref("privacy.bounceTrackingProtection.mode", 1);
pref("privacy.query_stripping.enabled", true);
pref("privacy.query_stripping.enabled.pbmode", true);
pref("privacy.donottrackheader.enabled", true);
pref("geo.enabled", false);
pref("media.peerconnection.enabled", false); // WebRTC off (IP leak)
pref("dom.security.https_only_mode", true);
pref("network.trr.mode", 5); // DoH off (DNS via the LAN's Pi-hole)
pref("network.dns.disablePrefetch", true);
pref("network.prefetch-next", false);
pref("network.http.speculative-parallel-limit", 0);
pref("network.http.sendSecureXSiteReferrer", false);
pref("network.http.referer.disallowCrossSiteRelaxingDefault.top_navigation", true);

// History: custom, clear form data on shutdown, keep cookies and cache
pref("privacy.history.custom", true);
pref("privacy.clearHistory.formdata", true);
pref("privacy.clearOnShutdown_v2.formdata", true);
pref("privacy.clearOnShutdown_v2.cache", false);
pref("privacy.clearOnShutdown_v2.cookiesAndStorage", false);

// ─── Passwords and autofill live in 1Password ─────────────────────────
pref("signon.rememberSignons", false);
pref("signon.generation.enabled", false);
pref("signon.firefoxRelay.feature", "disabled");
pref("extensions.formautofill.creditCards.enabled", false);
pref("dom.forms.autocomplete.formautofill", true);
pref("security.insecure_field_warning.contextual.enabled", false);
pref("security.insecure_password.ui.enabled", false);
