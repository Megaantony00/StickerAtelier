// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'StickerAtelier';

  @override
  String get title => 'Titre';

  @override
  String get pTitle => 'Mes packs';

  @override
  String get cropYourSticker => 'Recadrer';

  @override
  String get done => 'Valider';

  @override
  String get noTitle => 'Sans titre';

  @override
  String get editYourSticker => 'Modifier';

  @override
  String get addTextLayer => 'Ajouter un texte';

  @override
  String get selectStickerPack => 'Choisir un pack';

  @override
  String get youNeedAtLeast3Stickers => 'Il faut au moins 3 stickers';

  @override
  String get youCanTHaveMoreThan30Stickers =>
      'Il ne peut pas y avoir plus de 30 stickers par pack';

  @override
  String get addToWhatsapp => 'Ajouter à WhatsApp';

  @override
  String get clickOnTheBottomRightToAddAStickerPack =>
      'Clique en bas à droite pour ajouter un pack';

  @override
  String get noPacks => 'Pas de packs';

  @override
  String get settings => 'Paramètres';

  @override
  String get theme => 'Thème';

  @override
  String get system => 'Système';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get settings_quickmode_description =>
      'Ajoute des images partagées à l\'application automatiquement, sans interaction supplémentaire';

  @override
  String get quickModeDefaults => 'Configuration mode rapide';

  @override
  String get edit => 'Modifier';

  @override
  String get about => 'À propos';

  @override
  String get licences => 'Licences';

  @override
  String get createStickerPack => 'Créer un pack';

  @override
  String get packTitle => 'Titre du pack';

  @override
  String get author => 'Auteur';

  @override
  String get cancel => 'Annuler';

  @override
  String get add => 'Ajouter';

  @override
  String get delete => 'Supprimer';

  @override
  String get editStickerPack => 'Modifier le pack';

  @override
  String get publisherWebsite => 'Site web de l\'auteur';

  @override
  String get privacyPolicyWebsite =>
      'Site web de la politique de confidentialité';

  @override
  String get licenseAgreementWebsite => 'Site web des CGU';

  @override
  String get more => 'Plus';

  @override
  String get pleaseEnterAValidUrl => 'Veuillez entrer une URL valide';

  @override
  String get changePackIcon => 'Changer l\'icône du pack';

  @override
  String get chooseExistingSticker => 'Choisir un sticker existant';

  @override
  String get createNew => 'Créer un nouveau sticker';

  @override
  String get editDefaults => 'Modifier les paramètres par défaut';

  @override
  String get defaultTitle => 'Titre par défaut';

  @override
  String get defaultAuthor => 'Auteur par défaut';

  @override
  String get confirm => 'Confirmer';

  @override
  String get editSticker => 'Modifier le sticker';

  @override
  String get associatedEmojis => 'Émoticônes associés';

  @override
  String get deleteSticker => 'Supprimer le sticker';

  @override
  String get pleaseProvideAtLeastOneEmoji =>
      'Veuillez entrer au moins un émoticône';

  @override
  String get pleaseProvideAtmost3Emojis =>
      'Veuillez entrer au plus 3 émoticônes';

  @override
  String get pleaseEnterOnlyEmojis =>
      'Veuillez entrer seulement des émoticônes';

  @override
  String get couldnTAddStickerPack => 'Ajout échoué';

  @override
  String get ok => 'Ok :(';

  @override
  String get chooseASticker => 'Sélectionner un Sticker';

  @override
  String get quickMode => 'Mode rapide';

  @override
  String get language => 'Langue';

  @override
  String get pleaseEnterTitle => 'Veuillez entrer un titre';

  @override
  String get pleaseEnterAuthor => 'Veuillez entrer un auteur';

  @override
  String get sourceOnGithub =>
      'Le code source de cette application est disponible sous licence GPL 3.0 sur GitHub.';

  @override
  String get addToPack => 'Ajouter au pack';

  @override
  String get checkIfFileValid => 'Veuillez vérifier si le fichier est valide.';

  @override
  String get importError => 'Erreur lors de l\'import';

  @override
  String get unrecognizedFormat => 'Format de fichier non reconnu';

  @override
  String get onlyPacksAndImagesRecognized =>
      'Seulement les packs de stickers et les images sont pris en charge actuellement';

  @override
  String get whatsappNotInstalled => 'WhatsApp n\'est pas installé';

  @override
  String deletePack(Object pack) {
    return 'Supprimer $pack?';
  }

  @override
  String get draw => 'Dessiner';

  @override
  String get addText => 'Ajouter du texte';

  @override
  String get undo => 'Annuler';

  @override
  String get redo => 'Refaire';

  @override
  String get export => 'Exporter';

  @override
  String get import => 'Importer';

  @override
  String get couldntImportPack => 'Erreur lors de l\'import du pack';

  @override
  String get checkPack => 'Veuillez vérifier si le fichier du pack est valide.';

  @override
  String get selectPack => 'Sélectionner un pack de stickers';

  @override
  String get createPack => 'Créer le pack';

  @override
  String get cannotAddToAnimated =>
      'Impossible d\'ajouter des stickers à un pack animé';

  @override
  String get leaveEditor => 'Quitter l\'éditeur?';

  @override
  String get editsNotSaved => 'Les changements ne seront pas sauvegardés';

  @override
  String get stay => 'Rester';

  @override
  String get leave => 'Quitter';

  @override
  String get moreFonts => 'Plus de polices';

  @override
  String get font => 'Police';

  @override
  String get fontSize => 'Taille de police';

  @override
  String get color => 'Couleur';

  @override
  String get outline => 'Contour';

  @override
  String get pickAColor => 'Choisir une couleur';

  @override
  String get staticPack => 'Statique';

  @override
  String get animatedPack => 'Animé';

  @override
  String get off => 'Désactivé';

  @override
  String get adjust => 'Ajuster';

  @override
  String get newColor => 'Nouvelle couleur:';

  @override
  String get cropTooSmall => 'Zone de recadrage trop petite';

  @override
  String get cropTooSmallDetails => 'Doit être d\'au moins 1x1 pixel';

  @override
  String get exporting => 'Exportation';

  @override
  String get couldntExportSticker => 'Impossible d\'exporter le sticker';

  @override
  String get errorMessage => 'Message d\'erreur: ';

  @override
  String get firstAttempt => 'Premier essai';

  @override
  String get secondAttempt =>
      'Résultat trop gros, réencodage avec une qualité inférieure';

  @override
  String get thirdAttempt => 'Dernier essai';

  @override
  String get exportWebpFailed => 'Échec de l\'exportation en WebP';

  @override
  String get exportWebpFailedMsg =>
      'Réessayez, ou utilisez un autre sticker. Si le problème persiste, signalez-le sur GitHub.';

  @override
  String get stickerTooLarge => 'Sticker trop gros';

  @override
  String get stickerTooLargeMsg =>
      'Même avec des paramètres de qualité très bas, l\'autocollant dépasse toujours la taille maximale requise de 512 Ko. Veuillez utiliser une vidéo plus courte.';

  @override
  String get fontsManager => 'Gestionnaire de polices';

  @override
  String get addMore => 'Ajouter plus';

  @override
  String get displayName => 'Nom d\'affichage';

  @override
  String get privacyNotice => 'Avis de confidentialité';

  @override
  String get privacyNoticeText =>
      'Cette fonctionnalité utilise le service gratuit Google Fonts pour vous proposer de nombreuses nouvelles polices pour vos stickers.\nSi vous continuez, l\'application se connectera à Google pour charger les polices. Au cours de ce processus, des données techniques telles que votre adresse IP seront transmises.';

  @override
  String get moreInfo => 'Plus d\'infos';

  @override
  String get continue_ => 'Continuer';

  @override
  String get searchForFonts => 'Chercher des polices';

  @override
  String get error => 'Erreur';

  @override
  String get alreadyDownloaded => 'Déjà téléchargé';

  @override
  String get errorDownloadingPreview => 'Échec du téléchargement de l\'aperçu';

  @override
  String downloadItem(Object item) {
    return 'Télécharger $item?';
  }

  @override
  String get downloading => 'Téléchargement...';

  @override
  String get download => 'Télécharger';

  @override
  String get couldntLoadMedia => 'Impossible de charger le média';

  @override
  String get couldntLoadVideo => 'Impossible de charger la vidéo';

  @override
  String get trimVideo => 'Couper la vidéo';

  @override
  String get trimFailed => 'Échec du coupage de la vidéo';

  @override
  String get trimFailedMsg =>
      'Essayez une autre vidéo, et si cela ne fonctionne toujours pas, rendez-vous sur GitHub pour signaler un problème';

  @override
  String get fontsManagerDetails =>
      'Ajouter/supprimer des polices de l\'application';

  @override
  String get clearCache => 'Vider le cache';

  @override
  String get thisWillRestart => 'Ceci redémarrera l\'application';

  @override
  String get importOptions => 'Import';

  @override
  String get importPackFile => 'Pack file (.zip, .wastickers, .enc)';

  @override
  String get importWhatsAppStickers => 'Stickers from the WhatsApp folder';

  @override
  String get importWhatsAppStickersHint =>
      'Choose .webp stickers or a .zip/.enc pack from the WhatsApp Stickers folder.';

  @override
  String get importFolder => 'Whole folder';

  @override
  String get importFolderHint =>
      'Import every WebP sticker in the selected folder.';

  @override
  String get noValidStickers => 'No valid stickers selected.';

  @override
  String get needAtLeastThreeStickers => 'At least 3 stickers are required.';

  @override
  String get animatedPackReadOnly =>
      'Animated pack: read-only. Frame editing is not supported.';

  @override
  String get fixingPack => 'Optimizing stickers...';

  @override
  String get packFixed => 'Pack optimized for WhatsApp.';

  @override
  String get packTooLarge => 'Sticker is still too large after compression.';

  @override
  String get selectStickers => 'Select stickers';

  @override
  String get importFromWhatsApp => 'Import from WhatsApp';

  @override
  String get whatsappImport => 'WhatsApp import';

  @override
  String get whatsappImportStatic => 'WhatsApp static';

  @override
  String get whatsappImportAnimated => 'WhatsApp animated';

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get updateSource => 'Update source';

  @override
  String get updateSourceHint => 'GitHub Releases API or a JSON manifest';

  @override
  String get updateAvailable => 'Update available';

  @override
  String get upToDate => 'You\'re up to date';

  @override
  String currentVersionLabel(String version) {
    return 'Installed: $version';
  }

  @override
  String latestVersionLabel(String version) {
    return 'Latest: $version';
  }

  @override
  String get releaseNotes => 'Release notes';

  @override
  String get downloadAndInstall => 'Download and install';

  @override
  String get downloadingUpdate => 'Downloading update...';

  @override
  String get verifyingUpdate => 'Verifying integrity...';

  @override
  String get updateChecking => 'Checking for updates...';

  @override
  String get installUpdateTitle => 'Install update';

  @override
  String get installUpdateMessage =>
      'The APK was verified. Continue with the system installer?';

  @override
  String get installPermissionTitle => 'Permission required';

  @override
  String get installPermissionMessage =>
      'Allow StickerAtelier to install unknown apps, then try again.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get updateError => 'Update failed';

  @override
  String get updateNoAsset =>
      'No APK is available for this device in the latest release.';

  @override
  String get updateChecksumMissing =>
      'The release has no SHA-256 checksum. Installation is blocked.';

  @override
  String get updateChecksumMismatch =>
      'The downloaded file failed integrity verification.';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get retry => 'Retry';

  @override
  String get updateManifestUrl => 'Update manifest URL';

  @override
  String get updateDownloaded => 'Update downloaded';

  @override
  String get whatsappRejectedPack =>
      'WhatsApp rejected the pack. Check the sticker count (3-30), 512x512 size, file limits and tray icon.';

  @override
  String get whatsappProviderUnavailable =>
      'WhatsApp could not read the sticker provider. Make sure WhatsApp is installed and updated.';

  @override
  String get fromGallery => 'From gallery';

  @override
  String get startFromExisting => 'Start from an existing sticker';

  @override
  String get selectExistingSticker => 'Select an existing sticker';

  @override
  String get textBackground => 'Background';

  @override
  String get noBackground => 'No background';

  @override
  String get selectPacks => 'Select packs';

  @override
  String selectedPacks(int count) {
    return '$count selected';
  }

  @override
  String get deleteSelectedPacks => 'Delete selected packs?';

  @override
  String deleteSelectedPacksMessage(int count) {
    return 'This removes $count packs from the app.';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String get clearSelection => 'Clear selection';
}
