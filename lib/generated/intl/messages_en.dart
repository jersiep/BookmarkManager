// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(detail) => "Refreshing: ${detail}";

  static String m1(count) => "Updated from source (${count} changes)";

  static String m2(title) =>
      "Collection \"${title}\" and its nested items will be removed from the working copy (you can Cancel before Save & Sync).";

  static String m3(count) => "Delete ${count} item(s) from the working copy?";

  static String m4(count) => "Connections: ${count}";

  static String m5(count) => "Matches: ${count}";

  static String m6(nodes, edges) => "${nodes} nodes • ${edges} links";

  static String m7(shown, total) => "Showing ${shown} of ${total}";

  static String m8(collections, items) =>
      "Staged into working copy: ${collections} collections, ${items} items";

  static String m9(count) => "Unsubscribed from ${count} channel(s)";

  static String m10(date) => "Last upload: ${date}";

  static String m11(months) => "${months} mo";

  static String m12(years) => "${years} yr";

  static String m13(checked, total) =>
      "Checking channels: ${checked} of ${total}…";

  static String m14(inactive, total) => "Inactive: ${inactive} of ${total}";

  static String m15(count) => "Unsubscribe (${count})";

  static String m16(done, total) => "Unsubscribing: ${done} of ${total}…";

  static String m17(title) => "Invalid YouTube video link for “${title}”.";

  static String m18(profile) => "Chrome profile: ${profile}";

  static String m19(count, target) =>
      "Merge ${count} source(s) into \"${target}\" (duplicates will be skipped)";

  static String m20(count) => "Move (${count})";

  static String m21(added, updated, moved, reordered, deleted) =>
      "+${added} add, ~${updated} edit, ⇄${moved} move, ↕${reordered} order, −${deleted} del";

  static String m22(count) => "Unsaved changes: ${count}";

  static String m23(count) =>
      "Staged ${count} change(s). Click Save & Sync or Cancel to revert.";

  static String m24(count) => "${count} items to review";

  static String m25(name) => "Scope: ${name}";

  static String m26(count) => "Selected: ${count}";

  static String m27(profile, count) =>
      "Profile: ${profile} • ${count} bookmarks";

  static String m28(profile) => "Profile: ${profile}";

  static String m29(title, current, total, videos) =>
      "Playlist \"${title}\" (${current} of ${total}) • ${videos} videos";

  static String m30(title, current, total) =>
      "Playlist \"${title}\" (${current} of ${total})";

  static String m31(title, loaded, totalVideos, playlists) =>
      "\"${title}\" • ${loaded} of ${totalVideos} videos (${playlists} playlists)";

  static String m32(count) => "Collections: ${count}";

  static String m33(from, to) => "Dates: ${from} — ${to}";

  static String m34(visible, total) => "Showing: ${visible} of ${total}";

  static String m35(count) => "Items: ${count}";

  static String m36(error) => "Sync failed: ${error}";

  static String m37(channel) => "YouTube channel: ${channel}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountSectionTitle": MessageLookupByLibrary.simpleMessage(
      "Google Account",
    ),
    "actionCleanUrlsDesc": MessageLookupByLibrary.simpleMessage(
      "Removes utm_*, fbclid, gclid, si, ref and other tracking parameters.",
    ),
    "actionCleanUrlsTitle": MessageLookupByLibrary.simpleMessage(
      "Strip URL tracking params",
    ),
    "actionDuplicateBookmarksDesc": MessageLookupByLibrary.simpleMessage(
      "All items includes matches across folders. Keeps the first link in order.",
    ),
    "actionDuplicateBookmarksTitle": MessageLookupByLibrary.simpleMessage(
      "Remove duplicate bookmarks",
    ),
    "actionDuplicateVideosDesc": MessageLookupByLibrary.simpleMessage(
      "Removes repeated additions of the same video within each playlist.",
    ),
    "actionDuplicateVideosTitle": MessageLookupByLibrary.simpleMessage(
      "Remove duplicates in playlists",
    ),
    "actionEmptyFoldersDesc": MessageLookupByLibrary.simpleMessage(
      "Recursively removes empty subfolders while protecting Chrome root folders.",
    ),
    "actionEmptyFoldersTitle": MessageLookupByLibrary.simpleMessage(
      "Remove empty folders",
    ),
    "actionEmptyPlaylistsDesc": MessageLookupByLibrary.simpleMessage(
      "Removes empty user playlists while keeping system collections untouched.",
    ),
    "actionEmptyPlaylistsTitle": MessageLookupByLibrary.simpleMessage(
      "Remove empty playlists",
    ),
    "actionInactiveSubsDesc": MessageLookupByLibrary.simpleMessage(
      "Scans the entire account. Unsubscribing takes effect immediately on YouTube.",
    ),
    "actionInactiveSubsTitle": MessageLookupByLibrary.simpleMessage(
      "Unsubscribe inactive channels",
    ),
    "actionManualMergeFoldersDesc": MessageLookupByLibrary.simpleMessage(
      "Pick 2 or more folders and combine their bookmarks into one without duplicates.",
    ),
    "actionManualMergeFoldersTitle": MessageLookupByLibrary.simpleMessage(
      "Merge selected folders",
    ),
    "actionManualMergePlaylistsDesc": MessageLookupByLibrary.simpleMessage(
      "Pick 2 or more playlists and combine their videos into one without duplicates.",
    ),
    "actionManualMergePlaylistsTitle": MessageLookupByLibrary.simpleMessage(
      "Merge selected playlists",
    ),
    "actionMergeFoldersDesc": MessageLookupByLibrary.simpleMessage(
      "Merges sibling folders sharing the same name at the same tree level.",
    ),
    "actionMergeFoldersTitle": MessageLookupByLibrary.simpleMessage(
      "Merge duplicate folders",
    ),
    "actionMergePlaylistsDesc": MessageLookupByLibrary.simpleMessage(
      "Merges playlists with identical names and deduplicates their videos.",
    ),
    "actionMergePlaylistsTitle": MessageLookupByLibrary.simpleMessage(
      "Merge duplicate playlists",
    ),
    "actionSimplifyVideosDesc": MessageLookupByLibrary.simpleMessage(
      "Keeps only the video ID. Links will lose their start times and playlist context.",
    ),
    "actionSimplifyVideosTitle": MessageLookupByLibrary.simpleMessage(
      "Simplify video links",
    ),
    "actionSortByChannelDesc": MessageLookupByLibrary.simpleMessage(
      "Sorts playlist videos by channel (A–Z) then newest first and locks manual order.",
    ),
    "actionSortByChannelTitle": MessageLookupByLibrary.simpleMessage(
      "Sort by channel",
    ),
    "actionSortByDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Sorts folder bookmarks by domain and title and locks manual order.",
    ),
    "actionSortByDomainTitle": MessageLookupByLibrary.simpleMessage(
      "Sort by domain",
    ),
    "actionUnavailableVideosDesc": MessageLookupByLibrary.simpleMessage(
      "Detects Deleted video, Private video, and unavailable entries in scope.",
    ),
    "actionUnavailableVideosTitle": MessageLookupByLibrary.simpleMessage(
      "Remove unavailable videos",
    ),
    "actionUpgradeHttpsDesc": MessageLookupByLibrary.simpleMessage(
      "Changes only the protocol. HTTPS support is not verified.",
    ),
    "actionUpgradeHttpsTitle": MessageLookupByLibrary.simpleMessage(
      "Upgrade HTTP to HTTPS",
    ),
    "activeStatus": MessageLookupByLibrary.simpleMessage("Active"),
    "addBookmark": MessageLookupByLibrary.simpleMessage("Add"),
    "addCollection": MessageLookupByLibrary.simpleMessage("New"),
    "addedDateLabel": MessageLookupByLibrary.simpleMessage("Added date"),
    "addedPrefix": MessageLookupByLibrary.simpleMessage("Added"),
    "allCollections": MessageLookupByLibrary.simpleMessage("All items"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Bookmark Manager"),
    "appearanceSectionTitle": MessageLookupByLibrary.simpleMessage(
      "Appearance & UI",
    ),
    "applySortAsManual": MessageLookupByLibrary.simpleMessage(
      "Lock current sort as manual",
    ),
    "bgSyncApplyFresh": MessageLookupByLibrary.simpleMessage("Apply"),
    "bgSyncDismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "bgSyncFailed": MessageLookupByLibrary.simpleMessage(
      "Background refresh failed (showing cache)",
    ),
    "bgSyncPendingConflict": MessageLookupByLibrary.simpleMessage(
      "Fresh data available (unsaved edits kept)",
    ),
    "bgSyncRefreshing": MessageLookupByLibrary.simpleMessage(
      "Refreshing bookmarks in background…",
    ),
    "bgSyncRefreshingDetail": m0,
    "bgSyncRetry": MessageLookupByLibrary.simpleMessage("Retry"),
    "bgSyncUpToDate": MessageLookupByLibrary.simpleMessage(
      "Up to date (verified with cache)",
    ),
    "bgSyncUpdated": m1,
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelChanges": MessageLookupByLibrary.simpleMessage("Cancel"),
    "changesReverted": MessageLookupByLibrary.simpleMessage(
      "Changes canceled and reverted to the previous state",
    ),
    "changesSavedChromeRestartHint": MessageLookupByLibrary.simpleMessage(
      "Changes saved to the Chrome profile file. Restart Chrome to pick up the updates.",
    ),
    "changesSavedSuccess": MessageLookupByLibrary.simpleMessage(
      "Changes saved and synced",
    ),
    "chooseChromeFolderAction": MessageLookupByLibrary.simpleMessage(
      "Choose Chrome folder / file",
    ),
    "chromeAccessDeniedShort": MessageLookupByLibrary.simpleMessage(
      "macOS blocked access to Chrome profile folders.",
    ),
    "chromeFileChanged": MessageLookupByLibrary.simpleMessage(
      "Chrome bookmarks have changed on disk. Reload the profile before saving.",
    ),
    "chromeMacPermissionHint": MessageLookupByLibrary.simpleMessage(
      "macOS restricts access to Chrome profile data. Allow access only to Chrome\'s folder in Files & Folders, or grant Full Disk Access (add the app via \"+\" or drag it from Finder, then restart it). You can also pick the profile folder or file manually.",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Clear search"),
    "clearSelection": MessageLookupByLibrary.simpleMessage("Clear selection"),
    "collapseAllFolders": MessageLookupByLibrary.simpleMessage(
      "Collapse all folders",
    ),
    "collapseFolder": MessageLookupByLibrary.simpleMessage("Collapse folder"),
    "collectionLabel": MessageLookupByLibrary.simpleMessage("Collection"),
    "collectionSortCreatedAsc": MessageLookupByLibrary.simpleMessage(
      "Created date (oldest)",
    ),
    "collectionSortCreatedDesc": MessageLookupByLibrary.simpleMessage(
      "Created date (newest)",
    ),
    "collectionSortItemCountAsc": MessageLookupByLibrary.simpleMessage(
      "Fewest items first",
    ),
    "collectionSortItemCountDesc": MessageLookupByLibrary.simpleMessage(
      "Most items first",
    ),
    "collectionSortLatestItemAsc": MessageLookupByLibrary.simpleMessage(
      "Latest added item (oldest)",
    ),
    "collectionSortLatestItemDesc": MessageLookupByLibrary.simpleMessage(
      "Latest added item (newest)",
    ),
    "collectionSortLatestPublishedDesc": MessageLookupByLibrary.simpleMessage(
      "Latest uploaded video",
    ),
    "collectionSortLockManual": MessageLookupByLibrary.simpleMessage(
      "Lock current order as manual",
    ),
    "collectionSortManual": MessageLookupByLibrary.simpleMessage(
      "Manual order",
    ),
    "collectionSortResetManual": MessageLookupByLibrary.simpleMessage(
      "Reset to manual order",
    ),
    "collectionSortTitleAsc": MessageLookupByLibrary.simpleMessage(
      "Title: A → Z",
    ),
    "collectionSortTitleDesc": MessageLookupByLibrary.simpleMessage(
      "Title: Z → A",
    ),
    "collectionSortTooltip": MessageLookupByLibrary.simpleMessage("Sort lists"),
    "compactView": MessageLookupByLibrary.simpleMessage("Compact view"),
    "compactViewSetting": MessageLookupByLibrary.simpleMessage(
      "Compact list layout",
    ),
    "confirmDeleteCollectionBody": m2,
    "confirmDeleteItemsBody": m3,
    "confirmDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete selected?",
    ),
    "copyUrlAction": MessageLookupByLibrary.simpleMessage("Copy URL"),
    "deleteAction": MessageLookupByLibrary.simpleMessage("Delete"),
    "demoAccessButton": MessageLookupByLibrary.simpleMessage("Demo Access"),
    "demoBadge": MessageLookupByLibrary.simpleMessage("Demo"),
    "demoPresetBoth": MessageLookupByLibrary.simpleMessage("YouTube + Chrome"),
    "demoPresetChromeOnly": MessageLookupByLibrary.simpleMessage("Chrome only"),
    "demoPresetYouTubeOnly": MessageLookupByLibrary.simpleMessage(
      "YouTube only",
    ),
    "demoSectionSubtitle": MessageLookupByLibrary.simpleMessage(
      "Explore sorting, drag-and-drop, and Save/Cancel sync workflow immediately",
    ),
    "demoSectionTitle": MessageLookupByLibrary.simpleMessage(
      "Demo access without login",
    ),
    "descriptionLabel": MessageLookupByLibrary.simpleMessage("Description"),
    "detailedView": MessageLookupByLibrary.simpleMessage("Detailed view"),
    "disabledStatus": MessageLookupByLibrary.simpleMessage("Disabled"),
    "dragToFolderTooltip": MessageLookupByLibrary.simpleMessage(
      "Drag to a playlist or folder",
    ),
    "editAction": MessageLookupByLibrary.simpleMessage("Edit"),
    "editFolderTitle": MessageLookupByLibrary.simpleMessage("Edit folder"),
    "editPlaylistTitle": MessageLookupByLibrary.simpleMessage("Edit playlist"),
    "emptyListSubtitle": MessageLookupByLibrary.simpleMessage(
      "Add an item manually, import data, or select another collection",
    ),
    "emptyListTitle": MessageLookupByLibrary.simpleMessage("No items"),
    "excludeLikedFromAllTooltip": MessageLookupByLibrary.simpleMessage(
      "Exclude Liked Videos from All items",
    ),
    "expandAllFolders": MessageLookupByLibrary.simpleMessage(
      "Expand all folders",
    ),
    "expandFolder": MessageLookupByLibrary.simpleMessage("Expand folder"),
    "exportChromeJsonFile": MessageLookupByLibrary.simpleMessage(
      "Export Chrome Bookmarks JSON",
    ),
    "exportNetscapeHtmlFile": MessageLookupByLibrary.simpleMessage(
      "Export to bookmarks.html",
    ),
    "exportYouTubeCsv": MessageLookupByLibrary.simpleMessage("Export CSV"),
    "exportYouTubeJson": MessageLookupByLibrary.simpleMessage(
      "Export JSON (backup)",
    ),
    "exportedSuccess": MessageLookupByLibrary.simpleMessage(
      "File saved successfully",
    ),
    "fetchYouTubeMeta": MessageLookupByLibrary.simpleMessage(
      "Fetch from YouTube",
    ),
    "folders": MessageLookupByLibrary.simpleMessage("Folders"),
    "graphAutoRotate3d": MessageLookupByLibrary.simpleMessage("Auto-rotate 3D"),
    "graphConnectionsCount": m4,
    "graphEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Connect YouTube or import Chrome bookmarks to explore the relationship graph.",
    ),
    "graphEmptyTitle": MessageLookupByLibrary.simpleMessage("Graph is empty"),
    "graphFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "graphLegendCollection": MessageLookupByLibrary.simpleMessage(
      "Folder / Playlist",
    ),
    "graphLegendCrossLink": MessageLookupByLibrary.simpleMessage("Cross-link"),
    "graphLegendItem": MessageLookupByLibrary.simpleMessage("Item"),
    "graphLegendRoot": MessageLookupByLibrary.simpleMessage("Bookmarks"),
    "graphMatchesCount": m5,
    "graphMode2d": MessageLookupByLibrary.simpleMessage("2D Blocks"),
    "graphMode2dShort": MessageLookupByLibrary.simpleMessage("2D"),
    "graphMode3d": MessageLookupByLibrary.simpleMessage("3D Graph"),
    "graphMode3dShort": MessageLookupByLibrary.simpleMessage("3D"),
    "graphNodeLimit": MessageLookupByLibrary.simpleMessage("Node limit"),
    "graphOpenInSection": MessageLookupByLibrary.simpleMessage("Open in list"),
    "graphOpenLink": MessageLookupByLibrary.simpleMessage("Open link"),
    "graphRelayout": MessageLookupByLibrary.simpleMessage("Re-run layout"),
    "graphResetView": MessageLookupByLibrary.simpleMessage("Reset view"),
    "graphSearchHint": MessageLookupByLibrary.simpleMessage(
      "Search bookmarks and folders",
    ),
    "graphSettingsTitle": MessageLookupByLibrary.simpleMessage(
      "Graph settings",
    ),
    "graphShowItems": MessageLookupByLibrary.simpleMessage(
      "Show bookmarks & videos",
    ),
    "graphShowLabels": MessageLookupByLibrary.simpleMessage("Node labels"),
    "graphShowRelations": MessageLookupByLibrary.simpleMessage(
      "Cross-links (channels, domains, tags, duplicates)",
    ),
    "graphStatsSummary": m6,
    "graphTruncatedHint": m7,
    "graphZoomIn": MessageLookupByLibrary.simpleMessage("Zoom in"),
    "graphZoomOut": MessageLookupByLibrary.simpleMessage("Zoom out"),
    "importAction": MessageLookupByLibrary.simpleMessage("Import / Export"),
    "importChromeJsonFile": MessageLookupByLibrary.simpleMessage(
      "Pick Chrome Bookmarks (JSON) file",
    ),
    "importChromeLocalHint": MessageLookupByLibrary.simpleMessage(
      "Local browser profiles (Firefox-style profile import):",
    ),
    "importChromeProfile": MessageLookupByLibrary.simpleMessage(
      "Import from Chrome profile / file",
    ),
    "importChromeTitle": MessageLookupByLibrary.simpleMessage(
      "Chrome Profiles & Files",
    ),
    "importNetscapeHtmlFile": MessageLookupByLibrary.simpleMessage(
      "Import bookmarks.html (Netscape)",
    ),
    "importTakeoutCsv": MessageLookupByLibrary.simpleMessage(
      "Import Google Takeout CSV",
    ),
    "importUrlsAction": MessageLookupByLibrary.simpleMessage("Import URLs"),
    "importYouTubeJson": MessageLookupByLibrary.simpleMessage(
      "Import JSON (backup)",
    ),
    "importYouTubeTitle": MessageLookupByLibrary.simpleMessage(
      "Import YouTube",
    ),
    "importedSuccess": m8,
    "inactiveSubsBadgeDefault": MessageLookupByLibrary.simpleMessage("1y+"),
    "inactiveSubsCustomMonthsLabel": MessageLookupByLibrary.simpleMessage(
      "Months",
    ),
    "inactiveSubsDialogTitle": MessageLookupByLibrary.simpleMessage(
      "Inactive YouTube subscriptions",
    ),
    "inactiveSubsDoneSnack": m9,
    "inactiveSubsImmediate": MessageLookupByLibrary.simpleMessage(
      "Unsubscribing takes effect immediately on YouTube. Cancel cannot restore subscriptions.",
    ),
    "inactiveSubsLastUpload": m10,
    "inactiveSubsLoading": MessageLookupByLibrary.simpleMessage(
      "Loading subscriptions…",
    ),
    "inactiveSubsMinPeriodLabel": MessageLookupByLibrary.simpleMessage(
      "No uploads for at least:",
    ),
    "inactiveSubsMonthsUnit": MessageLookupByLibrary.simpleMessage("mo"),
    "inactiveSubsNoUploads": MessageLookupByLibrary.simpleMessage(
      "No published videos",
    ),
    "inactiveSubsNoneFound": MessageLookupByLibrary.simpleMessage(
      "No inactive channels found among those checked.",
    ),
    "inactiveSubsOpenChannelTooltip": MessageLookupByLibrary.simpleMessage(
      "Open channel on YouTube",
    ),
    "inactiveSubsPresetMonths": m11,
    "inactiveSubsPresetYears": m12,
    "inactiveSubsScanning": m13,
    "inactiveSubsSummary": m14,
    "inactiveSubsUnsubscribeButton": m15,
    "inactiveSubsUnsubscribing": m16,
    "includeLikedInAllLabel": MessageLookupByLibrary.simpleMessage(
      "Include Liked Videos",
    ),
    "includeLikedInAllTooltip": MessageLookupByLibrary.simpleMessage(
      "Include Liked Videos in All items",
    ),
    "invalidYouTubeVideo": m17,
    "languageEn": MessageLookupByLibrary.simpleMessage("English"),
    "languageLabel": MessageLookupByLibrary.simpleMessage("Language"),
    "languageRu": MessageLookupByLibrary.simpleMessage("Русский"),
    "languageSystem": MessageLookupByLibrary.simpleMessage("System"),
    "linkedChromeProfile": m18,
    "loginCapabilitiesHint": MessageLookupByLibrary.simpleMessage(
      "After signing in, YouTube and Chrome sections activate automatically based on what is found in your Google account.",
    ),
    "loginSubtitle": MessageLookupByLibrary.simpleMessage(
      "Unified manager for YouTube playlists and Chrome bookmarks with native Google sign-in",
    ),
    "manualOrderTip": MessageLookupByLibrary.simpleMessage(
      "To drag-reorder items, select a specific collection, choose Manual order, and clear search.",
    ),
    "mergeDialogDeleteSources": MessageLookupByLibrary.simpleMessage(
      "Delete source collections after merge",
    ),
    "mergeDialogSourcesFolderLabel": MessageLookupByLibrary.simpleMessage(
      "Source folders (pick 1 or more)",
    ),
    "mergeDialogSourcesPlaylistLabel": MessageLookupByLibrary.simpleMessage(
      "Source playlists (pick 1 or more)",
    ),
    "mergeDialogSubmit": MessageLookupByLibrary.simpleMessage("Merge"),
    "mergeDialogSummary": m19,
    "mergeDialogTargetFolderLabel": MessageLookupByLibrary.simpleMessage(
      "Target folder (merge into)",
    ),
    "mergeDialogTargetPlaylistLabel": MessageLookupByLibrary.simpleMessage(
      "Target playlist (merge into)",
    ),
    "moveItemsTitle": m20,
    "moveToAction": MessageLookupByLibrary.simpleMessage("Move to..."),
    "navChrome": MessageLookupByLibrary.simpleMessage("Chrome"),
    "navGraph": MessageLookupByLibrary.simpleMessage("Graph"),
    "navSettings": MessageLookupByLibrary.simpleMessage("Settings"),
    "navYouTube": MessageLookupByLibrary.simpleMessage("YouTube"),
    "newFolderTitle": MessageLookupByLibrary.simpleMessage("New folder"),
    "newPlaylistTitle": MessageLookupByLibrary.simpleMessage("New playlist"),
    "noLocalChromeProfiles": MessageLookupByLibrary.simpleMessage(
      "No local Chrome/Chromium/Edge/Brave profiles found on this device.",
    ),
    "noProfilesInSelectedFolder": MessageLookupByLibrary.simpleMessage(
      "No Chrome Bookmarks file was found in the selected folder.",
    ),
    "notesLabel": MessageLookupByLibrary.simpleMessage("Notes"),
    "oauthConfigMissing": MessageLookupByLibrary.simpleMessage(
      "OAuth Client IDs are not configured in .env (see .env.example and README.md) or platform config.",
    ),
    "openAction": MessageLookupByLibrary.simpleMessage("Open"),
    "openMacFilesAndFoldersSettings": MessageLookupByLibrary.simpleMessage(
      "Files & Folders (Chrome)",
    ),
    "openMacFullDiskAccessSettings": MessageLookupByLibrary.simpleMessage(
      "Full Disk Access",
    ),
    "openSystemSettings": MessageLookupByLibrary.simpleMessage(
      "Open System Settings",
    ),
    "parentFolderLabel": MessageLookupByLibrary.simpleMessage("Parent folder"),
    "pasteUrlsLabel": MessageLookupByLibrary.simpleMessage(
      "Paste YouTube URLs (one per line or \"Title | URL\")",
    ),
    "pendingChangesSummary": m21,
    "pendingChangesTitle": m22,
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "publishedPrefix": MessageLookupByLibrary.simpleMessage("Published"),
    "quickActionsAllClean": MessageLookupByLibrary.simpleMessage("All clean"),
    "quickActionsChoose": MessageLookupByLibrary.simpleMessage("Choose…"),
    "quickActionsDoneSnack": m23,
    "quickActionsIssuesFound": m24,
    "quickActionsRun": MessageLookupByLibrary.simpleMessage("Run"),
    "quickActionsScan": MessageLookupByLibrary.simpleMessage("Scan…"),
    "quickActionsScopeAll": MessageLookupByLibrary.simpleMessage(
      "Scope: all items",
    ),
    "quickActionsScopeCollection": m25,
    "quickActionsSelect": MessageLookupByLibrary.simpleMessage("Select"),
    "quickActionsStagedNote": MessageLookupByLibrary.simpleMessage(
      "Review or cancel bookmark and playlist edits before saving.",
    ),
    "quickActionsTitle": MessageLookupByLibrary.simpleMessage("Quick actions"),
    "quickActionsToggleTooltip": MessageLookupByLibrary.simpleMessage(
      "Quick actions panel",
    ),
    "recheckAccount": MessageLookupByLibrary.simpleMessage("Recheck account"),
    "reloadConfirmBody": MessageLookupByLibrary.simpleMessage(
      "You have unsaved edits. Reloading from the source will overwrite them.",
    ),
    "reloadConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Discard unsaved changes?",
    ),
    "reloadFromSource": MessageLookupByLibrary.simpleMessage(
      "Reload from source",
    ),
    "reorderHandleTooltip": MessageLookupByLibrary.simpleMessage("Reorder"),
    "rescanProfilesAction": MessageLookupByLibrary.simpleMessage(
      "Rescan profiles",
    ),
    "revealAppInFinder": MessageLookupByLibrary.simpleMessage(
      "Reveal app in Finder",
    ),
    "rootLevel": MessageLookupByLibrary.simpleMessage("Root level"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveAndSync": MessageLookupByLibrary.simpleMessage("Save & Sync"),
    "searchFoldersHint": MessageLookupByLibrary.simpleMessage(
      "Search folders...",
    ),
    "searchHint": MessageLookupByLibrary.simpleMessage(
      "Search by title, URL, channel, or tags...",
    ),
    "searchPlaylistsHint": MessageLookupByLibrary.simpleMessage(
      "Search playlists...",
    ),
    "sectionDisabledDescChrome": MessageLookupByLibrary.simpleMessage(
      "No Chrome bookmarks were found in local browser profiles for this Google account. You can recheck or import from a Chrome profile directory / file.",
    ),
    "sectionDisabledDescYouTube": MessageLookupByLibrary.simpleMessage(
      "This Google account does not have a YouTube channel or playlists yet. Create a channel and tap Recheck account.",
    ),
    "sectionDisabledTitleChrome": MessageLookupByLibrary.simpleMessage(
      "Chrome section is disabled",
    ),
    "sectionDisabledTitleYouTube": MessageLookupByLibrary.simpleMessage(
      "YouTube section is disabled",
    ),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select all"),
    "selectedCount": m26,
    "signInWithGoogle": MessageLookupByLibrary.simpleMessage(
      "Sign in with Google",
    ),
    "signOut": MessageLookupByLibrary.simpleMessage("Sign out"),
    "signingInProgress": MessageLookupByLibrary.simpleMessage(
      "Signing in and checking account...",
    ),
    "sortDateAddedAsc": MessageLookupByLibrary.simpleMessage("Oldest first"),
    "sortDateAddedDesc": MessageLookupByLibrary.simpleMessage("Newest first"),
    "sortDateUpdatedDesc": MessageLookupByLibrary.simpleMessage(
      "Recently updated",
    ),
    "sortManual": MessageLookupByLibrary.simpleMessage("Manual order"),
    "sortSourceAsc": MessageLookupByLibrary.simpleMessage("Channel / Domain"),
    "sortTitleAsc": MessageLookupByLibrary.simpleMessage("Title (A–Z)"),
    "sortTitleDesc": MessageLookupByLibrary.simpleMessage("Title (Z–A)"),
    "startupImportedChromeCount": m27,
    "startupImportingChromeProfile": m28,
    "startupImportingPlaylist": m29,
    "startupImportingPlaylistStart": m30,
    "startupImportingVideos": m31,
    "startupLoadingChrome": MessageLookupByLibrary.simpleMessage(
      "Reading Chrome bookmarks…",
    ),
    "startupLoadingYouTube": MessageLookupByLibrary.simpleMessage(
      "Loading YouTube playlists…",
    ),
    "startupRestoringSession": MessageLookupByLibrary.simpleMessage(
      "Restoring session…",
    ),
    "statsCollections": m32,
    "statsDateSpan": m33,
    "statsFiltered": m34,
    "statsItems": m35,
    "subtitleChannelLabel": MessageLookupByLibrary.simpleMessage("Channel"),
    "subtitleDomainLabel": MessageLookupByLibrary.simpleMessage(
      "Domain / Source",
    ),
    "switchYouTubeAccount": MessageLookupByLibrary.simpleMessage(
      "Switch YouTube account / channel",
    ),
    "syncFailedError": m36,
    "tagsLabel": MessageLookupByLibrary.simpleMessage("Tags (comma separated)"),
    "targetCollectionLabel": MessageLookupByLibrary.simpleMessage(
      "Target collection",
    ),
    "themeDark": MessageLookupByLibrary.simpleMessage("Dark"),
    "themeLabel": MessageLookupByLibrary.simpleMessage("Theme"),
    "themeLight": MessageLookupByLibrary.simpleMessage("Light"),
    "themeSystem": MessageLookupByLibrary.simpleMessage("System"),
    "titleLabel": MessageLookupByLibrary.simpleMessage("Title"),
    "updatedPrefix": MessageLookupByLibrary.simpleMessage("Updated"),
    "urlCopied": MessageLookupByLibrary.simpleMessage("URL copied"),
    "urlLabel": MessageLookupByLibrary.simpleMessage("URL"),
    "validationInvalidUrl": MessageLookupByLibrary.simpleMessage(
      "Enter a valid http/https URL",
    ),
    "validationRequired": MessageLookupByLibrary.simpleMessage(
      "Required field",
    ),
    "watchLaterApiLimitedBadge": MessageLookupByLibrary.simpleMessage("API"),
    "watchLaterImportTakeout": MessageLookupByLibrary.simpleMessage(
      "Import Google Takeout CSV",
    ),
    "watchLaterOpenYouTube": MessageLookupByLibrary.simpleMessage(
      "Open Watch Later on YouTube",
    ),
    "watchLaterReadPolicy": MessageLookupByLibrary.simpleMessage(
      "Google YouTube API documentation",
    ),
    "watchLaterTitle": MessageLookupByLibrary.simpleMessage("Watch Later"),
    "watchLaterUnavailableBody": MessageLookupByLibrary.simpleMessage(
      "Under Google\'s policy since 2016, the official YouTube Data API v3 does not expose the system Watch Later (WL) playlist to third-party apps. You can open it directly on YouTube or import it via Google Takeout CSV.",
    ),
    "watchLaterUnavailableTitle": MessageLookupByLibrary.simpleMessage(
      "Watch Later is restricted by Google policy",
    ),
    "youtubeChannelLabel": m37,
    "youtubeMissingId": MessageLookupByLibrary.simpleMessage(
      "Missing YouTube identifier. Reload the section before retrying.",
    ),
    "youtubeMultiAccountHint": MessageLookupByLibrary.simpleMessage(
      "If you have multiple YouTube channels or a Brand Account, tap \'Switch YouTube account / channel\' and select the right channel in Google.",
    ),
    "youtubePartialSync": MessageLookupByLibrary.simpleMessage(
      "Some changes are already on YouTube. Cancel only discards the remaining draft.",
    ),
    "youtubeWriteUnknown": MessageLookupByLibrary.simpleMessage(
      "YouTube did not confirm the write. Reload the section and check the result before making more changes. Reloading discards unsaved edits.",
    ),
  };
}
