// user.js for Firefox on the RHEL VDI: my Zen setup, translated to plain
// Firefox. No bookmarks, history or accounts: settings only.
// Goes in the Firefox profile folder (about:profiles -> Root Directory),
// with Firefox closed. Applied at every start: change a setting for good
// by editing it here; a change made only in Firefox's UI is undone.
// Needs Firefox 136+ for vertical tabs and the custom new-tab wallpaper
// (check in about:support). Prefs locked by company policy just don't apply.

// ---------------- Look & layout (Zen -> Firefox) ----------------------------
// vertical tabs on the left, collapsed to icons, expand on hover
// (Zen: vertical tabs, left, sidebar collapsed)
user_pref("sidebar.revamp", true);
user_pref("sidebar.verticalTabs", true);
user_pref("sidebar.position_start", true);
user_pref("sidebar.visibility", "expand-on-hover");
user_pref("sidebar.animation.enabled", false);
// dark everywhere: browser UI and web pages
user_pref("extensions.activeThemeID", "firefox-compact-dark@mozilla.org");
user_pref("layout.css.prefers-color-scheme.content-override", 0);
// bookmarks bar on all tabs (empty until you add your own)
user_pref("browser.toolbars.bookmarks.visibility", "always");
// confirm before closing a window with several tabs
user_pref("browser.tabs.warnOnClose", true);
// new-tab page: wallpaper (upload wallpaper.png once, see README),
// 2 rows of shortcuts, no news/stories/sponsored/weather
user_pref("browser.newtabpage.enabled", true);
user_pref("browser.newtabpage.activity-stream.feeds.topsites", true);
user_pref("browser.newtabpage.activity-stream.topSitesRows", 2);
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.newtabpage.activity-stream.showSponsored", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
user_pref("browser.newtabpage.activity-stream.showWeather", false);
user_pref("browser.newtabpage.activity-stream.newtabWallpapers.enabled", true);
user_pref("browser.newtabpage.activity-stream.newtabWallpapers.customWallpaper.enabled", true);
// languages
user_pref("intl.accept_languages", "pt-pt,pt,en-us,en");

// ---------------- Speed (fits a VDI: no GPU tuning) -------------------------
// less eye candy
user_pref("general.smoothScroll", false);
user_pref("ui.prefersReducedMotion", 1);
// no background AI work
user_pref("browser.ml.enable", false);
user_pref("browser.ml.chat.enabled", false);
// no telemetry / studies (background uploads)
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("datareporting.policy.dataSubmissionEnabled", false);
user_pref("toolkit.telemetry.enabled", false);
user_pref("toolkit.telemetry.unified", false);
user_pref("toolkit.telemetry.archive.enabled", false);
user_pref("app.shield.optoutstudies.enabled", false);
user_pref("app.normandy.enabled", false);
// page loading (Betterfox "Fastfox" values)
user_pref("content.notify.interval", 100000);
user_pref("browser.cache.jsbc_compression_level", 3);
user_pref("media.memory_cache_max_size", 65536);
user_pref("network.http.max-connections", 1800);
user_pref("network.http.max-persistent-connections-per-server", 10);
user_pref("network.http.max-urgent-start-excessive-connections-per-host", 5);
user_pref("network.http.pacing.requests.enabled", false);
user_pref("network.dnsCacheExpiration", 3600);
user_pref("network.ssl_tokens_cache_capacity", 10240);
// memory: unload background tabs when RAM gets low; lazy tab restore
user_pref("browser.tabs.unloadOnLowMemory", true);
user_pref("browser.sessionstore.restore_tabs_lazily", true);
user_pref("browser.sessionstore.interval", 60000);    // write session every 60 s, not 15 s
