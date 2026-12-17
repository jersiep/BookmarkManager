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

  /// `macOS ограничивает доступ к данным профиля Chrome. Разрешите доступ только к папке Chrome в разделе «Файлы и папки», либо выдайте приложению «Полный доступ к диску» (добавьте приложение через «+» или перетащите из Finder и перезапустите его). Также можно выбрать папку или файл профиля вручную.`
  String get chromeMacPermissionHint {
    return Intl.message(
      'macOS ограничивает доступ к данным профиля Chrome. Разрешите доступ только к папке Chrome в разделе «Файлы и папки», либо выдайте приложению «Полный доступ к диску» (добавьте приложение через «+» или перетащите из Finder и перезапустите его). Также можно выбрать папку или файл профиля вручную.',
      name: 'chromeMacPermissionHint',
      desc: '',
      args: [],
    );
  }

  /// `Открыть системные настройки`
  String get openSystemSettings {
    return Intl.message(
      'Открыть системные настройки',
      name: 'openSystemSettings',
      desc: '',
      args: [],
    );
  }

  /// `Файлы и папки (Chrome)`
  String get openMacFilesAndFoldersSettings {
    return Intl.message(
      'Файлы и папки (Chrome)',
      name: 'openMacFilesAndFoldersSettings',
      desc: '',
      args: [],
    );
  }

  /// `Полный доступ к диску`
  String get openMacFullDiskAccessSettings {
    return Intl.message(
      'Полный доступ к диску',
      name: 'openMacFullDiskAccessSettings',
      desc: '',
      args: [],
    );
  }

  /// `Показать приложение в Finder`
  String get revealAppInFinder {
    return Intl.message(
      'Показать приложение в Finder',
      name: 'revealAppInFinder',
      desc: '',
      args: [],
    );
  }

  /// `Выбрать папку / файл Chrome`
  String get chooseChromeFolderAction {
    return Intl.message(
      'Выбрать папку / файл Chrome',
      name: 'chooseChromeFolderAction',
      desc: '',
      args: [],
    );
  }

  /// `macOS заблокировала чтение папки профилей Chrome.`
  String get chromeAccessDeniedShort {
    return Intl.message(
      'macOS заблокировала чтение папки профилей Chrome.',
      name: 'chromeAccessDeniedShort',
      desc: '',
      args: [],
    );
  }

  /// `Повторить поиск`
  String get rescanProfilesAction {
    return Intl.message(
      'Повторить поиск',
      name: 'rescanProfilesAction',
      desc: '',
      args: [],
    );
  }

  /// `В выбранной папке не найден файл закладок Chrome (Bookmarks).`
  String get noProfilesInSelectedFolder {
    return Intl.message(
      'В выбранной папке не найден файл закладок Chrome (Bookmarks).',
      name: 'noProfilesInSelectedFolder',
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

  /// `Файл закладок Chrome изменился. Перед сохранением заново загрузите профиль.`
  String get chromeFileChanged {
    return Intl.message(
      'Файл закладок Chrome изменился. Перед сохранением заново загрузите профиль.',
      name: 'chromeFileChanged',
      desc: '',
      args: [],
    );
  }

  /// `Часть изменений уже сохранена в YouTube. Отмена затронет только оставшийся черновик.`
  String get youtubePartialSync {
    return Intl.message(
      'Часть изменений уже сохранена в YouTube. Отмена затронет только оставшийся черновик.',
      name: 'youtubePartialSync',
      desc: '',
      args: [],
    );
  }

  /// `YouTube не подтвердил запись. Обновите раздел из источника и проверьте результат перед дальнейшими изменениями. При обновлении несохранённые правки будут потеряны.`
  String get youtubeWriteUnknown {
    return Intl.message(
      'YouTube не подтвердил запись. Обновите раздел из источника и проверьте результат перед дальнейшими изменениями. При обновлении несохранённые правки будут потеряны.',
      name: 'youtubeWriteUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Нет идентификатора YouTube. Обновите раздел из источника перед повторной попыткой.`
  String get youtubeMissingId {
    return Intl.message(
      'Нет идентификатора YouTube. Обновите раздел из источника перед повторной попыткой.',
      name: 'youtubeMissingId',
      desc: '',
      args: [],
    );
  }

  /// `Неверная ссылка на видео YouTube «{title}».`
  String invalidYouTubeVideo(String title) {
    return Intl.message(
      'Неверная ссылка на видео YouTube «$title».',
      name: 'invalidYouTubeVideo',
      desc: '',
      args: [title],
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

  /// `Изменения сохранены в файл профиля Chrome. Перезапустите Chrome, чтобы он подхватил обновления.`
  String get changesSavedChromeRestartHint {
    return Intl.message(
      'Изменения сохранены в файл профиля Chrome. Перезапустите Chrome, чтобы он подхватил обновления.',
      name: 'changesSavedChromeRestartHint',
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

  /// `Быстрые сценарии`
  String get quickActionsTitle {
    return Intl.message(
      'Быстрые сценарии',
      name: 'quickActionsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Панель быстрых сценариев`
  String get quickActionsToggleTooltip {
    return Intl.message(
      'Панель быстрых сценариев',
      name: 'quickActionsToggleTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Область: все элементы`
  String get quickActionsScopeAll {
    return Intl.message(
      'Область: все элементы',
      name: 'quickActionsScopeAll',
      desc: '',
      args: [],
    );
  }

  /// `Область: {name}`
  String quickActionsScopeCollection(String name) {
    return Intl.message(
      'Область: $name',
      name: 'quickActionsScopeCollection',
      desc: '',
      args: [name],
    );
  }

  /// `Всё в порядке`
  String get quickActionsAllClean {
    return Intl.message(
      'Всё в порядке',
      name: 'quickActionsAllClean',
      desc: '',
      args: [],
    );
  }

  /// `Найдено объектов: {count}`
  String quickActionsIssuesFound(int count) {
    return Intl.message(
      'Найдено объектов: $count',
      name: 'quickActionsIssuesFound',
      desc: '',
      args: [count],
    );
  }

  /// `Изменения закладок и плейлистов можно проверить и отменить до сохранения.`
  String get quickActionsStagedNote {
    return Intl.message(
      'Изменения закладок и плейлистов можно проверить и отменить до сохранения.',
      name: 'quickActionsStagedNote',
      desc: '',
      args: [],
    );
  }

  /// `Выполнить`
  String get quickActionsRun {
    return Intl.message(
      'Выполнить',
      name: 'quickActionsRun',
      desc: '',
      args: [],
    );
  }

  /// `Выделить`
  String get quickActionsSelect {
    return Intl.message(
      'Выделить',
      name: 'quickActionsSelect',
      desc: '',
      args: [],
    );
  }

  /// `Применено к черновику ({count}). Нажмите «Сохранить и синхронизировать» или «Отменить».`
  String quickActionsDoneSnack(int count) {
    return Intl.message(
      'Применено к черновику ($count). Нажмите «Сохранить и синхронизировать» или «Отменить».',
      name: 'quickActionsDoneSnack',
      desc: '',
      args: [count],
    );
  }

  /// `Удалить недоступные видео`
  String get actionUnavailableVideosTitle {
    return Intl.message(
      'Удалить недоступные видео',
      name: 'actionUnavailableVideosTitle',
      desc: '',
      args: [],
    );
  }

  /// `Находит Deleted video, Private video и недоступные ролики в выбранной области.`
  String get actionUnavailableVideosDesc {
    return Intl.message(
      'Находит Deleted video, Private video и недоступные ролики в выбранной области.',
      name: 'actionUnavailableVideosDesc',
      desc: '',
      args: [],
    );
  }

  /// `Удалить дубликаты в плейлистах`
  String get actionDuplicateVideosTitle {
    return Intl.message(
      'Удалить дубликаты в плейлистах',
      name: 'actionDuplicateVideosTitle',
      desc: '',
      args: [],
    );
  }

  /// `Удаляет повторные добавления одного и того же видео внутри каждого плейлиста.`
  String get actionDuplicateVideosDesc {
    return Intl.message(
      'Удаляет повторные добавления одного и того же видео внутри каждого плейлиста.',
      name: 'actionDuplicateVideosDesc',
      desc: '',
      args: [],
    );
  }

  /// `Удалить дубликаты закладок`
  String get actionDuplicateBookmarksTitle {
    return Intl.message(
      'Удалить дубликаты закладок',
      name: 'actionDuplicateBookmarksTitle',
      desc: '',
      args: [],
    );
  }

  /// `В режиме «Все» ищет повторы и в разных папках. Сохраняет первую ссылку по порядку.`
  String get actionDuplicateBookmarksDesc {
    return Intl.message(
      'В режиме «Все» ищет повторы и в разных папках. Сохраняет первую ссылку по порядку.',
      name: 'actionDuplicateBookmarksDesc',
      desc: '',
      args: [],
    );
  }

  /// `Удалить пустые плейлисты`
  String get actionEmptyPlaylistsTitle {
    return Intl.message(
      'Удалить пустые плейлисты',
      name: 'actionEmptyPlaylistsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Убирает обычные плейлисты без видео (не трогая системные).`
  String get actionEmptyPlaylistsDesc {
    return Intl.message(
      'Убирает обычные плейлисты без видео (не трогая системные).',
      name: 'actionEmptyPlaylistsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Удалить пустые папки`
  String get actionEmptyFoldersTitle {
    return Intl.message(
      'Удалить пустые папки',
      name: 'actionEmptyFoldersTitle',
      desc: '',
      args: [],
    );
  }

  /// `Рекурсивно очищает пустые пользовательские папки, сохраняя корневые разделы Chrome.`
  String get actionEmptyFoldersDesc {
    return Intl.message(
      'Рекурсивно очищает пустые пользовательские папки, сохраняя корневые разделы Chrome.',
      name: 'actionEmptyFoldersDesc',
      desc: '',
      args: [],
    );
  }

  /// `Объединить дубликаты плейлистов`
  String get actionMergePlaylistsTitle {
    return Intl.message(
      'Объединить дубликаты плейлистов',
      name: 'actionMergePlaylistsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Сливает плейлисты с одинаковым названием и убирает повторяющиеся видео.`
  String get actionMergePlaylistsDesc {
    return Intl.message(
      'Сливает плейлисты с одинаковым названием и убирает повторяющиеся видео.',
      name: 'actionMergePlaylistsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Объединить дубликаты папок`
  String get actionMergeFoldersTitle {
    return Intl.message(
      'Объединить дубликаты папок',
      name: 'actionMergeFoldersTitle',
      desc: '',
      args: [],
    );
  }

  /// `Сливает соседние папки с одинаковым именем на одном уровне дерева.`
  String get actionMergeFoldersDesc {
    return Intl.message(
      'Сливает соседние папки с одинаковым именем на одном уровне дерева.',
      name: 'actionMergeFoldersDesc',
      desc: '',
      args: [],
    );
  }

  /// `Очистить ссылки от трекинг-меток`
  String get actionCleanUrlsTitle {
    return Intl.message(
      'Очистить ссылки от трекинг-меток',
      name: 'actionCleanUrlsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Удаляет utm_*, fbclid, gclid, si, ref и другие метки.`
  String get actionCleanUrlsDesc {
    return Intl.message(
      'Удаляет utm_*, fbclid, gclid, si, ref и другие метки.',
      name: 'actionCleanUrlsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Упростить ссылки на видео`
  String get actionSimplifyVideosTitle {
    return Intl.message(
      'Упростить ссылки на видео',
      name: 'actionSimplifyVideosTitle',
      desc: '',
      args: [],
    );
  }

  /// `Оставляет только ID видео. Время начала и привязка к плейлисту будут удалены из ссылок.`
  String get actionSimplifyVideosDesc {
    return Intl.message(
      'Оставляет только ID видео. Время начала и привязка к плейлисту будут удалены из ссылок.',
      name: 'actionSimplifyVideosDesc',
      desc: '',
      args: [],
    );
  }

  /// `Перевести HTTP на HTTPS`
  String get actionUpgradeHttpsTitle {
    return Intl.message(
      'Перевести HTTP на HTTPS',
      name: 'actionUpgradeHttpsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Меняет только протокол. Поддержка HTTPS на сайте не проверяется.`
  String get actionUpgradeHttpsDesc {
    return Intl.message(
      'Меняет только протокол. Поддержка HTTPS на сайте не проверяется.',
      name: 'actionUpgradeHttpsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Сортировать по каналу`
  String get actionSortByChannelTitle {
    return Intl.message(
      'Сортировать по каналу',
      name: 'actionSortByChannelTitle',
      desc: '',
      args: [],
    );
  }

  /// `Сортирует видео внутри плейлистов по каналу (А–Я) и дате и закрепляет ручной порядок.`
  String get actionSortByChannelDesc {
    return Intl.message(
      'Сортирует видео внутри плейлистов по каналу (А–Я) и дате и закрепляет ручной порядок.',
      name: 'actionSortByChannelDesc',
      desc: '',
      args: [],
    );
  }

  /// `Сортировать по домену`
  String get actionSortByDomainTitle {
    return Intl.message(
      'Сортировать по домену',
      name: 'actionSortByDomainTitle',
      desc: '',
      args: [],
    );
  }

  /// `Группирует закладки в папках по сайту и названию и закрепляет ручной порядок.`
  String get actionSortByDomainDesc {
    return Intl.message(
      'Группирует закладки в папках по сайту и названию и закрепляет ручной порядок.',
      name: 'actionSortByDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Смотреть позже`
  String get watchLaterTitle {
    return Intl.message(
      'Смотреть позже',
      name: 'watchLaterTitle',
      desc: '',
      args: [],
    );
  }

  /// `API`
  String get watchLaterApiLimitedBadge {
    return Intl.message(
      'API',
      name: 'watchLaterApiLimitedBadge',
      desc: '',
      args: [],
    );
  }

  /// `«Смотреть позже» ограничено политикой Google`
  String get watchLaterUnavailableTitle {
    return Intl.message(
      '«Смотреть позже» ограничено политикой Google',
      name: 'watchLaterUnavailableTitle',
      desc: '',
      args: [],
    );
  }

  /// `По политике Google с 2016 года официальный YouTube Data API v3 закрыл сторонним приложениям доступ к системному плейлисту Watch Later (WL). Вы можете открыть его напрямую на YouTube или загрузить копию через Google Takeout CSV.`
  String get watchLaterUnavailableBody {
    return Intl.message(
      'По политике Google с 2016 года официальный YouTube Data API v3 закрыл сторонним приложениям доступ к системному плейлисту Watch Later (WL). Вы можете открыть его напрямую на YouTube или загрузить копию через Google Takeout CSV.',
      name: 'watchLaterUnavailableBody',
      desc: '',
      args: [],
    );
  }

  /// `Открыть Watch Later в YouTube`
  String get watchLaterOpenYouTube {
    return Intl.message(
      'Открыть Watch Later в YouTube',
      name: 'watchLaterOpenYouTube',
      desc: '',
      args: [],
    );
  }

  /// `Подробнее в документации Google API`
  String get watchLaterReadPolicy {
    return Intl.message(
      'Подробнее в документации Google API',
      name: 'watchLaterReadPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Импорт из Google Takeout (CSV)`
  String get watchLaterImportTakeout {
    return Intl.message(
      'Импорт из Google Takeout (CSV)',
      name: 'watchLaterImportTakeout',
      desc: '',
      args: [],
    );
  }

  /// `Объединить выбранные плейлисты`
  String get actionManualMergePlaylistsTitle {
    return Intl.message(
      'Объединить выбранные плейлисты',
      name: 'actionManualMergePlaylistsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Выберите 2 и более плейлиста и слейте их видео в один без дубликатов.`
  String get actionManualMergePlaylistsDesc {
    return Intl.message(
      'Выберите 2 и более плейлиста и слейте их видео в один без дубликатов.',
      name: 'actionManualMergePlaylistsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Объединить выбранные папки`
  String get actionManualMergeFoldersTitle {
    return Intl.message(
      'Объединить выбранные папки',
      name: 'actionManualMergeFoldersTitle',
      desc: '',
      args: [],
    );
  }

  /// `Выберите 2 и более папки и слейте их закладки в одну без дубликатов.`
  String get actionManualMergeFoldersDesc {
    return Intl.message(
      'Выберите 2 и более папки и слейте их закладки в одну без дубликатов.',
      name: 'actionManualMergeFoldersDesc',
      desc: '',
      args: [],
    );
  }

  /// `Выбрать…`
  String get quickActionsChoose {
    return Intl.message(
      'Выбрать…',
      name: 'quickActionsChoose',
      desc: '',
      args: [],
    );
  }

  /// `Целевой плейлист (куда объединить)`
  String get mergeDialogTargetPlaylistLabel {
    return Intl.message(
      'Целевой плейлист (куда объединить)',
      name: 'mergeDialogTargetPlaylistLabel',
      desc: '',
      args: [],
    );
  }

  /// `Целевая папка (куда объединить)`
  String get mergeDialogTargetFolderLabel {
    return Intl.message(
      'Целевая папка (куда объединить)',
      name: 'mergeDialogTargetFolderLabel',
      desc: '',
      args: [],
    );
  }

  /// `Плейлисты-источники (выберите 1 или более)`
  String get mergeDialogSourcesPlaylistLabel {
    return Intl.message(
      'Плейлисты-источники (выберите 1 или более)',
      name: 'mergeDialogSourcesPlaylistLabel',
      desc: '',
      args: [],
    );
  }

  /// `Папки-источники (выберите 1 или более)`
  String get mergeDialogSourcesFolderLabel {
    return Intl.message(
      'Папки-источники (выберите 1 или более)',
      name: 'mergeDialogSourcesFolderLabel',
      desc: '',
      args: [],
    );
  }

  /// `Удалить исходные после объединения`
  String get mergeDialogDeleteSources {
    return Intl.message(
      'Удалить исходные после объединения',
      name: 'mergeDialogDeleteSources',
      desc: '',
      args: [],
    );
  }

  /// `Будет объединено источников: {count} → «{target}» (дубликаты будут пропущены)`
  String mergeDialogSummary(int count, String target) {
    return Intl.message(
      'Будет объединено источников: $count → «$target» (дубликаты будут пропущены)',
      name: 'mergeDialogSummary',
      desc: '',
      args: [count, target],
    );
  }

  /// `Объединить`
  String get mergeDialogSubmit {
    return Intl.message(
      'Объединить',
      name: 'mergeDialogSubmit',
      desc: '',
      args: [],
    );
  }

  /// `Удалить неактивные подписки`
  String get actionInactiveSubsTitle {
    return Intl.message(
      'Удалить неактивные подписки',
      name: 'actionInactiveSubsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Подписки всего аккаунта. После подтверждения отписка сразу применяется в YouTube.`
  String get actionInactiveSubsDesc {
    return Intl.message(
      'Подписки всего аккаунта. После подтверждения отписка сразу применяется в YouTube.',
      name: 'actionInactiveSubsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Проверить…`
  String get quickActionsScan {
    return Intl.message(
      'Проверить…',
      name: 'quickActionsScan',
      desc: '',
      args: [],
    );
  }

  /// `1 г.+`
  String get inactiveSubsBadgeDefault {
    return Intl.message(
      '1 г.+',
      name: 'inactiveSubsBadgeDefault',
      desc: '',
      args: [],
    );
  }

  /// `Неактивные подписки YouTube`
  String get inactiveSubsDialogTitle {
    return Intl.message(
      'Неактивные подписки YouTube',
      name: 'inactiveSubsDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `Нет новых видео минимум:`
  String get inactiveSubsMinPeriodLabel {
    return Intl.message(
      'Нет новых видео минимум:',
      name: 'inactiveSubsMinPeriodLabel',
      desc: '',
      args: [],
    );
  }

  /// `мес.`
  String get inactiveSubsMonthsUnit {
    return Intl.message(
      'мес.',
      name: 'inactiveSubsMonthsUnit',
      desc: '',
      args: [],
    );
  }

  /// `Срок (мес.)`
  String get inactiveSubsCustomMonthsLabel {
    return Intl.message(
      'Срок (мес.)',
      name: 'inactiveSubsCustomMonthsLabel',
      desc: '',
      args: [],
    );
  }

  /// `{months} мес.`
  String inactiveSubsPresetMonths(int months) {
    return Intl.message(
      '$months мес.',
      name: 'inactiveSubsPresetMonths',
      desc: '',
      args: [months],
    );
  }

  /// `{years} г.`
  String inactiveSubsPresetYears(int years) {
    return Intl.message(
      '$years г.',
      name: 'inactiveSubsPresetYears',
      desc: '',
      args: [years],
    );
  }

  /// `Проверка каналов: {checked} из {total}…`
  String inactiveSubsScanning(int checked, int total) {
    return Intl.message(
      'Проверка каналов: $checked из $total…',
      name: 'inactiveSubsScanning',
      desc: '',
      args: [checked, total],
    );
  }

  /// `Загрузка списка подписок…`
  String get inactiveSubsLoading {
    return Intl.message(
      'Загрузка списка подписок…',
      name: 'inactiveSubsLoading',
      desc: '',
      args: [],
    );
  }

  /// `Неактивных: {inactive} из {total}`
  String inactiveSubsSummary(int inactive, int total) {
    return Intl.message(
      'Неактивных: $inactive из $total',
      name: 'inactiveSubsSummary',
      desc: '',
      args: [inactive, total],
    );
  }

  /// `Отписка сразу применяется в YouTube. Отмена изменений в приложении не вернёт подписки.`
  String get inactiveSubsImmediate {
    return Intl.message(
      'Отписка сразу применяется в YouTube. Отмена изменений в приложении не вернёт подписки.',
      name: 'inactiveSubsImmediate',
      desc: '',
      args: [],
    );
  }

  /// `Неактивных каналов среди проверенных не найдено.`
  String get inactiveSubsNoneFound {
    return Intl.message(
      'Неактивных каналов среди проверенных не найдено.',
      name: 'inactiveSubsNoneFound',
      desc: '',
      args: [],
    );
  }

  /// `Нет опубликованных видео`
  String get inactiveSubsNoUploads {
    return Intl.message(
      'Нет опубликованных видео',
      name: 'inactiveSubsNoUploads',
      desc: '',
      args: [],
    );
  }

  /// `Последнее видео: {date}`
  String inactiveSubsLastUpload(String date) {
    return Intl.message(
      'Последнее видео: $date',
      name: 'inactiveSubsLastUpload',
      desc: '',
      args: [date],
    );
  }

  /// `Отписаться ({count})`
  String inactiveSubsUnsubscribeButton(int count) {
    return Intl.message(
      'Отписаться ($count)',
      name: 'inactiveSubsUnsubscribeButton',
      desc: '',
      args: [count],
    );
  }

  /// `Отписка: {done} из {total}…`
  String inactiveSubsUnsubscribing(int done, int total) {
    return Intl.message(
      'Отписка: $done из $total…',
      name: 'inactiveSubsUnsubscribing',
      desc: '',
      args: [done, total],
    );
  }

  /// `Отписка выполнена для каналов: {count}`
  String inactiveSubsDoneSnack(int count) {
    return Intl.message(
      'Отписка выполнена для каналов: $count',
      name: 'inactiveSubsDoneSnack',
      desc: '',
      args: [count],
    );
  }

  /// `Открыть канал в YouTube`
  String get inactiveSubsOpenChannelTooltip {
    return Intl.message(
      'Открыть канал в YouTube',
      name: 'inactiveSubsOpenChannelTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Импорт JSON (бэкап)`
  String get importYouTubeJson {
    return Intl.message(
      'Импорт JSON (бэкап)',
      name: 'importYouTubeJson',
      desc: '',
      args: [],
    );
  }

  /// `Экспорт JSON (бэкап)`
  String get exportYouTubeJson {
    return Intl.message(
      'Экспорт JSON (бэкап)',
      name: 'exportYouTubeJson',
      desc: '',
      args: [],
    );
  }

  /// `Экспорт CSV`
  String get exportYouTubeCsv {
    return Intl.message(
      'Экспорт CSV',
      name: 'exportYouTubeCsv',
      desc: '',
      args: [],
    );
  }

  /// `Граф`
  String get navGraph {
    return Intl.message('Граф', name: 'navGraph', desc: '', args: []);
  }

  /// `2D схема`
  String get graphMode2d {
    return Intl.message('2D схема', name: 'graphMode2d', desc: '', args: []);
  }

  /// `3D граф`
  String get graphMode3d {
    return Intl.message('3D граф', name: 'graphMode3d', desc: '', args: []);
  }

  /// `2D`
  String get graphMode2dShort {
    return Intl.message('2D', name: 'graphMode2dShort', desc: '', args: []);
  }

  /// `3D`
  String get graphMode3dShort {
    return Intl.message('3D', name: 'graphMode3dShort', desc: '', args: []);
  }

  /// `Восстановление сессии…`
  String get startupRestoringSession {
    return Intl.message(
      'Восстановление сессии…',
      name: 'startupRestoringSession',
      desc: '',
      args: [],
    );
  }

  /// `Загрузка плейлистов YouTube…`
  String get startupLoadingYouTube {
    return Intl.message(
      'Загрузка плейлистов YouTube…',
      name: 'startupLoadingYouTube',
      desc: '',
      args: [],
    );
  }

  /// `Чтение закладок Chrome…`
  String get startupLoadingChrome {
    return Intl.message(
      'Чтение закладок Chrome…',
      name: 'startupLoadingChrome',
      desc: '',
      args: [],
    );
  }

  /// `Плейлист «{title}» ({current} из {total}) • {videos} видео`
  String startupImportingPlaylist(
    String title,
    int current,
    int total,
    int videos,
  ) {
    return Intl.message(
      'Плейлист «$title» ($current из $total) • $videos видео',
      name: 'startupImportingPlaylist',
      desc: '',
      args: [title, current, total, videos],
    );
  }

  /// `Плейлист «{title}» ({current} из {total})`
  String startupImportingPlaylistStart(String title, int current, int total) {
    return Intl.message(
      'Плейлист «$title» ($current из $total)',
      name: 'startupImportingPlaylistStart',
      desc: '',
      args: [title, current, total],
    );
  }

  /// `Профиль: {profile}`
  String startupImportingChromeProfile(String profile) {
    return Intl.message(
      'Профиль: $profile',
      name: 'startupImportingChromeProfile',
      desc: '',
      args: [profile],
    );
  }

  /// `«{title}» • {loaded} из {totalVideos} видео ({playlists} пл.)`
  String startupImportingVideos(
    String title,
    int loaded,
    int totalVideos,
    int playlists,
  ) {
    return Intl.message(
      '«$title» • $loaded из $totalVideos видео ($playlists пл.)',
      name: 'startupImportingVideos',
      desc: '',
      args: [title, loaded, totalVideos, playlists],
    );
  }

  /// `Профиль: {profile} • {count} закладок`
  String startupImportedChromeCount(String profile, int count) {
    return Intl.message(
      'Профиль: $profile • $count закладок',
      name: 'startupImportedChromeCount',
      desc: '',
      args: [profile, count],
    );
  }

  /// `Все`
  String get graphFilterAll {
    return Intl.message('Все', name: 'graphFilterAll', desc: '', args: []);
  }

  /// `Поиск по закладкам и папкам`
  String get graphSearchHint {
    return Intl.message(
      'Поиск по закладкам и папкам',
      name: 'graphSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Настройки графа`
  String get graphSettingsTitle {
    return Intl.message(
      'Настройки графа',
      name: 'graphSettingsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Показывать закладки и видео`
  String get graphShowItems {
    return Intl.message(
      'Показывать закладки и видео',
      name: 'graphShowItems',
      desc: '',
      args: [],
    );
  }

  /// `Связи (каналы, домены, теги, дубли)`
  String get graphShowRelations {
    return Intl.message(
      'Связи (каналы, домены, теги, дубли)',
      name: 'graphShowRelations',
      desc: '',
      args: [],
    );
  }

  /// `Подписи узлов`
  String get graphShowLabels {
    return Intl.message(
      'Подписи узлов',
      name: 'graphShowLabels',
      desc: '',
      args: [],
    );
  }

  /// `Автовращение 3D`
  String get graphAutoRotate3d {
    return Intl.message(
      'Автовращение 3D',
      name: 'graphAutoRotate3d',
      desc: '',
      args: [],
    );
  }

  /// `Лимит узлов`
  String get graphNodeLimit {
    return Intl.message(
      'Лимит узлов',
      name: 'graphNodeLimit',
      desc: '',
      args: [],
    );
  }

  /// `Сбросить камеру`
  String get graphResetView {
    return Intl.message(
      'Сбросить камеру',
      name: 'graphResetView',
      desc: '',
      args: [],
    );
  }

  /// `Пересчитать раскладку`
  String get graphRelayout {
    return Intl.message(
      'Пересчитать раскладку',
      name: 'graphRelayout',
      desc: '',
      args: [],
    );
  }

  /// `Приблизить`
  String get graphZoomIn {
    return Intl.message('Приблизить', name: 'graphZoomIn', desc: '', args: []);
  }

  /// `Отдалить`
  String get graphZoomOut {
    return Intl.message('Отдалить', name: 'graphZoomOut', desc: '', args: []);
  }

  /// `{nodes} узлов • {edges} связей`
  String graphStatsSummary(int nodes, int edges) {
    return Intl.message(
      '$nodes узлов • $edges связей',
      name: 'graphStatsSummary',
      desc: '',
      args: [nodes, edges],
    );
  }

  /// `Показано {shown} из {total}`
  String graphTruncatedHint(int shown, int total) {
    return Intl.message(
      'Показано $shown из $total',
      name: 'graphTruncatedHint',
      desc: '',
      args: [shown, total],
    );
  }

  /// `Закладки`
  String get graphLegendRoot {
    return Intl.message(
      'Закладки',
      name: 'graphLegendRoot',
      desc: '',
      args: [],
    );
  }

  /// `Папка / плейлист`
  String get graphLegendCollection {
    return Intl.message(
      'Папка / плейлист',
      name: 'graphLegendCollection',
      desc: '',
      args: [],
    );
  }

  /// `Элемент`
  String get graphLegendItem {
    return Intl.message('Элемент', name: 'graphLegendItem', desc: '', args: []);
  }

  /// `Связь`
  String get graphLegendCrossLink {
    return Intl.message(
      'Связь',
      name: 'graphLegendCrossLink',
      desc: '',
      args: [],
    );
  }

  /// `Связей: {count}`
  String graphConnectionsCount(int count) {
    return Intl.message(
      'Связей: $count',
      name: 'graphConnectionsCount',
      desc: '',
      args: [count],
    );
  }

  /// `Открыть в списке`
  String get graphOpenInSection {
    return Intl.message(
      'Открыть в списке',
      name: 'graphOpenInSection',
      desc: '',
      args: [],
    );
  }

  /// `Открыть ссылку`
  String get graphOpenLink {
    return Intl.message(
      'Открыть ссылку',
      name: 'graphOpenLink',
      desc: '',
      args: [],
    );
  }

  /// `Граф пока пуст`
  String get graphEmptyTitle {
    return Intl.message(
      'Граф пока пуст',
      name: 'graphEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Подключите YouTube или импортируйте закладки Chrome, чтобы увидеть дерево связей.`
  String get graphEmptySubtitle {
    return Intl.message(
      'Подключите YouTube или импортируйте закладки Chrome, чтобы увидеть дерево связей.',
      name: 'graphEmptySubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Найдено: {count}`
  String graphMatchesCount(int count) {
    return Intl.message(
      'Найдено: $count',
      name: 'graphMatchesCount',
      desc: '',
      args: [count],
    );
  }

  /// `Обновление закладок в фоне…`
  String get bgSyncRefreshing {
    return Intl.message(
      'Обновление закладок в фоне…',
      name: 'bgSyncRefreshing',
      desc: '',
      args: [],
    );
  }

  /// `Обновление: {detail}`
  String bgSyncRefreshingDetail(String detail) {
    return Intl.message(
      'Обновление: $detail',
      name: 'bgSyncRefreshingDetail',
      desc: '',
      args: [detail],
    );
  }

  /// `Актуально (проверено с кэшем)`
  String get bgSyncUpToDate {
    return Intl.message(
      'Актуально (проверено с кэшем)',
      name: 'bgSyncUpToDate',
      desc: '',
      args: [],
    );
  }

  /// `Обновлено из источника (изменений: {count})`
  String bgSyncUpdated(int count) {
    return Intl.message(
      'Обновлено из источника (изменений: $count)',
      name: 'bgSyncUpdated',
      desc: '',
      args: [count],
    );
  }

  /// `Есть свежие данные (несохранённые правки сохранены)`
  String get bgSyncPendingConflict {
    return Intl.message(
      'Есть свежие данные (несохранённые правки сохранены)',
      name: 'bgSyncPendingConflict',
      desc: '',
      args: [],
    );
  }

  /// `Применить`
  String get bgSyncApplyFresh {
    return Intl.message(
      'Применить',
      name: 'bgSyncApplyFresh',
      desc: '',
      args: [],
    );
  }

  /// `Не удалось обновить в фоне (показан кэш)`
  String get bgSyncFailed {
    return Intl.message(
      'Не удалось обновить в фоне (показан кэш)',
      name: 'bgSyncFailed',
      desc: '',
      args: [],
    );
  }

  /// `Повторить`
  String get bgSyncRetry {
    return Intl.message('Повторить', name: 'bgSyncRetry', desc: '', args: []);
  }

  /// `Скрыть`
  String get bgSyncDismiss {
    return Intl.message('Скрыть', name: 'bgSyncDismiss', desc: '', args: []);
  }

  /// `Сортировка списка`
  String get collectionSortTooltip {
    return Intl.message(
      'Сортировка списка',
      name: 'collectionSortTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Ручной порядок`
  String get collectionSortManual {
    return Intl.message(
      'Ручной порядок',
      name: 'collectionSortManual',
      desc: '',
      args: [],
    );
  }

  /// `Название: А → Я`
  String get collectionSortTitleAsc {
    return Intl.message(
      'Название: А → Я',
      name: 'collectionSortTitleAsc',
      desc: '',
      args: [],
    );
  }

  /// `Название: Я → А`
  String get collectionSortTitleDesc {
    return Intl.message(
      'Название: Я → А',
      name: 'collectionSortTitleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Последняя добавленная запись (сначала новые)`
  String get collectionSortLatestItemDesc {
    return Intl.message(
      'Последняя добавленная запись (сначала новые)',
      name: 'collectionSortLatestItemDesc',
      desc: '',
      args: [],
    );
  }

  /// `Последняя добавленная запись (сначала старые)`
  String get collectionSortLatestItemAsc {
    return Intl.message(
      'Последняя добавленная запись (сначала старые)',
      name: 'collectionSortLatestItemAsc',
      desc: '',
      args: [],
    );
  }

  /// `Дата публикации последнего видео`
  String get collectionSortLatestPublishedDesc {
    return Intl.message(
      'Дата публикации последнего видео',
      name: 'collectionSortLatestPublishedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Больше элементов`
  String get collectionSortItemCountDesc {
    return Intl.message(
      'Больше элементов',
      name: 'collectionSortItemCountDesc',
      desc: '',
      args: [],
    );
  }

  /// `Меньше элементов`
  String get collectionSortItemCountAsc {
    return Intl.message(
      'Меньше элементов',
      name: 'collectionSortItemCountAsc',
      desc: '',
      args: [],
    );
  }

  /// `Дата создания (сначала новые)`
  String get collectionSortCreatedDesc {
    return Intl.message(
      'Дата создания (сначала новые)',
      name: 'collectionSortCreatedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Дата создания (сначала старые)`
  String get collectionSortCreatedAsc {
    return Intl.message(
      'Дата создания (сначала старые)',
      name: 'collectionSortCreatedAsc',
      desc: '',
      args: [],
    );
  }

  /// `Закрепить как ручной порядок`
  String get collectionSortLockManual {
    return Intl.message(
      'Закрепить как ручной порядок',
      name: 'collectionSortLockManual',
      desc: '',
      args: [],
    );
  }

  /// `Сбросить в ручной порядок`
  String get collectionSortResetManual {
    return Intl.message(
      'Сбросить в ручной порядок',
      name: 'collectionSortResetManual',
      desc: '',
      args: [],
    );
  }

  /// `Включая «Понравившиеся»`
  String get includeLikedInAllLabel {
    return Intl.message(
      'Включая «Понравившиеся»',
      name: 'includeLikedInAllLabel',
      desc: '',
      args: [],
    );
  }

  /// `Исключить «Понравившиеся» из «Все элементы»`
  String get excludeLikedFromAllTooltip {
    return Intl.message(
      'Исключить «Понравившиеся» из «Все элементы»',
      name: 'excludeLikedFromAllTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Включить «Понравившиеся» в «Все элементы»`
  String get includeLikedInAllTooltip {
    return Intl.message(
      'Включить «Понравившиеся» в «Все элементы»',
      name: 'includeLikedInAllTooltip',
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
