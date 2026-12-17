# Bookmark Manager

Cross-platform Flutter bookmark & playlist manager targeting Android, iOS, Linux, macOS, Windows, and Web, built around two sections: **YouTube** playlists and **Chrome** bookmarks.

## Key Features

- **Native Google OAuth Authorization**:
  - Android / iOS / macOS / Web via `google_sign_in`.
  - Windows / Linux via RFC 8252 Loopback + RFC 7636 PKCE (`S256`) using the official Google OAuth 2.0 endpoints.
  - Tokens are stored in `flutter_secure_storage`.
- **Automatic Per-Section Activation**:
  - **YouTube**: probed via the official YouTube Data API v3 (`channels?mine=true`, `playlists?mine=true`). Remains disabled if the signed-in Google account has no YouTube channel/playlists.
  - **Chrome**: probed via local browser profile directories (reading `Local State` to match the signed-in Google email to its Chrome/Chromium/Edge/Brave `Bookmarks` file, similar to Firefox's profile importer). Remains disabled if no Chrome bookmarks exist for the account, and can also be activated by importing a Chrome profile or `bookmarks.html` file.
- **Demo Access**:
  - Try the entire UI and workflow immediately without logging in via **Demo Access** (supports *YouTube + Chrome*, *YouTube only*, and *Chrome only* presets).
- **Staged Editing with Save & Sync / Cancel**:
  - Additions, edits, deletions, drag-and-drop reordering, and cross-folder moves are staged in a working copy.
  - Use **Save & Sync** to push changes to YouTube Data API v3 / write back to the Chrome profile `Bookmarks` file (creating `.bookmark_manager.bak`), or **Cancel** to revert everything to the previous state.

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
