// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ru locale. All the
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
  String get localeName => 'ru';

  static String m0(title) =>
      "Коллекция «${title}» и все вложенные элементы будут удалены из рабочей копии (до нажатия «Сохранить и синхронизировать» удаление можно отменить).";

  static String m1(count) => "Удалить записей (${count}) из рабочей копии?";

  static String m2(collections, items) =>
      "Загружено в рабочую копию: ${collections} колл., ${items} зап.";

  static String m3(count) => "Отписка выполнена для каналов: ${count}";

  static String m4(date) => "Последнее видео: ${date}";

  static String m5(months) => "${months} мес.";

  static String m6(years) => "${years} г.";

  static String m7(checked, total) =>
      "Проверка каналов: ${checked} из ${total}…";

  static String m8(inactive, total) => "Неактивных: ${inactive} из ${total}";

  static String m9(count) => "Отписаться (${count})";

  static String m10(done, total) => "Отписка: ${done} из ${total}…";

  static String m11(profile) => "Профиль Chrome: ${profile}";

  static String m12(count, target) =>
      "Будет объединено источников: ${count} → «${target}» (дубликаты будут пропущены)";

  static String m13(count) => "Переместить (${count})";

  static String m14(added, updated, moved, reordered, deleted) =>
      "+${added} доб., ~${updated} изм., ⇄${moved} перем., ↕${reordered} сорт., −${deleted} удал.";

  static String m15(count) => "Несохранённые изменения: ${count}";

  static String m16(count) =>
      "Применено к черновику (${count}). Нажмите «Сохранить и синхронизировать» или «Отменить».";

  static String m17(count) => "Найдено задач: ${count}";

  static String m18(name) => "Область: ${name}";

  static String m19(count) => "Выбрано: ${count}";

  static String m20(count) => "Коллекций: ${count}";

  static String m21(from, to) => "Даты: ${from} — ${to}";

  static String m22(visible, total) => "Показано: ${visible} из ${total}";

  static String m23(count) => "Записей: ${count}";

  static String m24(error) => "Ошибка синхронизации: ${error}";

  static String m25(channel) => "Канал YouTube: ${channel}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountSectionTitle": MessageLookupByLibrary.simpleMessage(
      "Аккаунт Google",
    ),
    "actionCleanUrlsDesc": MessageLookupByLibrary.simpleMessage(
      "Удаляет utm_*, fbclid, gclid, si и служебные параметры плейлистов в URL.",
    ),
    "actionCleanUrlsTitle": MessageLookupByLibrary.simpleMessage(
      "Очистить ссылки от трекинг-меток",
    ),
    "actionDuplicateBookmarksDesc": MessageLookupByLibrary.simpleMessage(
      "Находит одинаковые ссылки (без учёта UTM-меток и завершающего слэша) и удаляет копии.",
    ),
    "actionDuplicateBookmarksTitle": MessageLookupByLibrary.simpleMessage(
      "Удалить дубликаты закладок",
    ),
    "actionDuplicateVideosDesc": MessageLookupByLibrary.simpleMessage(
      "Удаляет повторные добавления одного и того же видео внутри каждого плейлиста.",
    ),
    "actionDuplicateVideosTitle": MessageLookupByLibrary.simpleMessage(
      "Удалить дубликаты в плейлистах",
    ),
    "actionEmptyFoldersDesc": MessageLookupByLibrary.simpleMessage(
      "Рекурсивно очищает пустые пользовательские папки, сохраняя корневые разделы Chrome.",
    ),
    "actionEmptyFoldersTitle": MessageLookupByLibrary.simpleMessage(
      "Удалить пустые папки",
    ),
    "actionEmptyPlaylistsDesc": MessageLookupByLibrary.simpleMessage(
      "Убирает обычные плейлисты без видео (не трогая системные).",
    ),
    "actionEmptyPlaylistsTitle": MessageLookupByLibrary.simpleMessage(
      "Удалить пустые плейлисты",
    ),
    "actionInactiveSubsDesc": MessageLookupByLibrary.simpleMessage(
      "Находит каналы, на которых не выходили видео год и дольше (срок настраивается), и позволяет отписаться.",
    ),
    "actionInactiveSubsTitle": MessageLookupByLibrary.simpleMessage(
      "Удалить неактивные подписки",
    ),
    "actionManualMergeFoldersDesc": MessageLookupByLibrary.simpleMessage(
      "Выберите 2 и более папки и слейте их закладки в одну без дубликатов.",
    ),
    "actionManualMergeFoldersTitle": MessageLookupByLibrary.simpleMessage(
      "Объединить выбранные папки",
    ),
    "actionManualMergePlaylistsDesc": MessageLookupByLibrary.simpleMessage(
      "Выберите 2 и более плейлиста и слейте их видео в один без дубликатов.",
    ),
    "actionManualMergePlaylistsTitle": MessageLookupByLibrary.simpleMessage(
      "Объединить выбранные плейлисты",
    ),
    "actionMergeFoldersDesc": MessageLookupByLibrary.simpleMessage(
      "Сливает соседние папки с одинаковым именем на одном уровне дерева.",
    ),
    "actionMergeFoldersTitle": MessageLookupByLibrary.simpleMessage(
      "Объединить дубликаты папок",
    ),
    "actionMergePlaylistsDesc": MessageLookupByLibrary.simpleMessage(
      "Сливает плейлисты с одинаковым названием и убирает повторяющиеся видео.",
    ),
    "actionMergePlaylistsTitle": MessageLookupByLibrary.simpleMessage(
      "Объединить дубликаты плейлистов",
    ),
    "actionSortByChannelDesc": MessageLookupByLibrary.simpleMessage(
      "Сортирует видео внутри плейлистов по каналу (А–Я) и дате и закрепляет ручной порядок.",
    ),
    "actionSortByChannelTitle": MessageLookupByLibrary.simpleMessage(
      "Разложить по каналам",
    ),
    "actionSortByDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Группирует закладки в папках по сайту и названию и закрепляет ручной порядок.",
    ),
    "actionSortByDomainTitle": MessageLookupByLibrary.simpleMessage(
      "Разложить по доменам",
    ),
    "actionUnavailableVideosDesc": MessageLookupByLibrary.simpleMessage(
      "Находит Deleted video, Private video и недоступные ролики в выбранной области.",
    ),
    "actionUnavailableVideosTitle": MessageLookupByLibrary.simpleMessage(
      "Удалить недоступные видео",
    ),
    "actionUpgradeHttpsDesc": MessageLookupByLibrary.simpleMessage(
      "Обновляет устаревшие http:// ссылки на https://, не трогая localhost и локальные адреса.",
    ),
    "actionUpgradeHttpsTitle": MessageLookupByLibrary.simpleMessage(
      "Перевести HTTP на HTTPS",
    ),
    "activeStatus": MessageLookupByLibrary.simpleMessage("Активен"),
    "addBookmark": MessageLookupByLibrary.simpleMessage("Добавить"),
    "addCollection": MessageLookupByLibrary.simpleMessage("Создать"),
    "addedDateLabel": MessageLookupByLibrary.simpleMessage("Дата добавления"),
    "addedPrefix": MessageLookupByLibrary.simpleMessage("Добавлено"),
    "allCollections": MessageLookupByLibrary.simpleMessage("Все элементы"),
    "appTitle": MessageLookupByLibrary.simpleMessage("Менеджер закладок"),
    "appearanceSectionTitle": MessageLookupByLibrary.simpleMessage(
      "Оформление и интерфейс",
    ),
    "applySortAsManual": MessageLookupByLibrary.simpleMessage(
      "Закрепить текущий порядок",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "cancelChanges": MessageLookupByLibrary.simpleMessage("Отменить"),
    "changesReverted": MessageLookupByLibrary.simpleMessage(
      "Изменения отменены, восстановлено исходное состояние",
    ),
    "changesSavedSuccess": MessageLookupByLibrary.simpleMessage(
      "Изменения сохранены и синхронизированы",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Очистить поиск"),
    "clearSelection": MessageLookupByLibrary.simpleMessage("Сбросить выбор"),
    "collapseAllFolders": MessageLookupByLibrary.simpleMessage(
      "Свернуть все папки",
    ),
    "collapseFolder": MessageLookupByLibrary.simpleMessage("Свернуть папку"),
    "collectionLabel": MessageLookupByLibrary.simpleMessage("Коллекция"),
    "compactView": MessageLookupByLibrary.simpleMessage("Компактный вид"),
    "compactViewSetting": MessageLookupByLibrary.simpleMessage(
      "Компактный режим списков",
    ),
    "confirmDeleteCollectionBody": m0,
    "confirmDeleteItemsBody": m1,
    "confirmDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Удалить выбранное?",
    ),
    "copyUrlAction": MessageLookupByLibrary.simpleMessage("Копировать URL"),
    "deleteAction": MessageLookupByLibrary.simpleMessage("Удалить"),
    "demoAccessButton": MessageLookupByLibrary.simpleMessage("Демо-доступ"),
    "demoBadge": MessageLookupByLibrary.simpleMessage("Демо"),
    "demoPresetBoth": MessageLookupByLibrary.simpleMessage("YouTube + Chrome"),
    "demoPresetChromeOnly": MessageLookupByLibrary.simpleMessage(
      "Только Chrome",
    ),
    "demoPresetYouTubeOnly": MessageLookupByLibrary.simpleMessage(
      "Только YouTube",
    ),
    "demoSectionSubtitle": MessageLookupByLibrary.simpleMessage(
      "Проверьте сортировку, перетаскивание и режим Сохранить/Отменить на готовых данных",
    ),
    "demoSectionTitle": MessageLookupByLibrary.simpleMessage(
      "Демо-доступ без входа",
    ),
    "descriptionLabel": MessageLookupByLibrary.simpleMessage("Описание"),
    "detailedView": MessageLookupByLibrary.simpleMessage("Подробный вид"),
    "disabledStatus": MessageLookupByLibrary.simpleMessage("Отключён"),
    "dragToFolderTooltip": MessageLookupByLibrary.simpleMessage(
      "Перетащите в плейлист или папку",
    ),
    "editAction": MessageLookupByLibrary.simpleMessage("Изменить"),
    "editFolderTitle": MessageLookupByLibrary.simpleMessage(
      "Редактировать папку",
    ),
    "editPlaylistTitle": MessageLookupByLibrary.simpleMessage(
      "Редактировать плейлист",
    ),
    "emptyListSubtitle": MessageLookupByLibrary.simpleMessage(
      "Добавьте запись вручную, импортируйте или выберите другую коллекцию",
    ),
    "emptyListTitle": MessageLookupByLibrary.simpleMessage("Список пуст"),
    "expandAllFolders": MessageLookupByLibrary.simpleMessage(
      "Развернуть все папки",
    ),
    "expandFolder": MessageLookupByLibrary.simpleMessage("Развернуть папку"),
    "exportChromeJsonFile": MessageLookupByLibrary.simpleMessage(
      "Экспорт в Chrome Bookmarks JSON",
    ),
    "exportNetscapeHtmlFile": MessageLookupByLibrary.simpleMessage(
      "Экспорт в bookmarks.html",
    ),
    "exportYouTubeCsv": MessageLookupByLibrary.simpleMessage("Экспорт CSV"),
    "exportYouTubeJson": MessageLookupByLibrary.simpleMessage(
      "Экспорт JSON (бэкап)",
    ),
    "exportedSuccess": MessageLookupByLibrary.simpleMessage(
      "Файл успешно сохранён",
    ),
    "fetchYouTubeMeta": MessageLookupByLibrary.simpleMessage(
      "Заполнить с YouTube",
    ),
    "folders": MessageLookupByLibrary.simpleMessage("Папки"),
    "importAction": MessageLookupByLibrary.simpleMessage("Импорт / Экспорт"),
    "importChromeJsonFile": MessageLookupByLibrary.simpleMessage(
      "Выбрать файл Chrome Bookmarks (JSON)",
    ),
    "importChromeLocalHint": MessageLookupByLibrary.simpleMessage(
      "Локальные профили браузеров (как в импорте Firefox):",
    ),
    "importChromeProfile": MessageLookupByLibrary.simpleMessage(
      "Импорт из профиля Chrome / файла",
    ),
    "importChromeTitle": MessageLookupByLibrary.simpleMessage(
      "Профили и файлы Chrome",
    ),
    "importNetscapeHtmlFile": MessageLookupByLibrary.simpleMessage(
      "Импорт bookmarks.html (Netscape)",
    ),
    "importTakeoutCsv": MessageLookupByLibrary.simpleMessage(
      "Импорт Google Takeout CSV",
    ),
    "importUrlsAction": MessageLookupByLibrary.simpleMessage(
      "Импортировать ссылки",
    ),
    "importYouTubeJson": MessageLookupByLibrary.simpleMessage(
      "Импорт JSON (бэкап)",
    ),
    "importYouTubeTitle": MessageLookupByLibrary.simpleMessage(
      "Импорт YouTube",
    ),
    "importedSuccess": m2,
    "inactiveSubsBadgeDefault": MessageLookupByLibrary.simpleMessage("1 г.+"),
    "inactiveSubsCustomMonthsLabel": MessageLookupByLibrary.simpleMessage(
      "Срок (мес.)",
    ),
    "inactiveSubsDialogTitle": MessageLookupByLibrary.simpleMessage(
      "Неактивные подписки YouTube",
    ),
    "inactiveSubsDoneSnack": m3,
    "inactiveSubsLastUpload": m4,
    "inactiveSubsLoading": MessageLookupByLibrary.simpleMessage(
      "Загрузка списка подписок…",
    ),
    "inactiveSubsMinPeriodLabel": MessageLookupByLibrary.simpleMessage(
      "Нет новых видео минимум:",
    ),
    "inactiveSubsMonthsUnit": MessageLookupByLibrary.simpleMessage("мес."),
    "inactiveSubsNoUploads": MessageLookupByLibrary.simpleMessage(
      "Нет опубликованных видео",
    ),
    "inactiveSubsNoneFound": MessageLookupByLibrary.simpleMessage(
      "Все каналы выкладывали видео в выбранный период.",
    ),
    "inactiveSubsOpenChannelTooltip": MessageLookupByLibrary.simpleMessage(
      "Открыть канал в YouTube",
    ),
    "inactiveSubsPresetMonths": m5,
    "inactiveSubsPresetYears": m6,
    "inactiveSubsScanning": m7,
    "inactiveSubsSummary": m8,
    "inactiveSubsUnsubscribeButton": m9,
    "inactiveSubsUnsubscribing": m10,
    "languageEn": MessageLookupByLibrary.simpleMessage("English"),
    "languageLabel": MessageLookupByLibrary.simpleMessage("Язык"),
    "languageRu": MessageLookupByLibrary.simpleMessage("Русский"),
    "languageSystem": MessageLookupByLibrary.simpleMessage("Системный"),
    "linkedChromeProfile": m11,
    "loginCapabilitiesHint": MessageLookupByLibrary.simpleMessage(
      "После входа разделы YouTube и Chrome активируются автоматически — в зависимости от того, какие данные найдены у вашего Google-аккаунта.",
    ),
    "loginSubtitle": MessageLookupByLibrary.simpleMessage(
      "Единый менеджер плейлистов YouTube и закладок Chrome с нативной авторизацией Google",
    ),
    "manualOrderTip": MessageLookupByLibrary.simpleMessage(
      "Для перетаскивания элементов выберите конкретную коллекцию, режим «Ручной порядок» и очистите поиск.",
    ),
    "mergeDialogDeleteSources": MessageLookupByLibrary.simpleMessage(
      "Удалить исходные после объединения",
    ),
    "mergeDialogSourcesFolderLabel": MessageLookupByLibrary.simpleMessage(
      "Папки-источники (выберите 1 или более)",
    ),
    "mergeDialogSourcesPlaylistLabel": MessageLookupByLibrary.simpleMessage(
      "Плейлисты-источники (выберите 1 или более)",
    ),
    "mergeDialogSubmit": MessageLookupByLibrary.simpleMessage("Объединить"),
    "mergeDialogSummary": m12,
    "mergeDialogTargetFolderLabel": MessageLookupByLibrary.simpleMessage(
      "Целевая папка (куда объединить)",
    ),
    "mergeDialogTargetPlaylistLabel": MessageLookupByLibrary.simpleMessage(
      "Целевой плейлист (куда объединить)",
    ),
    "moveItemsTitle": m13,
    "moveToAction": MessageLookupByLibrary.simpleMessage("Переместить в..."),
    "navChrome": MessageLookupByLibrary.simpleMessage("Chrome"),
    "navSettings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "navYouTube": MessageLookupByLibrary.simpleMessage("YouTube"),
    "newFolderTitle": MessageLookupByLibrary.simpleMessage("Новая папка"),
    "newPlaylistTitle": MessageLookupByLibrary.simpleMessage("Новый плейлист"),
    "noLocalChromeProfiles": MessageLookupByLibrary.simpleMessage(
      "Локальные профили Chrome/Chromium/Edge/Brave на этом устройстве не обнаружены.",
    ),
    "notesLabel": MessageLookupByLibrary.simpleMessage("Заметки"),
    "oauthConfigMissing": MessageLookupByLibrary.simpleMessage(
      "Не заданы OAuth Client ID в .env (см. .env.example и README.md) или нативная конфигурация платформы.",
    ),
    "openAction": MessageLookupByLibrary.simpleMessage("Открыть"),
    "parentFolderLabel": MessageLookupByLibrary.simpleMessage(
      "Родительская папка",
    ),
    "pasteUrlsLabel": MessageLookupByLibrary.simpleMessage(
      "Вставить ссылки YouTube (по одной на строку или «Название | URL»)",
    ),
    "pendingChangesSummary": m14,
    "pendingChangesTitle": m15,
    "playlists": MessageLookupByLibrary.simpleMessage("Плейлисты"),
    "publishedPrefix": MessageLookupByLibrary.simpleMessage("Опубликовано"),
    "quickActionsAllClean": MessageLookupByLibrary.simpleMessage(
      "Всё в порядке",
    ),
    "quickActionsChoose": MessageLookupByLibrary.simpleMessage("Выбрать…"),
    "quickActionsDoneSnack": m16,
    "quickActionsIssuesFound": m17,
    "quickActionsRun": MessageLookupByLibrary.simpleMessage("Выполнить"),
    "quickActionsScan": MessageLookupByLibrary.simpleMessage("Проверить…"),
    "quickActionsScopeAll": MessageLookupByLibrary.simpleMessage(
      "Область: все элементы",
    ),
    "quickActionsScopeCollection": m18,
    "quickActionsSelect": MessageLookupByLibrary.simpleMessage("Выделить"),
    "quickActionsStagedNote": MessageLookupByLibrary.simpleMessage(
      "Все действия применяются к черновику — вы сможете сохранить или отменить их сверху.",
    ),
    "quickActionsTitle": MessageLookupByLibrary.simpleMessage(
      "Быстрые сценарии",
    ),
    "quickActionsToggleTooltip": MessageLookupByLibrary.simpleMessage(
      "Панель быстрых сценариев",
    ),
    "recheckAccount": MessageLookupByLibrary.simpleMessage("Проверить аккаунт"),
    "reloadConfirmBody": MessageLookupByLibrary.simpleMessage(
      "Есть несохранённые изменения. Обновление с источника перезапишет их.",
    ),
    "reloadConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Сбросить несохранённые правки?",
    ),
    "reloadFromSource": MessageLookupByLibrary.simpleMessage(
      "Обновить с источника",
    ),
    "reorderHandleTooltip": MessageLookupByLibrary.simpleMessage(
      "Изменить порядок",
    ),
    "rootLevel": MessageLookupByLibrary.simpleMessage("Корневой уровень"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "saveAndSync": MessageLookupByLibrary.simpleMessage(
      "Сохранить и синхронизировать",
    ),
    "searchFoldersHint": MessageLookupByLibrary.simpleMessage("Поиск папок..."),
    "searchHint": MessageLookupByLibrary.simpleMessage(
      "Поиск по названию, URL, каналу или тегам...",
    ),
    "searchPlaylistsHint": MessageLookupByLibrary.simpleMessage(
      "Поиск плейлистов...",
    ),
    "sectionDisabledDescChrome": MessageLookupByLibrary.simpleMessage(
      "Для этого Google-аккаунта не найдены закладки в локальной директории профилей Chrome. Вы можете проверить профили повторно или импортировать закладки из папки профиля / файла.",
    ),
    "sectionDisabledDescYouTube": MessageLookupByLibrary.simpleMessage(
      "У текущего Google-аккаунта не найден канал или плейлисты YouTube. Если вы создали канал, нажмите «Проверить аккаунт».",
    ),
    "sectionDisabledTitleChrome": MessageLookupByLibrary.simpleMessage(
      "Раздел Chrome отключён",
    ),
    "sectionDisabledTitleYouTube": MessageLookupByLibrary.simpleMessage(
      "Раздел YouTube отключён",
    ),
    "selectAll": MessageLookupByLibrary.simpleMessage("Выбрать все"),
    "selectedCount": m19,
    "signInWithGoogle": MessageLookupByLibrary.simpleMessage(
      "Войти через Google",
    ),
    "signOut": MessageLookupByLibrary.simpleMessage("Выйти"),
    "signingInProgress": MessageLookupByLibrary.simpleMessage(
      "Выполняется вход и проверка аккаунта...",
    ),
    "sortDateAddedAsc": MessageLookupByLibrary.simpleMessage("Сначала старые"),
    "sortDateAddedDesc": MessageLookupByLibrary.simpleMessage("Сначала новые"),
    "sortDateUpdatedDesc": MessageLookupByLibrary.simpleMessage(
      "Недавно обновлённые",
    ),
    "sortManual": MessageLookupByLibrary.simpleMessage("Ручной порядок"),
    "sortSourceAsc": MessageLookupByLibrary.simpleMessage("По каналу / домену"),
    "sortTitleAsc": MessageLookupByLibrary.simpleMessage("По названию (А–Я)"),
    "sortTitleDesc": MessageLookupByLibrary.simpleMessage("По названию (Я–А)"),
    "statsCollections": m20,
    "statsDateSpan": m21,
    "statsFiltered": m22,
    "statsItems": m23,
    "subtitleChannelLabel": MessageLookupByLibrary.simpleMessage("Канал"),
    "subtitleDomainLabel": MessageLookupByLibrary.simpleMessage(
      "Домен / Источник",
    ),
    "switchYouTubeAccount": MessageLookupByLibrary.simpleMessage(
      "Выбрать другой аккаунт / канал YouTube",
    ),
    "syncFailedError": m24,
    "tagsLabel": MessageLookupByLibrary.simpleMessage("Теги (через запятую)"),
    "targetCollectionLabel": MessageLookupByLibrary.simpleMessage(
      "Целевая коллекция",
    ),
    "themeDark": MessageLookupByLibrary.simpleMessage("Тёмная"),
    "themeLabel": MessageLookupByLibrary.simpleMessage("Тема"),
    "themeLight": MessageLookupByLibrary.simpleMessage("Светлая"),
    "themeSystem": MessageLookupByLibrary.simpleMessage("Системная"),
    "titleLabel": MessageLookupByLibrary.simpleMessage("Название"),
    "updatedPrefix": MessageLookupByLibrary.simpleMessage("Обновлено"),
    "urlCopied": MessageLookupByLibrary.simpleMessage("Ссылка скопирована"),
    "urlLabel": MessageLookupByLibrary.simpleMessage("URL"),
    "validationInvalidUrl": MessageLookupByLibrary.simpleMessage(
      "Введите корректный URL (http/https)",
    ),
    "validationRequired": MessageLookupByLibrary.simpleMessage(
      "Обязательное поле",
    ),
    "watchLaterApiLimitedBadge": MessageLookupByLibrary.simpleMessage("API"),
    "watchLaterImportTakeout": MessageLookupByLibrary.simpleMessage(
      "Импорт из Google Takeout (CSV)",
    ),
    "watchLaterOpenYouTube": MessageLookupByLibrary.simpleMessage(
      "Открыть Watch Later в YouTube",
    ),
    "watchLaterReadPolicy": MessageLookupByLibrary.simpleMessage(
      "Подробнее в документации Google API",
    ),
    "watchLaterTitle": MessageLookupByLibrary.simpleMessage("Смотреть позже"),
    "watchLaterUnavailableBody": MessageLookupByLibrary.simpleMessage(
      "По политике Google с 2016 года официальный YouTube Data API v3 закрыл сторонним приложениям доступ к системному плейлисту Watch Later (WL). Вы можете открыть его напрямую на YouTube или загрузить копию через Google Takeout CSV.",
    ),
    "watchLaterUnavailableTitle": MessageLookupByLibrary.simpleMessage(
      "«Смотреть позже» ограничено политикой Google",
    ),
    "youtubeChannelLabel": m25,
    "youtubeMultiAccountHint": MessageLookupByLibrary.simpleMessage(
      "Если у вас несколько каналов YouTube (или Brand Account), нажмите «Выбрать другой аккаунт / канал YouTube» и выберите нужный канал на экране Google.",
    ),
  };
}
