import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'intl/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('it'),
    Locale('ru')
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'StickerAtelier'**
  String get appTitle;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @pTitle.
  ///
  /// In en, this message translates to:
  /// **'My sticker packs'**
  String get pTitle;

  /// No description provided for @cropYourSticker.
  ///
  /// In en, this message translates to:
  /// **'Crop your sticker'**
  String get cropYourSticker;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @noTitle.
  ///
  /// In en, this message translates to:
  /// **'No title'**
  String get noTitle;

  /// No description provided for @editYourSticker.
  ///
  /// In en, this message translates to:
  /// **'Edit your sticker'**
  String get editYourSticker;

  /// No description provided for @addTextLayer.
  ///
  /// In en, this message translates to:
  /// **'Add text layer'**
  String get addTextLayer;

  /// No description provided for @selectStickerPack.
  ///
  /// In en, this message translates to:
  /// **'Select sticker pack'**
  String get selectStickerPack;

  /// No description provided for @youNeedAtLeast3Stickers.
  ///
  /// In en, this message translates to:
  /// **'You need at least 3 stickers'**
  String get youNeedAtLeast3Stickers;

  /// No description provided for @youCanTHaveMoreThan30Stickers.
  ///
  /// In en, this message translates to:
  /// **'You can\'t have more than 30 stickers'**
  String get youCanTHaveMoreThan30Stickers;

  /// No description provided for @addToWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Add to WhatsApp'**
  String get addToWhatsapp;

  /// No description provided for @clickOnTheBottomRightToAddAStickerPack.
  ///
  /// In en, this message translates to:
  /// **'Click on the bottom right to add a sticker pack'**
  String get clickOnTheBottomRightToAddAStickerPack;

  /// No description provided for @noPacks.
  ///
  /// In en, this message translates to:
  /// **'No packs'**
  String get noPacks;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @settings_quickmode_description.
  ///
  /// In en, this message translates to:
  /// **'Adds shared images as stickers automatically without any interaction'**
  String get settings_quickmode_description;

  /// No description provided for @quickModeDefaults.
  ///
  /// In en, this message translates to:
  /// **'Quick mode defaults'**
  String get quickModeDefaults;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licences;

  /// No description provided for @createStickerPack.
  ///
  /// In en, this message translates to:
  /// **'Create sticker pack'**
  String get createStickerPack;

  /// No description provided for @packTitle.
  ///
  /// In en, this message translates to:
  /// **'Pack title'**
  String get packTitle;

  /// No description provided for @author.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get author;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @editStickerPack.
  ///
  /// In en, this message translates to:
  /// **'Edit sticker pack'**
  String get editStickerPack;

  /// No description provided for @publisherWebsite.
  ///
  /// In en, this message translates to:
  /// **'Publisher website'**
  String get publisherWebsite;

  /// No description provided for @privacyPolicyWebsite.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy website'**
  String get privacyPolicyWebsite;

  /// No description provided for @licenseAgreementWebsite.
  ///
  /// In en, this message translates to:
  /// **'License agreement website'**
  String get licenseAgreementWebsite;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @pleaseEnterAValidUrl.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid URL'**
  String get pleaseEnterAValidUrl;

  /// No description provided for @changePackIcon.
  ///
  /// In en, this message translates to:
  /// **'Change pack icon'**
  String get changePackIcon;

  /// No description provided for @chooseExistingSticker.
  ///
  /// In en, this message translates to:
  /// **'Choose existing sticker'**
  String get chooseExistingSticker;

  /// No description provided for @createNew.
  ///
  /// In en, this message translates to:
  /// **'Create new'**
  String get createNew;

  /// No description provided for @editDefaults.
  ///
  /// In en, this message translates to:
  /// **'Edit defaults'**
  String get editDefaults;

  /// No description provided for @defaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Default title'**
  String get defaultTitle;

  /// No description provided for @defaultAuthor.
  ///
  /// In en, this message translates to:
  /// **'Default author'**
  String get defaultAuthor;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @editSticker.
  ///
  /// In en, this message translates to:
  /// **'Edit sticker'**
  String get editSticker;

  /// No description provided for @associatedEmojis.
  ///
  /// In en, this message translates to:
  /// **'Associated emojis'**
  String get associatedEmojis;

  /// No description provided for @deleteSticker.
  ///
  /// In en, this message translates to:
  /// **'Delete sticker'**
  String get deleteSticker;

  /// No description provided for @pleaseProvideAtLeastOneEmoji.
  ///
  /// In en, this message translates to:
  /// **'Please provide at least one emoji'**
  String get pleaseProvideAtLeastOneEmoji;

  /// No description provided for @pleaseProvideAtmost3Emojis.
  ///
  /// In en, this message translates to:
  /// **'Please provide at most 3 emojis'**
  String get pleaseProvideAtmost3Emojis;

  /// No description provided for @pleaseEnterOnlyEmojis.
  ///
  /// In en, this message translates to:
  /// **'Please enter only emojis'**
  String get pleaseEnterOnlyEmojis;

  /// No description provided for @couldnTAddStickerPack.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add sticker pack'**
  String get couldnTAddStickerPack;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'Ok :('**
  String get ok;

  /// No description provided for @chooseASticker.
  ///
  /// In en, this message translates to:
  /// **'Choose a sticker'**
  String get chooseASticker;

  /// No description provided for @quickMode.
  ///
  /// In en, this message translates to:
  /// **'Quick mode'**
  String get quickMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @pleaseEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title'**
  String get pleaseEnterTitle;

  /// No description provided for @pleaseEnterAuthor.
  ///
  /// In en, this message translates to:
  /// **'Please enter an author'**
  String get pleaseEnterAuthor;

  /// No description provided for @sourceOnGithub.
  ///
  /// In en, this message translates to:
  /// **'The source code for this app is available on GitHub under a GPL 3.0 License.'**
  String get sourceOnGithub;

  /// No description provided for @addToPack.
  ///
  /// In en, this message translates to:
  /// **'Add to sticker pack'**
  String get addToPack;

  /// No description provided for @checkIfFileValid.
  ///
  /// In en, this message translates to:
  /// **'Check if the provided file is valid.'**
  String get checkIfFileValid;

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t import pack'**
  String get importError;

  /// No description provided for @unrecognizedFormat.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized file format'**
  String get unrecognizedFormat;

  /// No description provided for @onlyPacksAndImagesRecognized.
  ///
  /// In en, this message translates to:
  /// **'Only sticker packs or images are supported at the moment.'**
  String get onlyPacksAndImagesRecognized;

  /// No description provided for @whatsappNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp is not installed'**
  String get whatsappNotInstalled;

  /// No description provided for @deletePack.
  ///
  /// In en, this message translates to:
  /// **'Delete {pack}?'**
  String deletePack(Object pack);

  /// No description provided for @draw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get draw;

  /// No description provided for @addText.
  ///
  /// In en, this message translates to:
  /// **'Add Text'**
  String get addText;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @couldntImportPack.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t import sticker pack'**
  String get couldntImportPack;

  /// No description provided for @checkPack.
  ///
  /// In en, this message translates to:
  /// **'Check if the file is a valid sticker pack file'**
  String get checkPack;

  /// No description provided for @selectPack.
  ///
  /// In en, this message translates to:
  /// **'Select a sticker pack'**
  String get selectPack;

  /// No description provided for @createPack.
  ///
  /// In en, this message translates to:
  /// **'Create Pack'**
  String get createPack;

  /// No description provided for @cannotAddToAnimated.
  ///
  /// In en, this message translates to:
  /// **'Cannot add stickers to animated packs (yet)'**
  String get cannotAddToAnimated;

  /// No description provided for @leaveEditor.
  ///
  /// In en, this message translates to:
  /// **'Leave editor?'**
  String get leaveEditor;

  /// No description provided for @editsNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Your edits won\'t be saved'**
  String get editsNotSaved;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @moreFonts.
  ///
  /// In en, this message translates to:
  /// **'More fonts'**
  String get moreFonts;

  /// No description provided for @font.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get font;

  /// No description provided for @fontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get fontSize;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @outline.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get outline;

  /// No description provided for @pickAColor.
  ///
  /// In en, this message translates to:
  /// **'Pick a color'**
  String get pickAColor;

  /// No description provided for @staticPack.
  ///
  /// In en, this message translates to:
  /// **'Static'**
  String get staticPack;

  /// No description provided for @animatedPack.
  ///
  /// In en, this message translates to:
  /// **'Animated'**
  String get animatedPack;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @adjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get adjust;

  /// No description provided for @newColor.
  ///
  /// In en, this message translates to:
  /// **'New color:'**
  String get newColor;

  /// No description provided for @cropTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Crop area too small'**
  String get cropTooSmall;

  /// No description provided for @cropTooSmallDetails.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 1x1 pixel'**
  String get cropTooSmallDetails;

  /// No description provided for @exporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting'**
  String get exporting;

  /// No description provided for @couldntExportSticker.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export sticker'**
  String get couldntExportSticker;

  /// No description provided for @errorMessage.
  ///
  /// In en, this message translates to:
  /// **'Error message: '**
  String get errorMessage;

  /// No description provided for @firstAttempt.
  ///
  /// In en, this message translates to:
  /// **'First attempt'**
  String get firstAttempt;

  /// No description provided for @secondAttempt.
  ///
  /// In en, this message translates to:
  /// **'Result too big, re-encoding with lower quality'**
  String get secondAttempt;

  /// No description provided for @thirdAttempt.
  ///
  /// In en, this message translates to:
  /// **'Last attempt'**
  String get thirdAttempt;

  /// No description provided for @exportWebpFailed.
  ///
  /// In en, this message translates to:
  /// **'Exporting to WebP failed'**
  String get exportWebpFailed;

  /// No description provided for @exportWebpFailedMsg.
  ///
  /// In en, this message translates to:
  /// **'Try again, or with another sticker. If the issue persists, submit an issue on GitHub.'**
  String get exportWebpFailedMsg;

  /// No description provided for @stickerTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Sticker too large'**
  String get stickerTooLarge;

  /// No description provided for @stickerTooLargeMsg.
  ///
  /// In en, this message translates to:
  /// **'Even when encoding at very low quality settings, the sticker still exceeds the maximum size requirement of 512kB. Please use a shorter video.'**
  String get stickerTooLargeMsg;

  /// No description provided for @fontsManager.
  ///
  /// In en, this message translates to:
  /// **'Fonts manager'**
  String get fontsManager;

  /// No description provided for @addMore.
  ///
  /// In en, this message translates to:
  /// **'Add more'**
  String get addMore;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @privacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get privacyNotice;

  /// No description provided for @privacyNoticeText.
  ///
  /// In en, this message translates to:
  /// **'This feature uses the free Google Fonts service to offer you many new fonts for your stickers.\nIf you continue, the app will connect to Google to load the fonts. During this process, technical data like your IP address will be transmitted.'**
  String get privacyNoticeText;

  /// No description provided for @moreInfo.
  ///
  /// In en, this message translates to:
  /// **'More info'**
  String get moreInfo;

  /// No description provided for @continue_.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continue_;

  /// No description provided for @searchForFonts.
  ///
  /// In en, this message translates to:
  /// **'Search for fonts'**
  String get searchForFonts;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @alreadyDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Already downloaded'**
  String get alreadyDownloaded;

  /// No description provided for @errorDownloadingPreview.
  ///
  /// In en, this message translates to:
  /// **'Error downloading font preview'**
  String get errorDownloadingPreview;

  /// No description provided for @downloadItem.
  ///
  /// In en, this message translates to:
  /// **'Download {item}?'**
  String downloadItem(Object item);

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get downloading;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @couldntLoadMedia.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load media'**
  String get couldntLoadMedia;

  /// No description provided for @couldntLoadVideo.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load video'**
  String get couldntLoadVideo;

  /// No description provided for @trimVideo.
  ///
  /// In en, this message translates to:
  /// **'Trim video'**
  String get trimVideo;

  /// No description provided for @trimFailed.
  ///
  /// In en, this message translates to:
  /// **'Video trimming failed'**
  String get trimFailed;

  /// No description provided for @trimFailedMsg.
  ///
  /// In en, this message translates to:
  /// **'Try another video, and if it still doesn\'t work, head to GitHub to submit an Issue'**
  String get trimFailedMsg;

  /// No description provided for @fontsManagerDetails.
  ///
  /// In en, this message translates to:
  /// **'Add/remove fonts of the app'**
  String get fontsManagerDetails;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clearCache;

  /// No description provided for @thisWillRestart.
  ///
  /// In en, this message translates to:
  /// **'This will restart the app'**
  String get thisWillRestart;

  /// No description provided for @importOptions.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importOptions;

  /// No description provided for @importPackFile.
  ///
  /// In en, this message translates to:
  /// **'Pack file (.zip, .wastickers, .enc)'**
  String get importPackFile;

  /// No description provided for @importWhatsAppStickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers from the WhatsApp folder'**
  String get importWhatsAppStickers;

  /// No description provided for @importWhatsAppStickersHint.
  ///
  /// In en, this message translates to:
  /// **'Choose .webp stickers or a .zip/.enc pack from the WhatsApp Stickers folder.'**
  String get importWhatsAppStickersHint;

  /// No description provided for @importFolder.
  ///
  /// In en, this message translates to:
  /// **'Whole folder'**
  String get importFolder;

  /// No description provided for @importFolderHint.
  ///
  /// In en, this message translates to:
  /// **'Import every WebP sticker in the selected folder.'**
  String get importFolderHint;

  /// No description provided for @noValidStickers.
  ///
  /// In en, this message translates to:
  /// **'No valid stickers selected.'**
  String get noValidStickers;

  /// No description provided for @needAtLeastThreeStickers.
  ///
  /// In en, this message translates to:
  /// **'At least 3 stickers are required.'**
  String get needAtLeastThreeStickers;

  /// No description provided for @animatedPackReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Animated pack: read-only. Frame editing is not supported.'**
  String get animatedPackReadOnly;

  /// No description provided for @fixingPack.
  ///
  /// In en, this message translates to:
  /// **'Optimizing stickers...'**
  String get fixingPack;

  /// No description provided for @packFixed.
  ///
  /// In en, this message translates to:
  /// **'Pack optimized for WhatsApp.'**
  String get packFixed;

  /// No description provided for @packTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Sticker is still too large after compression.'**
  String get packTooLarge;

  /// No description provided for @selectStickers.
  ///
  /// In en, this message translates to:
  /// **'Select stickers'**
  String get selectStickers;

  /// No description provided for @importFromWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Import from WhatsApp'**
  String get importFromWhatsApp;

  /// No description provided for @whatsappImport.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp import'**
  String get whatsappImport;

  /// No description provided for @whatsappImportStatic.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp static'**
  String get whatsappImportStatic;

  /// No description provided for @whatsappImportAnimated.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp animated'**
  String get whatsappImportAnimated;

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkForUpdates;

  /// No description provided for @updateSource.
  ///
  /// In en, this message translates to:
  /// **'Update source'**
  String get updateSource;

  /// No description provided for @updateSourceHint.
  ///
  /// In en, this message translates to:
  /// **'GitHub Releases API or a JSON manifest'**
  String get updateSourceHint;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailable;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'You\'re up to date'**
  String get upToDate;

  /// No description provided for @currentVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Installed: {version}'**
  String currentVersionLabel(String version);

  /// No description provided for @latestVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Latest: {version}'**
  String latestVersionLabel(String version);

  /// No description provided for @releaseNotes.
  ///
  /// In en, this message translates to:
  /// **'Release notes'**
  String get releaseNotes;

  /// No description provided for @downloadAndInstall.
  ///
  /// In en, this message translates to:
  /// **'Download and install'**
  String get downloadAndInstall;

  /// No description provided for @downloadingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Downloading update...'**
  String get downloadingUpdate;

  /// No description provided for @verifyingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Verifying integrity...'**
  String get verifyingUpdate;

  /// No description provided for @updateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates...'**
  String get updateChecking;

  /// No description provided for @installUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Install update'**
  String get installUpdateTitle;

  /// No description provided for @installUpdateMessage.
  ///
  /// In en, this message translates to:
  /// **'The APK was verified. Continue with the system installer?'**
  String get installUpdateMessage;

  /// No description provided for @installPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission required'**
  String get installPermissionTitle;

  /// No description provided for @installPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Allow StickerAtelier to install unknown apps, then try again.'**
  String get installPermissionMessage;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @updateError.
  ///
  /// In en, this message translates to:
  /// **'Update failed'**
  String get updateError;

  /// No description provided for @updateNoAsset.
  ///
  /// In en, this message translates to:
  /// **'No APK is available for this device in the latest release.'**
  String get updateNoAsset;

  /// No description provided for @updateChecksumMissing.
  ///
  /// In en, this message translates to:
  /// **'The release has no SHA-256 checksum. Installation is blocked.'**
  String get updateChecksumMissing;

  /// No description provided for @updateChecksumMismatch.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file failed integrity verification.'**
  String get updateChecksumMismatch;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @updateManifestUrl.
  ///
  /// In en, this message translates to:
  /// **'Update manifest URL'**
  String get updateManifestUrl;

  /// No description provided for @updateDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Update downloaded'**
  String get updateDownloaded;

  /// No description provided for @whatsappRejectedPack.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp rejected the pack. Check the sticker count (3-30), 512x512 size, file limits and tray icon.'**
  String get whatsappRejectedPack;

  /// No description provided for @whatsappProviderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp could not read the sticker provider. Make sure WhatsApp is installed and updated.'**
  String get whatsappProviderUnavailable;

  /// No description provided for @fromGallery.
  ///
  /// In en, this message translates to:
  /// **'From gallery'**
  String get fromGallery;

  /// No description provided for @startFromExisting.
  ///
  /// In en, this message translates to:
  /// **'Start from an existing sticker'**
  String get startFromExisting;

  /// No description provided for @selectExistingSticker.
  ///
  /// In en, this message translates to:
  /// **'Select an existing sticker'**
  String get selectExistingSticker;

  /// No description provided for @textBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get textBackground;

  /// No description provided for @noBackground.
  ///
  /// In en, this message translates to:
  /// **'No background'**
  String get noBackground;

  /// No description provided for @selectPacks.
  ///
  /// In en, this message translates to:
  /// **'Select packs'**
  String get selectPacks;

  /// No description provided for @selectedPacks.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedPacks(int count);

  /// No description provided for @deleteSelectedPacks.
  ///
  /// In en, this message translates to:
  /// **'Delete selected packs?'**
  String get deleteSelectedPacks;

  /// No description provided for @deleteSelectedPacksMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes {count} packs from the app.'**
  String deleteSelectedPacksMessage(int count);

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearSelection;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'fr', 'it', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
