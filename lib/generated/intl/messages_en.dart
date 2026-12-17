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

  static String m0(title) =>
      "Collection \"${title}\" and its nested items will be removed from the working copy (you can Cancel before Save & Sync).";

  static String m1(count) => "Delete ${count} item(s) from the working copy?";

  static String m2(collections, items) =>
      "Staged into working copy: ${collections} collections, ${items} items";

  static String m3(count) => "Unsubscribed from ${count} channel(s)";

  static String m4(date) => "Last upload: ${date}";

  static String m5(months) => "${months} mo";

  static String m6(years) => "${years} yr";

  static String m7(checked, total) =>
      "Checking channels: ${checked} of ${total}…";

  static String m8(inactive, total) => "Inactive: ${inactive} of ${total}";

  static String m9(count) => "Unsubscribe (${count})";

  static String m10(done, total) => "Unsubscribing: ${done} of ${total}…";

  static String m11(profile) => "Chrome profile: ${profile}";

  static String m12(count, target) =>
      "Merge ${count} source(s) into \"${target}\" (duplicates will be skipped)";

  static String m13(count) => "Move (${count})";

  static String m14(added, updated, moved, reordered, deleted) =>
      "+${added} add, ~${updated} edit, ⇄${moved} move, ↕${reordered} order, −${deleted} del";

  static String m15(count) => "Unsaved changes: ${count}";

  static String m16(count) =>
      "Staged ${count} change(s). Click Save & Sync or Cancel to revert.";

  static String m17(count) => "${count} items to clean";

  static String m18(name) => "Scope: ${name}";

  static String m19(count) => "Selected: ${count}";

  static String m20(count) => "Collections: ${count}";

  static String m21(from, to) => "Dates: ${from} — ${to}";

  static String m22(visible, total) => "Showing: ${visible} of ${total}";

  static String m23(count) => "Items: ${count}";

  static String m24(error) => "Sync failed: ${error}";

  static String m25(channel) => "YouTube channel: ${channel}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountSectionTitle": MessageLookupByLibrary.simpleMessage(
      "Google Account",
    ),
    "actionCleanUrlsDesc": MessageLookupByLibrary.simpleMessage(
      "Strips utm_*, fbclid, gclid, si, and extra playlist query params from URLs.",
    ),
    "actionCleanUrlsTitle": MessageLookupByLibrary.simpleMessage(
      "Strip URL tracking params",
    ),
    "actionDuplicateBookmarksDesc": MessageLookupByLibrary.simpleMessage(
      "Finds matching URLs (ignoring UTM params and trailing slashes) and drops copies.",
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
      "Finds subscribed channels with no uploads for a year or more (customizable period) and lets you unsubscribe.",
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
    "actionSortByChannelDesc": MessageLookupByLibrary.simpleMessage(
      "Sorts playlist videos by channel (A–Z) then newest first and locks manual order.",
    ),
    "actionSortByChannelTitle": MessageLookupByLibrary.simpleMessage(
      "Group by channel & lock",
    ),
    "actionSortByDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Sorts folder bookmarks by domain and title and locks manual order.",
    ),
    "actionSortByDomainTitle": MessageLookupByLibrary.simpleMessage(
      "Group by domain & lock",
    ),
    "actionUnavailableVideosDesc": MessageLookupByLibrary.simpleMessage(
      "Detects Deleted video, Private video, and unavailable entries in scope.",
    ),
    "actionUnavailableVideosTitle": MessageLookupByLibrary.simpleMessage(
      "Remove unavailable videos",
    ),
    "actionUpgradeHttpsDesc": MessageLookupByLibrary.simpleMessage(
      "Upgrades legacy http:// links to https:// while skipping localhost and LAN hosts.",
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
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelChanges": MessageLookupByLibrary.simpleMessage("Cancel"),
    "changesReverted": MessageLookupByLibrary.simpleMessage(
      "Changes canceled and reverted to the previous state",
    ),
    "changesSavedSuccess": MessageLookupByLibrary.simpleMessage(
      "Changes saved and synced",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Clear search"),
    "clearSelection": MessageLookupByLibrary.simpleMessage("Clear selection"),
    "collapseAllFolders": MessageLookupByLibrary.simpleMessage(
      "Collapse all folders",
    ),
    "collapseFolder": MessageLookupByLibrary.simpleMessage("Collapse folder"),
    "collectionLabel": MessageLookupByLibrary.simpleMessage("Collection"),
    "compactView": MessageLookupByLibrary.simpleMessage("Compact view"),
    "compactViewSetting": MessageLookupByLibrary.simpleMessage(
      "Compact list layout",
    ),
    "confirmDeleteCollectionBody": m0,
    "confirmDeleteItemsBody": m1,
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
    "importedSuccess": m2,
    "inactiveSubsBadgeDefault": MessageLookupByLibrary.simpleMessage("1y+"),
    "inactiveSubsCustomMonthsLabel": MessageLookupByLibrary.simpleMessage(
      "Months",
    ),
    "inactiveSubsDialogTitle": MessageLookupByLibrary.simpleMessage(
      "Inactive YouTube subscriptions",
    ),
    "inactiveSubsDoneSnack": m3,
    "inactiveSubsLastUpload": m4,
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
      "All subscribed channels uploaded within the selected period.",
    ),
    "inactiveSubsOpenChannelTooltip": MessageLookupByLibrary.simpleMessage(
      "Open channel on YouTube",
    ),
    "inactiveSubsPresetMonths": m5,
    "inactiveSubsPresetYears": m6,
    "inactiveSubsScanning": m7,
    "inactiveSubsSummary": m8,
    "inactiveSubsUnsubscribeButton": m9,
    "inactiveSubsUnsubscribing": m10,
    "languageEn": MessageLookupByLibrary.simpleMessage("English"),
    "languageLabel": MessageLookupByLibrary.simpleMessage("Language"),
    "languageRu": MessageLookupByLibrary.simpleMessage("Русский"),
    "languageSystem": MessageLookupByLibrary.simpleMessage("System"),
    "linkedChromeProfile": m11,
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
    "mergeDialogSummary": m12,
    "mergeDialogTargetFolderLabel": MessageLookupByLibrary.simpleMessage(
      "Target folder (merge into)",
    ),
    "mergeDialogTargetPlaylistLabel": MessageLookupByLibrary.simpleMessage(
      "Target playlist (merge into)",
    ),
    "moveItemsTitle": m13,
    "moveToAction": MessageLookupByLibrary.simpleMessage("Move to..."),
    "navChrome": MessageLookupByLibrary.simpleMessage("Chrome"),
    "navSettings": MessageLookupByLibrary.simpleMessage("Settings"),
    "navYouTube": MessageLookupByLibrary.simpleMessage("YouTube"),
    "newFolderTitle": MessageLookupByLibrary.simpleMessage("New folder"),
    "newPlaylistTitle": MessageLookupByLibrary.simpleMessage("New playlist"),
    "noLocalChromeProfiles": MessageLookupByLibrary.simpleMessage(
      "No local Chrome/Chromium/Edge/Brave profiles found on this device.",
    ),
    "notesLabel": MessageLookupByLibrary.simpleMessage("Notes"),
    "oauthConfigMissing": MessageLookupByLibrary.simpleMessage(
      "OAuth Client IDs are not configured in .env (see .env.example and README.md) or platform config.",
    ),
    "openAction": MessageLookupByLibrary.simpleMessage("Open"),
    "parentFolderLabel": MessageLookupByLibrary.simpleMessage("Parent folder"),
    "pasteUrlsLabel": MessageLookupByLibrary.simpleMessage(
      "Paste YouTube URLs (one per line or \"Title | URL\")",
    ),
    "pendingChangesSummary": m14,
    "pendingChangesTitle": m15,
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "publishedPrefix": MessageLookupByLibrary.simpleMessage("Published"),
    "quickActionsAllClean": MessageLookupByLibrary.simpleMessage("All clean"),
    "quickActionsChoose": MessageLookupByLibrary.simpleMessage("Choose…"),
    "quickActionsDoneSnack": m16,
    "quickActionsIssuesFound": m17,
    "quickActionsRun": MessageLookupByLibrary.simpleMessage("Run"),
    "quickActionsScan": MessageLookupByLibrary.simpleMessage("Scan…"),
    "quickActionsScopeAll": MessageLookupByLibrary.simpleMessage(
      "Scope: all items",
    ),
    "quickActionsScopeCollection": m18,
    "quickActionsSelect": MessageLookupByLibrary.simpleMessage("Select"),
    "quickActionsStagedNote": MessageLookupByLibrary.simpleMessage(
      "All actions stage locally — review and click Save & Sync or Cancel at the top.",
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
    "selectedCount": m19,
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
    "statsCollections": m20,
    "statsDateSpan": m21,
    "statsFiltered": m22,
    "statsItems": m23,
    "subtitleChannelLabel": MessageLookupByLibrary.simpleMessage("Channel"),
    "subtitleDomainLabel": MessageLookupByLibrary.simpleMessage(
      "Domain / Source",
    ),
    "switchYouTubeAccount": MessageLookupByLibrary.simpleMessage(
      "Switch YouTube account / channel",
    ),
    "syncFailedError": m24,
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
    "youtubeChannelLabel": m25,
    "youtubeMultiAccountHint": MessageLookupByLibrary.simpleMessage(
      "If you have multiple YouTube channels or a Brand Account, tap \'Switch YouTube account / channel\' and select the right channel in Google.",
    ),
  };
}
