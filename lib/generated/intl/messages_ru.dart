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

  static String m0(detail) => "Обновление: ${detail}";

  static String m1(count) => "Обновлено из источника (изменений: ${count})";

  static String m2(title) =>
      "Коллекция «${title}» и все вложенные элементы будут удалены из рабочей копии (до нажатия «Сохранить и синхронизировать» удаление можно отменить).";

  static String m3(count) => "Удалить записей (${count}) из рабочей копии?";

  static String m4(count) => "Связей: ${count}";

  static String m5(count) => "Найдено: ${count}";

  static String m6(nodes, edges) => "${nodes} узлов • ${edges} связей";

  static String m7(shown, total) => "Показано ${shown} из ${total}";

  static String m8(collections, items) =>
      "Загружено в рабочую копию: ${collections} колл., ${items} зап.";

  static String m9(count) => "Отписка выполнена для каналов: ${count}";

  static String m10(date) => "Последнее видео: ${date}";

  static String m11(months) => "${months} мес.";

  static String m12(years) => "${years} г.";

  static String m13(checked, total) =>
      "Проверка каналов: ${checked} из ${total}…";

  static String m14(inactive, total) => "Неактивных: ${inactive} из ${total}";

  static String m15(count) => "Отписаться (${count})";

  static String m16(done, total) => "Отписка: ${done} из ${total}…";

  static String m17(title) => "Неверная ссылка на видео YouTube «${title}».";

  static String m18(profile) => "Профиль Chrome: ${profile}";

  static String m19(count, target) =>
      "Будет объединено источников: ${count} → «${target}» (дубликаты будут пропущены)";

  static String m20(count) => "Переместить (${count})";

  static String m21(added, updated, moved, reordered, deleted) =>
      "+${added} доб., ~${updated} изм., ⇄${moved} перем., ↕${reordered} сорт., −${deleted} удал.";

  static String m22(count) => "Несохранённые изменения: ${count}";

  static String m23(count) =>
      "Применено к черновику (${count}). Нажмите «Сохранить и синхронизировать» или «Отменить».";

  static String m24(count) => "Найдено объектов: ${count}";

  static String m25(name) => "Область: ${name}";

  static String m26(count) => "Выбрано: ${count}";

  static String m27(profile, count) =>
      "Профиль: ${profile} • ${count} закладок";

  static String m28(profile) => "Профиль: ${profile}";

  static String m29(title, current, total, videos) =>
      "Плейлист «${title}» (${current} из ${total}) • ${videos} видео";

  static String m30(title, current, total) =>
      "Плейлист «${title}» (${current} из ${total})";

  static String m31(title, loaded, totalVideos, playlists) =>
      "«${title}» • ${loaded} из ${totalVideos} видео (${playlists} пл.)";

  static String m32(count) => "Коллекций: ${count}";

  static String m33(from, to) => "Даты: ${from} — ${to}";

  static String m34(visible, total) => "Показано: ${visible} из ${total}";

  static String m35(count) => "Записей: ${count}";

  static String m36(error) => "Ошибка синхронизации: ${error}";

  static String m37(channel) => "Канал YouTube: ${channel}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accountSectionTitle": MessageLookupByLibrary.simpleMessage(
      "Аккаунт Google",
    ),
    "actionCleanUrlsDesc": MessageLookupByLibrary.simpleMessage(
      "Удаляет utm_*, fbclid, gclid, si, ref и другие метки.",
    ),
    "actionCleanUrlsTitle": MessageLookupByLibrary.simpleMessage(
      "Очистить ссылки от трекинг-меток",
    ),
    "actionDuplicateBookmarksDesc": MessageLookupByLibrary.simpleMessage(
      "В режиме «Все» ищет повторы и в разных папках. Сохраняет первую ссылку по порядку.",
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
      "Подписки всего аккаунта. После подтверждения отписка сразу применяется в YouTube.",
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
    "actionSimplifyVideosDesc": MessageLookupByLibrary.simpleMessage(
      "Оставляет только ID видео. Время начала и привязка к плейлисту будут удалены из ссылок.",
    ),
    "actionSimplifyVideosTitle": MessageLookupByLibrary.simpleMessage(
      "Упростить ссылки на видео",
    ),
    "actionSortByChannelDesc": MessageLookupByLibrary.simpleMessage(
      "Сортирует видео внутри плейлистов по каналу (А–Я) и дате и закрепляет ручной порядок.",
    ),
    "actionSortByChannelTitle": MessageLookupByLibrary.simpleMessage(
      "Сортировать по каналу",
    ),
    "actionSortByDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Группирует закладки в папках по сайту и названию и закрепляет ручной порядок.",
    ),
    "actionSortByDomainTitle": MessageLookupByLibrary.simpleMessage(
      "Сортировать по домену",
    ),
    "actionUnavailableVideosDesc": MessageLookupByLibrary.simpleMessage(
      "Находит Deleted video, Private video и недоступные ролики в выбранной области.",
    ),
    "actionUnavailableVideosTitle": MessageLookupByLibrary.simpleMessage(
      "Удалить недоступные видео",
    ),
    "actionUpgradeHttpsDesc": MessageLookupByLibrary.simpleMessage(
      "Меняет только протокол. Поддержка HTTPS на сайте не проверяется.",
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
    "bgSyncApplyFresh": MessageLookupByLibrary.simpleMessage("Применить"),
    "bgSyncDismiss": MessageLookupByLibrary.simpleMessage("Скрыть"),
    "bgSyncFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось обновить в фоне (показан кэш)",
    ),
    "bgSyncPendingConflict": MessageLookupByLibrary.simpleMessage(
      "Есть свежие данные (несохранённые правки сохранены)",
    ),
    "bgSyncRefreshing": MessageLookupByLibrary.simpleMessage(
      "Обновление закладок в фоне…",
    ),
    "bgSyncRefreshingDetail": m0,
    "bgSyncRetry": MessageLookupByLibrary.simpleMessage("Повторить"),
    "bgSyncUpToDate": MessageLookupByLibrary.simpleMessage(
      "Актуально (проверено с кэшем)",
    ),
    "bgSyncUpdated": m1,
    "cancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "cancelChanges": MessageLookupByLibrary.simpleMessage("Отменить"),
    "changesReverted": MessageLookupByLibrary.simpleMessage(
      "Изменения отменены, восстановлено исходное состояние",
    ),
    "changesSavedChromeRestartHint": MessageLookupByLibrary.simpleMessage(
      "Изменения сохранены в файл профиля Chrome. Перезапустите Chrome, чтобы он подхватил обновления.",
    ),
    "changesSavedSuccess": MessageLookupByLibrary.simpleMessage(
      "Изменения сохранены и синхронизированы",
    ),
    "chooseChromeFolderAction": MessageLookupByLibrary.simpleMessage(
      "Выбрать папку / файл Chrome",
    ),
    "chromeAccessDeniedShort": MessageLookupByLibrary.simpleMessage(
      "macOS заблокировала чтение папки профилей Chrome.",
    ),
    "chromeFileChanged": MessageLookupByLibrary.simpleMessage(
      "Файл закладок Chrome изменился. Перед сохранением заново загрузите профиль.",
    ),
    "chromeMacPermissionHint": MessageLookupByLibrary.simpleMessage(
      "macOS ограничивает доступ к данным профиля Chrome. Разрешите доступ только к папке Chrome в разделе «Файлы и папки», либо выдайте приложению «Полный доступ к диску» (добавьте приложение через «+» или перетащите из Finder и перезапустите его). Также можно выбрать папку или файл профиля вручную.",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Очистить поиск"),
    "clearSelection": MessageLookupByLibrary.simpleMessage("Сбросить выбор"),
    "collapseAllFolders": MessageLookupByLibrary.simpleMessage(
      "Свернуть все папки",
    ),
    "collapseFolder": MessageLookupByLibrary.simpleMessage("Свернуть папку"),
    "collectionLabel": MessageLookupByLibrary.simpleMessage("Коллекция"),
    "collectionSortCreatedAsc": MessageLookupByLibrary.simpleMessage(
      "Дата создания (сначала старые)",
    ),
    "collectionSortCreatedDesc": MessageLookupByLibrary.simpleMessage(
      "Дата создания (сначала новые)",
    ),
    "collectionSortItemCountAsc": MessageLookupByLibrary.simpleMessage(
      "Меньше элементов",
    ),
    "collectionSortItemCountDesc": MessageLookupByLibrary.simpleMessage(
      "Больше элементов",
    ),
    "collectionSortLatestItemAsc": MessageLookupByLibrary.simpleMessage(
      "Последняя добавленная запись (сначала старые)",
    ),
    "collectionSortLatestItemDesc": MessageLookupByLibrary.simpleMessage(
      "Последняя добавленная запись (сначала новые)",
    ),
    "collectionSortLatestPublishedDesc": MessageLookupByLibrary.simpleMessage(
      "Дата публикации последнего видео",
    ),
    "collectionSortLockManual": MessageLookupByLibrary.simpleMessage(
      "Закрепить как ручной порядок",
    ),
    "collectionSortManual": MessageLookupByLibrary.simpleMessage(
      "Ручной порядок",
    ),
    "collectionSortResetManual": MessageLookupByLibrary.simpleMessage(
      "Сбросить в ручной порядок",
    ),
    "collectionSortTitleAsc": MessageLookupByLibrary.simpleMessage(
      "Название: А → Я",
    ),
    "collectionSortTitleDesc": MessageLookupByLibrary.simpleMessage(
      "Название: Я → А",
    ),
    "collectionSortTooltip": MessageLookupByLibrary.simpleMessage(
      "Сортировка списка",
    ),
    "compactView": MessageLookupByLibrary.simpleMessage("Компактный вид"),
    "compactViewSetting": MessageLookupByLibrary.simpleMessage(
      "Компактный режим списков",
    ),
    "confirmDeleteCollectionBody": m2,
    "confirmDeleteItemsBody": m3,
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
    "excludeLikedFromAllTooltip": MessageLookupByLibrary.simpleMessage(
      "Исключить «Понравившиеся» из «Все элементы»",
    ),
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
    "graphAutoRotate3d": MessageLookupByLibrary.simpleMessage(
      "Автовращение 3D",
    ),
    "graphConnectionsCount": m4,
    "graphEmptySubtitle": MessageLookupByLibrary.simpleMessage(
      "Подключите YouTube или импортируйте закладки Chrome, чтобы увидеть дерево связей.",
    ),
    "graphEmptyTitle": MessageLookupByLibrary.simpleMessage("Граф пока пуст"),
    "graphFilterAll": MessageLookupByLibrary.simpleMessage("Все"),
    "graphLegendCollection": MessageLookupByLibrary.simpleMessage(
      "Папка / плейлист",
    ),
    "graphLegendCrossLink": MessageLookupByLibrary.simpleMessage("Связь"),
    "graphLegendItem": MessageLookupByLibrary.simpleMessage("Элемент"),
    "graphLegendRoot": MessageLookupByLibrary.simpleMessage("Закладки"),
    "graphMatchesCount": m5,
    "graphMode2d": MessageLookupByLibrary.simpleMessage("2D схема"),
    "graphMode2dShort": MessageLookupByLibrary.simpleMessage("2D"),
    "graphMode3d": MessageLookupByLibrary.simpleMessage("3D граф"),
    "graphMode3dShort": MessageLookupByLibrary.simpleMessage("3D"),
    "graphNodeLimit": MessageLookupByLibrary.simpleMessage("Лимит узлов"),
    "graphOpenInSection": MessageLookupByLibrary.simpleMessage(
      "Открыть в списке",
    ),
    "graphOpenLink": MessageLookupByLibrary.simpleMessage("Открыть ссылку"),
    "graphRelayout": MessageLookupByLibrary.simpleMessage(
      "Пересчитать раскладку",
    ),
    "graphResetView": MessageLookupByLibrary.simpleMessage("Сбросить камеру"),
    "graphSearchHint": MessageLookupByLibrary.simpleMessage(
      "Поиск по закладкам и папкам",
    ),
    "graphSettingsTitle": MessageLookupByLibrary.simpleMessage(
      "Настройки графа",
    ),
    "graphShowItems": MessageLookupByLibrary.simpleMessage(
      "Показывать закладки и видео",
    ),
    "graphShowLabels": MessageLookupByLibrary.simpleMessage("Подписи узлов"),
    "graphShowRelations": MessageLookupByLibrary.simpleMessage(
      "Связи (каналы, домены, теги, дубли)",
    ),
    "graphStatsSummary": m6,
    "graphTruncatedHint": m7,
    "graphZoomIn": MessageLookupByLibrary.simpleMessage("Приблизить"),
    "graphZoomOut": MessageLookupByLibrary.simpleMessage("Отдалить"),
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
    "importedSuccess": m8,
    "inactiveSubsBadgeDefault": MessageLookupByLibrary.simpleMessage("1 г.+"),
    "inactiveSubsCustomMonthsLabel": MessageLookupByLibrary.simpleMessage(
      "Срок (мес.)",
    ),
    "inactiveSubsDialogTitle": MessageLookupByLibrary.simpleMessage(
      "Неактивные подписки YouTube",
    ),
    "inactiveSubsDoneSnack": m9,
    "inactiveSubsImmediate": MessageLookupByLibrary.simpleMessage(
      "Отписка сразу применяется в YouTube. Отмена изменений в приложении не вернёт подписки.",
    ),
    "inactiveSubsLastUpload": m10,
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
      "Неактивных каналов среди проверенных не найдено.",
    ),
    "inactiveSubsOpenChannelTooltip": MessageLookupByLibrary.simpleMessage(
      "Открыть канал в YouTube",
    ),
    "inactiveSubsPresetMonths": m11,
    "inactiveSubsPresetYears": m12,
    "inactiveSubsScanning": m13,
    "inactiveSubsSummary": m14,
    "inactiveSubsUnsubscribeButton": m15,
    "inactiveSubsUnsubscribing": m16,
    "includeLikedInAllLabel": MessageLookupByLibrary.simpleMessage(
      "Включая «Понравившиеся»",
    ),
    "includeLikedInAllTooltip": MessageLookupByLibrary.simpleMessage(
      "Включить «Понравившиеся» в «Все элементы»",
    ),
    "invalidYouTubeVideo": m17,
    "languageEn": MessageLookupByLibrary.simpleMessage("English"),
    "languageLabel": MessageLookupByLibrary.simpleMessage("Язык"),
    "languageRu": MessageLookupByLibrary.simpleMessage("Русский"),
    "languageSystem": MessageLookupByLibrary.simpleMessage("Системный"),
    "linkedChromeProfile": m18,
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
    "mergeDialogSummary": m19,
    "mergeDialogTargetFolderLabel": MessageLookupByLibrary.simpleMessage(
      "Целевая папка (куда объединить)",
    ),
    "mergeDialogTargetPlaylistLabel": MessageLookupByLibrary.simpleMessage(
      "Целевой плейлист (куда объединить)",
    ),
    "moveItemsTitle": m20,
    "moveToAction": MessageLookupByLibrary.simpleMessage("Переместить в..."),
    "navChrome": MessageLookupByLibrary.simpleMessage("Chrome"),
    "navGraph": MessageLookupByLibrary.simpleMessage("Граф"),
    "navSettings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "navYouTube": MessageLookupByLibrary.simpleMessage("YouTube"),
    "newFolderTitle": MessageLookupByLibrary.simpleMessage("Новая папка"),
    "newPlaylistTitle": MessageLookupByLibrary.simpleMessage("Новый плейлист"),
    "noLocalChromeProfiles": MessageLookupByLibrary.simpleMessage(
      "Локальные профили Chrome/Chromium/Edge/Brave на этом устройстве не обнаружены.",
    ),
    "noProfilesInSelectedFolder": MessageLookupByLibrary.simpleMessage(
      "В выбранной папке не найден файл закладок Chrome (Bookmarks).",
    ),
    "notesLabel": MessageLookupByLibrary.simpleMessage("Заметки"),
    "oauthConfigMissing": MessageLookupByLibrary.simpleMessage(
      "Не заданы OAuth Client ID в .env (см. .env.example и README.md) или нативная конфигурация платформы.",
    ),
    "openAction": MessageLookupByLibrary.simpleMessage("Открыть"),
    "openMacFilesAndFoldersSettings": MessageLookupByLibrary.simpleMessage(
      "Файлы и папки (Chrome)",
    ),
    "openMacFullDiskAccessSettings": MessageLookupByLibrary.simpleMessage(
      "Полный доступ к диску",
    ),
    "openSystemSettings": MessageLookupByLibrary.simpleMessage(
      "Открыть системные настройки",
    ),
    "parentFolderLabel": MessageLookupByLibrary.simpleMessage(
      "Родительская папка",
    ),
    "pasteUrlsLabel": MessageLookupByLibrary.simpleMessage(
      "Вставить ссылки YouTube (по одной на строку или «Название | URL»)",
    ),
    "pendingChangesSummary": m21,
    "pendingChangesTitle": m22,
    "playlists": MessageLookupByLibrary.simpleMessage("Плейлисты"),
    "publishedPrefix": MessageLookupByLibrary.simpleMessage("Опубликовано"),
    "quickActionsAllClean": MessageLookupByLibrary.simpleMessage(
      "Всё в порядке",
    ),
    "quickActionsChoose": MessageLookupByLibrary.simpleMessage("Выбрать…"),
    "quickActionsDoneSnack": m23,
    "quickActionsIssuesFound": m24,
    "quickActionsRun": MessageLookupByLibrary.simpleMessage("Выполнить"),
    "quickActionsScan": MessageLookupByLibrary.simpleMessage("Проверить…"),
    "quickActionsScopeAll": MessageLookupByLibrary.simpleMessage(
      "Область: все элементы",
    ),
    "quickActionsScopeCollection": m25,
    "quickActionsSelect": MessageLookupByLibrary.simpleMessage("Выделить"),
    "quickActionsStagedNote": MessageLookupByLibrary.simpleMessage(
      "Изменения закладок и плейлистов можно проверить и отменить до сохранения.",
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
    "rescanProfilesAction": MessageLookupByLibrary.simpleMessage(
      "Повторить поиск",
    ),
    "revealAppInFinder": MessageLookupByLibrary.simpleMessage(
      "Показать приложение в Finder",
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
    "selectedCount": m26,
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
    "startupImportedChromeCount": m27,
    "startupImportingChromeProfile": m28,
    "startupImportingPlaylist": m29,
    "startupImportingPlaylistStart": m30,
    "startupImportingVideos": m31,
    "startupLoadingChrome": MessageLookupByLibrary.simpleMessage(
      "Чтение закладок Chrome…",
    ),
    "startupLoadingYouTube": MessageLookupByLibrary.simpleMessage(
      "Загрузка плейлистов YouTube…",
    ),
    "startupRestoringSession": MessageLookupByLibrary.simpleMessage(
      "Восстановление сессии…",
    ),
    "statsCollections": m32,
    "statsDateSpan": m33,
    "statsFiltered": m34,
    "statsItems": m35,
    "subtitleChannelLabel": MessageLookupByLibrary.simpleMessage("Канал"),
    "subtitleDomainLabel": MessageLookupByLibrary.simpleMessage(
      "Домен / Источник",
    ),
    "switchYouTubeAccount": MessageLookupByLibrary.simpleMessage(
      "Выбрать другой аккаунт / канал YouTube",
    ),
    "syncFailedError": m36,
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
    "youtubeChannelLabel": m37,
    "youtubeMissingId": MessageLookupByLibrary.simpleMessage(
      "Нет идентификатора YouTube. Обновите раздел из источника перед повторной попыткой.",
    ),
    "youtubeMultiAccountHint": MessageLookupByLibrary.simpleMessage(
      "Если у вас несколько каналов YouTube (или Brand Account), нажмите «Выбрать другой аккаунт / канал YouTube» и выберите нужный канал на экране Google.",
    ),
    "youtubePartialSync": MessageLookupByLibrary.simpleMessage(
      "Часть изменений уже сохранена в YouTube. Отмена затронет только оставшийся черновик.",
    ),
    "youtubeWriteUnknown": MessageLookupByLibrary.simpleMessage(
      "YouTube не подтвердил запись. Обновите раздел из источника и проверьте результат перед дальнейшими изменениями. При обновлении несохранённые правки будут потеряны.",
    ),
  };
}
