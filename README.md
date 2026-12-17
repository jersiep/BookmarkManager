# Bookmark Manager

Cross-platform Flutter bookmark & playlist manager targeting Android, iOS, Linux, macOS, Windows, and Web, built around two sections: **YouTube** playlists and **Chrome** bookmarks.

## Features

### Authentication & Account Discovery
- **Native Google OAuth Authorization**:
  - Android / iOS / macOS / Web via `google_sign_in` v7.
  - Windows / Linux via RFC 8252 Loopback + RFC 7636 PKCE (`S256`) using the official Google OAuth 2.0 endpoints (`prompt=select_account consent`).
  - Tokens and session state are stored in `flutter_secure_storage`.
- **Automatic Per-Section Activation & Diagnostics**:
  - **YouTube**: probed via the official YouTube Data API v3 (`channels?mine=true`, `playlists?mine=true`), with multi-account / Brand Account switching and actionable API error diagnostics.
  - **Chrome**: probed via local Chrome / Chromium / Edge / Brave profile directories (`Local State` email matching + `Bookmarks` JSON). Remains disabled if no Chrome bookmarks exist for the signed-in account, and can be activated manually via profile or file import.
- **Offline Demo Access**:
  - Explore every feature without logging in via **Demo Access** (*YouTube + Chrome*, *YouTube only*, and *Chrome only* presets).

### YouTube Playlists & Subscriptions
- **Pinned System Collections**: **Liked Videos** (`LL`) and **Watch Later** appear pinned above **All items**. When Watch Later is restricted by Google's 2016 YouTube Data API v3 policy, selecting it explains the restriction with direct links to `youtube.com/playlist?list=WL`, Google API policy docs, and Google Takeout CSV import.
- **Full Playlist & Video Management**: Create, edit, and delete playlists/videos, view item counts and dates, reorder items/playlists manually via drag-and-drop handles, and move videos across playlists.
- **Inactive Channel Unsubscribe Scanner**: Scan all subscribed YouTube channels (`subscriptions`, `channels`, `playlistItems`) for inactivity over a customizable period (default `1 year`, presets `3 mo` / `6 mo` / `1 yr` / `2 yr` / `3 yr` or custom months), open channels to inspect, and batch-unsubscribe.

### Chrome Bookmarks
- **Local Profile Discovery & Safe Write-Back**: Reads and writes Chrome/Chromium/Edge/Brave `Bookmarks` JSON directly while creating a `.bookmark_manager.bak` backup before modification.
- **Collapsible Nested Folder Tree**: Expand/collapse individual nested folders, **Collapse All / Expand All**, live subtree bookmark counts, and drag-and-drop bookmark sorting/moves across folders.

### Search, Sorting & Navigation
- **Dual Live Search**: Search bookmarks/videos (title, URL, channel/domain, notes, tags) AND filter playlists/folders directly inside the left tree (automatically keeping parent folder context for nested Chrome matches).
- **Clickable Collection Badges in All Items**: Every item in **All items** displays a clickable badge showing its playlist or folder; clicking it jumps straight to that collection and expands collapsed parent folders.
- **Sorting & Manual Lock**: Sort by manual order, newest/oldest added, recently updated, title A–Z / Z–A, or channel/domain, with **Lock current sort as manual** and compact/detailed row density toggle.

### Staged Editing (`Save & Sync` / `Cancel`)
- Every edit, addition, deletion, merge, reorder, and cleanup stages locally in a working copy with a live diff summary bar (`+add, ~edit, ⇄move, ↕order, −del`).
- Review changes first, then click **Save & Sync** to push changes to YouTube / Chrome `Bookmarks`, or **Cancel** to discard all uncommitted edits.

### Quick Actions (Routine Automation)
Available inline as the right-side 3rd pane (`>= 1020` px) or via the `AppBar` magic-wand badge on narrow/mobile screens. Actions apply strictly to the currently selected playlist/folder (or all collections when **All items** is selected) and include **Select** highlighting:
- **YouTube**:
  - Remove unavailable videos (`Deleted video`, `Private video`, `Unavailable video`).
  - Scan & unsubscribe from inactive channels (configurable `1 yr+` threshold).
  - Remove duplicate videos within each playlist.
  - Remove empty user playlists (protecting system collections).
  - Auto-merge duplicate-named playlists (deduplicating videos).
  - Manually merge 2 or more selected playlists into one (with deduplication and optional source deletion).
  - Strip tracking/playlist URL parameters (`?si=`, `&list=`, `&t=`, `youtu.be/` normalization).
  - Group playlist videos by channel & lock manual order.
- **Chrome**:
  - Remove duplicate bookmarks (ignoring UTM params and trailing slashes).
  - Strip URL tracking parameters (`utm_*`, `fbclid`, `gclid`, `yclid`, `si`, `ref`, etc.).
  - Upgrade `http://` links to `https://` (skipping `localhost`, `.local`, and private LAN hosts).
  - Recursively remove empty subfolders (protecting Chrome root folders).
  - Auto-merge duplicate-named sibling folders.
  - Manually merge 2 or more selected folders into one (with deduplication and optional source deletion).
  - Group folder bookmarks by domain & lock manual order.

### Compatible Import & Export
- **YouTube**: Export & re-import lossless JSON backups (`bookmark_manager_youtube_v1`), export & re-import multi-playlist CSVs (compatible with Google Takeout CSV), and bulk-import pasted video URLs.
- **Chrome**: Import from discovered local browser profiles, import/export Chrome `Bookmarks` JSON, and import/export Netscape `bookmarks.html`.

### Adaptive UI & Desktop Experience
- **Material 3 Expressive**: Dynamic expressive color schemes (`light`, `dark`, `system`), unified cards/pills, Russian & English localization.
- **Responsive Across Devices**: 3-pane desktop layout (`>= 1020` px), 2-pane tablet/foldable layout (`>= 600` px), and 1-pane mobile layout with horizontal collection chips & bottom sheets.
- **Desktop Window Persistence**: Remembers window position, size, and maximized state across launches on Windows, macOS, and Linux.

## Google Cloud OAuth Setup

1. Copy `.env.example` to `.env` in the project root:
   ```env
   GOOGLE_WEB_CLIENT_ID=...
   GOOGLE_IOS_CLIENT_ID=...
   GOOGLE_DESKTOP_CLIENT_ID=...
   GOOGLE_DESKTOP_CLIENT_SECRET=...

   # Optional personal / distribution identity overrides (open-source defaults shown)
   APP_NAME=Bookmark Manager
   APP_ORG=com.example
   APP_ID=com.example.bookmark_manager
   APP_BUNDLE_ID=com.example.bookmarkManager
   APP_COPYRIGHT=Copyright (c) 2026 Bookmark Manager Contributors
   ```
2. Enable **YouTube Data API v3** in your Google Cloud project and configure OAuth consent screen with scope `https://www.googleapis.com/auth/youtube`.
3. Configure platform credentials:
   - **Android**: Add your app package (`<APP_ID>`, default `com.example.bookmark_manager`) + SHA-1 fingerprint as an Android OAuth client in Google Cloud Console and add `GOOGLE_WEB_CLIENT_ID` for server/auth flows.
   - **iOS / macOS**: Create an iOS OAuth client and add the reversed client ID URL scheme to `Info.plist`. To override the bundle ID or copyright locally without touching git-tracked files, create gitignored `ios/Flutter/Local.xcconfig` / `macos/Runner/Configs/Local.xcconfig` setting `APP_BUNDLE_ID=...` and `PRODUCT_COPYRIGHT=...`.
   - **Web**: Create a Web OAuth client and set `GOOGLE_WEB_CLIENT_ID` (or `<meta name="google-signin-client_id" ...>` in `web/index.html`).
   - **Windows / Linux Desktop**: Create a **Desktop app** OAuth client and set `GOOGLE_DESKTOP_CLIENT_ID` (and `GOOGLE_DESKTOP_CLIENT_SECRET` if required by your client type). Windows (`Runner.rc`) and Linux (`APPLICATION_ID`) automatically read `APP_ID`, `APP_ORG`, `APP_NAME`, and `APP_COPYRIGHT` from `.env` (falling back to generic open-source defaults when omitted).

## License

Released under the [MIT License](LICENSE).
