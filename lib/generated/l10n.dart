// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Менеджер закладок`
  String get appTitle {
    return Intl.message(
      'Менеджер закладок',
      name: 'appTitle',
      desc: '',
      args: [],
    );
  }

  /// `YouTube`
  String get navYouTube {
    return Intl.message('YouTube', name: 'navYouTube', desc: '', args: []);
  }

  /// `Chrome`
  String get navChrome {
    return Intl.message('Chrome', name: 'navChrome', desc: '', args: []);
  }

  /// `Настройки`
  String get navSettings {
    return Intl.message('Настройки', name: 'navSettings', desc: '', args: []);
  }

  /// `Единый менеджер плейлистов YouTube и закладок Chrome с нативной авторизацией Google`
  String get loginSubtitle {
    return Intl.message(
      'Единый менеджер плейлистов YouTube и закладок Chrome с нативной авторизацией Google',
      name: 'loginSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `После входа разделы YouTube и Chrome активируются автоматически — в зависимости от того, какие данные найдены у вашего Google-аккаунта.`
  String get loginCapabilitiesHint {
    return Intl.message(
      'После входа разделы YouTube и Chrome активируются автоматически — в зависимости от того, какие данные найдены у вашего Google-аккаунта.',
      name: 'loginCapabilitiesHint',
      desc: '',
      args: [],
    );
  }

  /// `Войти через Google`
  String get signInWithGoogle {
    return Intl.message(
      'Войти через Google',
      name: 'signInWithGoogle',
      desc: '',
      args: [],
    );
  }

  /// `Выполняется вход и проверка аккаунта...`
  String get signingInProgress {
    return Intl.message(
      'Выполняется вход и проверка аккаунта...',
      name: 'signingInProgress',
      desc: '',
      args: [],
    );
  }

  /// `Демо-доступ без входа`
  String get demoSectionTitle {
    return Intl.message(
      'Демо-доступ без входа',
      name: 'demoSectionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Проверьте сортировку, перетаскивание и режим Сохранить/Отменить на готовых данных`
  String get demoSectionSubtitle {
    return Intl.message(
      'Проверьте сортировку, перетаскивание и режим Сохранить/Отменить на готовых данных',
      name: 'demoSectionSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Демо-доступ`
  String get demoAccessButton {
    return Intl.message(
      'Демо-доступ',
      name: 'demoAccessButton',
      desc: '',
      args: [],
    );
  }

  /// `YouTube + Chrome`
  String get demoPresetBoth {
    return Intl.message(
      'YouTube + Chrome',
      name: 'demoPresetBoth',
      desc: '',
      args: [],
    );
  }

  /// `Только YouTube`
  String get demoPresetYouTubeOnly {
    return Intl.message(
      'Только YouTube',
      name: 'demoPresetYouTubeOnly',
      desc: '',
      args: [],
    );
  }

  /// `Только Chrome`
  String get demoPresetChromeOnly {
    return Intl.message(
      'Только Chrome',
      name: 'demoPresetChromeOnly',
      desc: '',
      args: [],
    );
  }

  /// `Демо`
  String get demoBadge {
    return Intl.message('Демо', name: 'demoBadge', desc: '', args: []);
  }

  /// `Не заданы OAuth Client ID в .env (см. .env.example и README.md) или нативная конфигурация платформы.`
  String get oauthConfigMissing {
    return Intl.message(
      'Не заданы OAuth Client ID в .env (см. .env.example и README.md) или нативная конфигурация платформы.',
      name: 'oauthConfigMissing',
      desc: '',
      args: [],
    );
  }

  /// `Раздел YouTube отключён`
  String get sectionDisabledTitleYouTube {
    return Intl.message(
      'Раздел YouTube отключён',
      name: 'sectionDisabledTitleYouTube',
      desc: '',
      args: [],
    );
  }

  /// `У текущего Google-аккаунта не найден канал или плейлисты YouTube. Если вы создали канал, нажмите «Проверить аккаунт».`
  String get sectionDisabledDescYouTube {
    return Intl.message(
      'У текущего Google-аккаунта не найден канал или плейлисты YouTube. Если вы создали канал, нажмите «Проверить аккаунт».',
      name: 'sectionDisabledDescYouTube',
      desc: '',
      args: [],
    );
  }

  /// `Раздел Chrome отключён`
  String get sectionDisabledTitleChrome {
    return Intl.message(
      'Раздел Chrome отключён',
      name: 'sectionDisabledTitleChrome',
      desc: '',
      args: [],
    );
  }

  /// `Для этого Google-аккаунта не найдены закладки в локальной директории профилей Chrome. Вы можете проверить профили повторно или импортировать закладки из папки профиля / файла.`
  String get sectionDisabledDescChrome {
    return Intl.message(
      'Для этого Google-аккаунта не найдены закладки в локальной директории профилей Chrome. Вы можете проверить профили повторно или импортировать закладки из папки профиля / файла.',
      name: 'sectionDisabledDescChrome',
      desc: '',
      args: [],
    );
  }

  /// `Проверить аккаунт`
  String get recheckAccount {
    return Intl.message(
      'Проверить аккаунт',
      name: 'recheckAccount',
      desc: '',
      args: [],
    );
  }

  /// `Импорт из профиля Chrome / файла`
  String get importChromeProfile {
    return Intl.message(
      'Импорт из профиля Chrome / файла',
      name: 'importChromeProfile',
      desc: '',
      args: [],
    );
  }

  /// `Активен`
  String get activeStatus {
    return Intl.message('Активен', name: 'activeStatus', desc: '', args: []);
  }

  /// `Отключён`
  String get disabledStatus {
    return Intl.message('Отключён', name: 'disabledStatus', desc: '', args: []);
  }

  /// `Все элементы`
  String get allCollections {
    return Intl.message(
      'Все элементы',
      name: 'allCollections',
      desc: '',
      args: [],
    );
  }

  /// `Плейлисты`
  String get playlists {
    return Intl.message('Плейлисты', name: 'playlists', desc: '', args: []);
  }

  /// `Папки`
  String get folders {
    return Intl.message('Папки', name: 'folders', desc: '', args: []);
  }

  /// `Поиск по названию, URL, каналу или тегам...`
  String get searchHint {
    return Intl.message(
      'Поиск по названию, URL, каналу или тегам...',
      name: 'searchHint',
      desc: '',
      args: [],
    );
  }

  /// `Поиск плейлистов...`
  String get searchPlaylistsHint {
    return Intl.message(
      'Поиск плейлистов...',
      name: 'searchPlaylistsHint',
      desc: '',
      args: [],
    );
  }

  /// `Поиск папок...`
  String get searchFoldersHint {
    return Intl.message(
      'Поиск папок...',
      name: 'searchFoldersHint',
      desc: '',
      args: [],
    );
  }

  /// `Очистить поиск`
  String get clearSearch {
    return Intl.message(
      'Очистить поиск',
      name: 'clearSearch',
      desc: '',
      args: [],
    );
  }

  /// `Ручной порядок`
  String get sortManual {
    return Intl.message(
      'Ручной порядок',
      name: 'sortManual',
      desc: '',
      args: [],
    );
  }

  /// `Сначала новые`
  String get sortDateAddedDesc {
    return Intl.message(
      'Сначала новые',
      name: 'sortDateAddedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Сначала старые`
  String get sortDateAddedAsc {
    return Intl.message(
      'Сначала старые',
      name: 'sortDateAddedAsc',
      desc: '',
      args: [],
    );
  }

  /// `Недавно обновлённые`
  String get sortDateUpdatedDesc {
    return Intl.message(
      'Недавно обновлённые',
      name: 'sortDateUpdatedDesc',
      desc: '',
      args: [],
    );
  }

  /// `По названию (А–Я)`
  String get sortTitleAsc {
    return Intl.message(
      'По названию (А–Я)',
      name: 'sortTitleAsc',
      desc: '',
      args: [],
    );
  }

  /// `По названию (Я–А)`
  String get sortTitleDesc {
    return Intl.message(
      'По названию (Я–А)',
      name: 'sortTitleDesc',
      desc: '',
      args: [],
    );
  }

  /// `По каналу / домену`
  String get sortSourceAsc {
    return Intl.message(
      'По каналу / домену',
      name: 'sortSourceAsc',
      desc: '',
      args: [],
    );
  }

  /// `Закрепить текущий порядок`
  String get applySortAsManual {
    return Intl.message(
      'Закрепить текущий порядок',
      name: 'applySortAsManual',
      desc: '',
      args: [],
    );
  }

  /// `Компактный вид`
  String get compactView {
    return Intl.message(
      'Компактный вид',
      name: 'compactView',
      desc: '',
      args: [],
    );
  }

  /// `Подробный вид`
  String get detailedView {
    return Intl.message(
      'Подробный вид',
      name: 'detailedView',
      desc: '',
      args: [],
    );
  }

  /// `Обновить с источника`
  String get reloadFromSource {
    return Intl.message(
      'Обновить с источника',
      name: 'reloadFromSource',
      desc: '',
      args: [],
    );
  }

  /// `Сбросить несохранённые правки?`
  String get reloadConfirmTitle {
    return Intl.message(
      'Сбросить несохранённые правки?',
      name: 'reloadConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Есть несохранённые изменения. Обновление с источника перезапишет их.`
  String get reloadConfirmBody {
    return Intl.message(
      'Есть несохранённые изменения. Обновление с источника перезапишет их.',
      name: 'reloadConfirmBody',
      desc: '',
      args: [],
    );
  }

  /// `Импорт / Экспорт`
  String get importAction {
    return Intl.message(
      'Импорт / Экспорт',
      name: 'importAction',
      desc: '',
      args: [],
    );
  }

  /// `Создать`
  String get addCollection {
    return Intl.message('Создать', name: 'addCollection', desc: '', args: []);
  }

  /// `Добавить`
  String get addBookmark {
    return Intl.message('Добавить', name: 'addBookmark', desc: '', args: []);
  }

  /// `Изменить`
  String get editAction {
    return Intl.message('Изменить', name: 'editAction', desc: '', args: []);
  }

  /// `Удалить`
  String get deleteAction {
    return Intl.message('Удалить', name: 'deleteAction', desc: '', args: []);
  }

  /// `Открыть`
  String get openAction {
    return Intl.message('Открыть', name: 'openAction', desc: '', args: []);
  }

  /// `Копировать URL`
  String get copyUrlAction {
    return Intl.message(
      'Копировать URL',
      name: 'copyUrlAction',
      desc: '',
      args: [],
    );
  }

  /// `Переместить в...`
  String get moveToAction {
    return Intl.message(
      'Переместить в...',
      name: 'moveToAction',
      desc: '',
      args: [],
    );
  }

  /// `Перетащите в плейлист или папку`
  String get dragToFolderTooltip {
    return Intl.message(
      'Перетащите в плейлист или папку',
      name: 'dragToFolderTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Изменить порядок`
  String get reorderHandleTooltip {
    return Intl.message(
      'Изменить порядок',
      name: 'reorderHandleTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Выбрать все`
  String get selectAll {
    return Intl.message('Выбрать все', name: 'selectAll', desc: '', args: []);
  }

  /// `Сбросить выбор`
  String get clearSelection {
    return Intl.message(
      'Сбросить выбор',
      name: 'clearSelection',
      desc: '',
      args: [],
    );
  }

  /// `Выбрано: {count}`
  String selectedCount(int count) {
    return Intl.message(
      'Выбрано: $count',
      name: 'selectedCount',
      desc: '',
      args: [count],
    );
  }

  /// `Коллекций: {count}`
  String statsCollections(int count) {
    return Intl.message(
      'Коллекций: $count',
      name: 'statsCollections',
      desc: '',
      args: [count],
    );
  }

  /// `Записей: {count}`
  String statsItems(int count) {
    return Intl.message(
      'Записей: $count',
      name: 'statsItems',
      desc: '',
      args: [count],
    );
  }

  /// `Показано: {visible} из {total}`
  String statsFiltered(int visible, int total) {
    return Intl.message(
      'Показано: $visible из $total',
      name: 'statsFiltered',
      desc: '',
      args: [visible, total],
    );
  }

  /// `Даты: {from} — {to}`
  String statsDateSpan(String from, String to) {
    return Intl.message(
      'Даты: $from — $to',
      name: 'statsDateSpan',
      desc: '',
      args: [from, to],
    );
  }

  /// `Несохранённые изменения: {count}`
  String pendingChangesTitle(int count) {
    return Intl.message(
      'Несохранённые изменения: $count',
      name: 'pendingChangesTitle',
      desc: '',
      args: [count],
    );
  }

  /// `+{added} доб., ~{updated} изм., ⇄{moved} перем., ↕{reordered} сорт., −{deleted} удал.`
  String pendingChangesSummary(
    int added,
    int updated,
    int moved,
    int reordered,
    int deleted,
  ) {
    return Intl.message(
      '+$added доб., ~$updated изм., ⇄$moved перем., ↕$reordered сорт., −$deleted удал.',
      name: 'pendingChangesSummary',
      desc: '',
      args: [added, updated, moved, reordered, deleted],
    );
  }

  /// `Сохранить и синхронизировать`
  String get saveAndSync {
    return Intl.message(
      'Сохранить и синхронизировать',
      name: 'saveAndSync',
      desc: '',
      args: [],
    );
  }

  /// `Отменить`
  String get cancelChanges {
    return Intl.message('Отменить', name: 'cancelChanges', desc: '', args: []);
  }

  /// `Изменения сохранены и синхронизированы`
  String get changesSavedSuccess {
    return Intl.message(
      'Изменения сохранены и синхронизированы',
      name: 'changesSavedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Изменения отменены, восстановлено исходное состояние`
  String get changesReverted {
    return Intl.message(
      'Изменения отменены, восстановлено исходное состояние',
      name: 'changesReverted',
      desc: '',
      args: [],
    );
  }

  /// `Ошибка синхронизации: {error}`
  String syncFailedError(String error) {
    return Intl.message(
      'Ошибка синхронизации: $error',
      name: 'syncFailedError',
      desc: '',
      args: [error],
    );
  }

  /// `Список пуст`
  String get emptyListTitle {
    return Intl.message(
      'Список пуст',
      name: 'emptyListTitle',
      desc: '',
      args: [],
    );
  }

  /// `Добавьте запись вручную, импортируйте или выберите другую коллекцию`
  String get emptyListSubtitle {
    return Intl.message(
      'Добавьте запись вручную, импортируйте или выберите другую коллекцию',
      name: 'emptyListSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Новый плейлист`
  String get newPlaylistTitle {
    return Intl.message(
      'Новый плейлист',
      name: 'newPlaylistTitle',
      desc: '',
      args: [],
    );
  }

  /// `Редактировать плейлист`
  String get editPlaylistTitle {
    return Intl.message(
      'Редактировать плейлист',
      name: 'editPlaylistTitle',
      desc: '',
      args: [],
    );
  }

  /// `Новая папка`
  String get newFolderTitle {
    return Intl.message(
      'Новая папка',
      name: 'newFolderTitle',
      desc: '',
      args: [],
    );
  }

  /// `Редактировать папку`
  String get editFolderTitle {
    return Intl.message(
      'Редактировать папку',
      name: 'editFolderTitle',
      desc: '',
      args: [],
    );
  }

  /// `Название`
  String get titleLabel {
    return Intl.message('Название', name: 'titleLabel', desc: '', args: []);
  }

  /// `Описание`
  String get descriptionLabel {
    return Intl.message(
      'Описание',
      name: 'descriptionLabel',
      desc: '',
      args: [],
    );
  }

  /// `Родительская папка`
  String get parentFolderLabel {
    return Intl.message(
      'Родительская папка',
      name: 'parentFolderLabel',
      desc: '',
      args: [],
    );
  }

  /// `Корневой уровень`
  String get rootLevel {
    return Intl.message(
      'Корневой уровень',
      name: 'rootLevel',
      desc: '',
      args: [],
    );
  }

  /// `URL`
  String get urlLabel {
    return Intl.message('URL', name: 'urlLabel', desc: '', args: []);
  }

  /// `Канал`
  String get subtitleChannelLabel {
    return Intl.message(
      'Канал',
      name: 'subtitleChannelLabel',
      desc: '',
      args: [],
    );
  }

  /// `Домен / Источник`
  String get subtitleDomainLabel {
    return Intl.message(
      'Домен / Источник',
      name: 'subtitleDomainLabel',
      desc: '',
      args: [],
    );
  }

  /// `Заметки`
  String get notesLabel {
    return Intl.message('Заметки', name: 'notesLabel', desc: '', args: []);
  }

  /// `Теги (через запятую)`
  String get tagsLabel {
    return Intl.message(
      'Теги (через запятую)',
      name: 'tagsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Коллекция`
  String get collectionLabel {
    return Intl.message(
      'Коллекция',
      name: 'collectionLabel',
      desc: '',
      args: [],
    );
  }

  /// `Дата добавления`
  String get addedDateLabel {
    return Intl.message(
      'Дата добавления',
      name: 'addedDateLabel',
      desc: '',
      args: [],
    );
  }

  /// `Заполнить с YouTube`
  String get fetchYouTubeMeta {
    return Intl.message(
      'Заполнить с YouTube',
      name: 'fetchYouTubeMeta',
      desc: '',
      args: [],
    );
  }

  /// `Сохранить`
  String get save {
    return Intl.message('Сохранить', name: 'save', desc: '', args: []);
  }

  /// `Отмена`
  String get cancel {
    return Intl.message('Отмена', name: 'cancel', desc: '', args: []);
  }

  /// `Удалить выбранное?`
  String get confirmDeleteTitle {
    return Intl.message(
      'Удалить выбранное?',
      name: 'confirmDeleteTitle',
      desc: '',
      args: [],
    );
  }

  /// `Коллекция «{title}» и все вложенные элементы будут удалены из рабочей копии (до нажатия «Сохранить и синхронизировать» удаление можно отменить).`
  String confirmDeleteCollectionBody(String title) {
    return Intl.message(
      'Коллекция «$title» и все вложенные элементы будут удалены из рабочей копии (до нажатия «Сохранить и синхронизировать» удаление можно отменить).',
      name: 'confirmDeleteCollectionBody',
      desc: '',
      args: [title],
    );
  }

  /// `Удалить записей ({count}) из рабочей копии?`
  String confirmDeleteItemsBody(int count) {
    return Intl.message(
      'Удалить записей ($count) из рабочей копии?',
      name: 'confirmDeleteItemsBody',
      desc: '',
      args: [count],
    );
  }

  /// `Переместить ({count})`
  String moveItemsTitle(int count) {
    return Intl.message(
      'Переместить ($count)',
      name: 'moveItemsTitle',
      desc: '',
      args: [count],
    );
  }

  /// `Профили и файлы Chrome`
  String get importChromeTitle {
    return Intl.message(
      'Профили и файлы Chrome',
      name: 'importChromeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Локальные профили браузеров (как в импорте Firefox):`
  String get importChromeLocalHint {
    return Intl.message(
      'Локальные профили браузеров (как в импорте Firefox):',
      name: 'importChromeLocalHint',
      desc: '',
      args: [],
    );
  }

  /// `Локальные профили Chrome/Chromium/Edge/Brave на этом устройстве не обнаружены.`
  String get noLocalChromeProfiles {
    return Intl.message(
      'Локальные профили Chrome/Chromium/Edge/Brave на этом устройстве не обнаружены.',
      name: 'noLocalChromeProfiles',
      desc: '',
      args: [],
    );
  }

  /// `Выбрать файл Chrome Bookmarks (JSON)`
  String get importChromeJsonFile {
    return Intl.message(
      'Выбрать файл Chrome Bookmarks (JSON)',
      name: 'importChromeJsonFile',
      desc: '',
      args: [],
    );
  }

  /// `Импорт bookmarks.html (Netscape)`
  String get importNetscapeHtmlFile {
    return Intl.message(
      'Импорт bookmarks.html (Netscape)',
      name: 'importNetscapeHtmlFile',
      desc: '',
      args: [],
    );
  }

  /// `Экспорт в bookmarks.html`
  String get exportNetscapeHtmlFile {
    return Intl.message(
      'Экспорт в bookmarks.html',
      name: 'exportNetscapeHtmlFile',
      desc: '',
      args: [],
    );
  }

  /// `Экспорт в Chrome Bookmarks JSON`
  String get exportChromeJsonFile {
    return Intl.message(
      'Экспорт в Chrome Bookmarks JSON',
      name: 'exportChromeJsonFile',
      desc: '',
      args: [],
    );
  }

  /// `Импорт YouTube`
  String get importYouTubeTitle {
    return Intl.message(
      'Импорт YouTube',
      name: 'importYouTubeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Импорт Google Takeout CSV`
  String get importTakeoutCsv {
    return Intl.message(
      'Импорт Google Takeout CSV',
      name: 'importTakeoutCsv',
      desc: '',
      args: [],
    );
  }

  /// `Вставить ссылки YouTube (по одной на строку или «Название | URL»)`
  String get pasteUrlsLabel {
    return Intl.message(
      'Вставить ссылки YouTube (по одной на строку или «Название | URL»)',
      name: 'pasteUrlsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Импортировать ссылки`
  String get importUrlsAction {
    return Intl.message(
      'Импортировать ссылки',
      name: 'importUrlsAction',
      desc: '',
      args: [],
    );
  }

  /// `Целевая коллекция`
  String get targetCollectionLabel {
    return Intl.message(
      'Целевая коллекция',
      name: 'targetCollectionLabel',
      desc: '',
      args: [],
    );
  }

  /// `Загружено в рабочую копию: {collections} колл., {items} зап.`
  String importedSuccess(int collections, int items) {
    return Intl.message(
      'Загружено в рабочую копию: $collections колл., $items зап.',
      name: 'importedSuccess',
      desc: '',
      args: [collections, items],
    );
  }

  /// `Файл успешно сохранён`
  String get exportedSuccess {
    return Intl.message(
      'Файл успешно сохранён',
      name: 'exportedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Аккаунт Google`
  String get accountSectionTitle {
    return Intl.message(
      'Аккаунт Google',
      name: 'accountSectionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Выйти`
  String get signOut {
    return Intl.message('Выйти', name: 'signOut', desc: '', args: []);
  }

  /// `Оформление и интерфейс`
  String get appearanceSectionTitle {
    return Intl.message(
      'Оформление и интерфейс',
      name: 'appearanceSectionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Тема`
  String get themeLabel {
    return Intl.message('Тема', name: 'themeLabel', desc: '', args: []);
  }

  /// `Системная`
  String get themeSystem {
    return Intl.message('Системная', name: 'themeSystem', desc: '', args: []);
  }

  /// `Светлая`
  String get themeLight {
    return Intl.message('Светлая', name: 'themeLight', desc: '', args: []);
  }

  /// `Тёмная`
  String get themeDark {
    return Intl.message('Тёмная', name: 'themeDark', desc: '', args: []);
  }

  /// `Язык`
  String get languageLabel {
    return Intl.message('Язык', name: 'languageLabel', desc: '', args: []);
  }

  /// `Системный`
  String get languageSystem {
    return Intl.message(
      'Системный',
      name: 'languageSystem',
      desc: '',
      args: [],
    );
  }

  /// `Русский`
  String get languageRu {
    return Intl.message('Русский', name: 'languageRu', desc: '', args: []);
  }

  /// `English`
  String get languageEn {
    return Intl.message('English', name: 'languageEn', desc: '', args: []);
  }

  /// `Компактный режим списков`
  String get compactViewSetting {
    return Intl.message(
      'Компактный режим списков',
      name: 'compactViewSetting',
      desc: '',
      args: [],
    );
  }

  /// `Профиль Chrome: {profile}`
  String linkedChromeProfile(String profile) {
    return Intl.message(
      'Профиль Chrome: $profile',
      name: 'linkedChromeProfile',
      desc: '',
      args: [profile],
    );
  }

  /// `Канал YouTube: {channel}`
  String youtubeChannelLabel(String channel) {
    return Intl.message(
      'Канал YouTube: $channel',
      name: 'youtubeChannelLabel',
      desc: '',
      args: [channel],
    );
  }

  /// `Добавлено`
  String get addedPrefix {
    return Intl.message('Добавлено', name: 'addedPrefix', desc: '', args: []);
  }

  /// `Обновлено`
  String get updatedPrefix {
    return Intl.message('Обновлено', name: 'updatedPrefix', desc: '', args: []);
  }

  /// `Опубликовано`
  String get publishedPrefix {
    return Intl.message(
      'Опубликовано',
      name: 'publishedPrefix',
      desc: '',
      args: [],
    );
  }

  /// `Для перетаскивания элементов выберите конкретную коллекцию, режим «Ручной порядок» и очистите поиск.`
  String get manualOrderTip {
    return Intl.message(
      'Для перетаскивания элементов выберите конкретную коллекцию, режим «Ручной порядок» и очистите поиск.',
      name: 'manualOrderTip',
      desc: '',
      args: [],
    );
  }

  /// `Ссылка скопирована`
  String get urlCopied {
    return Intl.message(
      'Ссылка скопирована',
      name: 'urlCopied',
      desc: '',
      args: [],
    );
  }

  /// `Обязательное поле`
  String get validationRequired {
    return Intl.message(
      'Обязательное поле',
      name: 'validationRequired',
      desc: '',
      args: [],
    );
  }

  /// `Введите корректный URL (http/https)`
  String get validationInvalidUrl {
    return Intl.message(
      'Введите корректный URL (http/https)',
      name: 'validationInvalidUrl',
      desc: '',
      args: [],
    );
  }

  /// `Выбрать другой аккаунт / канал YouTube`
  String get switchYouTubeAccount {
    return Intl.message(
      'Выбрать другой аккаунт / канал YouTube',
      name: 'switchYouTubeAccount',
      desc: '',
      args: [],
    );
  }

  /// `Если у вас несколько каналов YouTube (или Brand Account), нажмите «Выбрать другой аккаунт / канал YouTube» и выберите нужный канал на экране Google.`
  String get youtubeMultiAccountHint {
    return Intl.message(
      'Если у вас несколько каналов YouTube (или Brand Account), нажмите «Выбрать другой аккаунт / канал YouTube» и выберите нужный канал на экране Google.',
      name: 'youtubeMultiAccountHint',
      desc: '',
      args: [],
    );
  }

  /// `Свернуть папку`
  String get collapseFolder {
    return Intl.message(
      'Свернуть папку',
      name: 'collapseFolder',
      desc: '',
      args: [],
    );
  }

  /// `Развернуть папку`
  String get expandFolder {
    return Intl.message(
      'Развернуть папку',
      name: 'expandFolder',
      desc: '',
      args: [],
    );
  }

  /// `Свернуть все папки`
  String get collapseAllFolders {
    return Intl.message(
      'Свернуть все папки',
      name: 'collapseAllFolders',
      desc: '',
      args: [],
    );
  }

  /// `Развернуть все папки`
  String get expandAllFolders {
    return Intl.message(
      'Развернуть все папки',
      name: 'expandAllFolders',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'ru'),
      Locale.fromSubtags(languageCode: 'en'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
