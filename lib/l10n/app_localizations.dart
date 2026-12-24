import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('vi'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Bad Birdie - App for Badminton Nerds'**
  String get appTitle;

  /// Title shown in the home screen app bar
  ///
  /// In en, this message translates to:
  /// **'Bad Birdie'**
  String get homeTitle;

  /// Welcome message title on home screen
  ///
  /// In en, this message translates to:
  /// **'Welcome to Bad Birdie!'**
  String get welcomeTitle;

  /// Welcome message description on home screen
  ///
  /// In en, this message translates to:
  /// **'Improve your badminton skills with footwork training, tactical analysis, and learning resources.'**
  String get welcomeDescription;

  /// Section title for training features
  ///
  /// In en, this message translates to:
  /// **'Training Features'**
  String get trainingFeatures;

  /// Footwork training feature title
  ///
  /// In en, this message translates to:
  /// **'Footwork Training'**
  String get footworkTraining;

  /// Description for footwork training feature
  ///
  /// In en, this message translates to:
  /// **'Practice drills and improve your court movement'**
  String get footworkDescription;

  /// Tactical board feature title
  ///
  /// In en, this message translates to:
  /// **'Tactical Board'**
  String get tacticalBoard;

  /// Description for tactical board feature
  ///
  /// In en, this message translates to:
  /// **'Plan strategies and analyze game situations'**
  String get tacticalDescription;

  /// Learning hub feature title
  ///
  /// In en, this message translates to:
  /// **'Learning Hub'**
  String get learningHub;

  /// Description for learning hub feature
  ///
  /// In en, this message translates to:
  /// **'Discover YouTube channels and tutorials'**
  String get learningDescription;

  /// Badge shown on feature cards that are not yet implemented
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// Title for corner selection section
  ///
  /// In en, this message translates to:
  /// **'Choose Corners to Focus'**
  String get chooseCornersTitle;

  /// Description for corner selection
  ///
  /// In en, this message translates to:
  /// **'Select at least 1 corner for your footwork training'**
  String get chooseCornersDescription;

  /// Front left corner label
  ///
  /// In en, this message translates to:
  /// **'Front\nLeft'**
  String get frontLeft;

  /// Front center corner label
  ///
  /// In en, this message translates to:
  /// **'Front\nCenter'**
  String get frontCenter;

  /// Front right corner label
  ///
  /// In en, this message translates to:
  /// **'Front\nRight'**
  String get frontRight;

  /// Mid left corner label
  ///
  /// In en, this message translates to:
  /// **'Mid\nLeft'**
  String get midLeft;

  /// Mid center corner label
  ///
  /// In en, this message translates to:
  /// **'Mid\nCenter'**
  String get midCenter;

  /// Mid right corner label
  ///
  /// In en, this message translates to:
  /// **'Mid\nRight'**
  String get midRight;

  /// Back left corner label
  ///
  /// In en, this message translates to:
  /// **'Back\nLeft'**
  String get backLeft;

  /// Back center corner label
  ///
  /// In en, this message translates to:
  /// **'Back\nCenter'**
  String get backCenter;

  /// Back right corner label
  ///
  /// In en, this message translates to:
  /// **'Back\nRight'**
  String get backRight;

  /// Shows selected corners count and list
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Selected {count} corner: {corners}} other{Selected {count} corners: {corners}}}'**
  String selectedCorners(num count, String corners);

  /// Title for training settings section
  ///
  /// In en, this message translates to:
  /// **'Training Settings'**
  String get trainingSettings;

  /// Sets slider label
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get sets;

  /// Sets value display
  ///
  /// In en, this message translates to:
  /// **'{count} sets'**
  String setsValue(int count);

  /// Shots per set slider label
  ///
  /// In en, this message translates to:
  /// **'Shots per Set'**
  String get shotsPerSet;

  /// Shots value display
  ///
  /// In en, this message translates to:
  /// **'{count} shots'**
  String shotsValue(int count);

  /// Speed slider label
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// Speed value display
  ///
  /// In en, this message translates to:
  /// **'x{speed}'**
  String speedValue(String speed);

  /// Rest slider label
  ///
  /// In en, this message translates to:
  /// **'Rest Between Sets'**
  String get restBetweenSets;

  /// Rest value display
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String restValue(int seconds);

  /// Notification mode section title
  ///
  /// In en, this message translates to:
  /// **'Next Move Notification'**
  String get nextMoveNotification;

  /// Ringtone notification mode
  ///
  /// In en, this message translates to:
  /// **'Ringtone'**
  String get ringtone;

  /// Speech notification mode
  ///
  /// In en, this message translates to:
  /// **'Speech'**
  String get speech;

  /// Start training button text
  ///
  /// In en, this message translates to:
  /// **'Let\'s Begin! 🏸'**
  String get letsBegin;

  /// Save settings tooltip
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get saveSettings;

  /// Help tooltip
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// Training confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Ready to Train! 🏸'**
  String get readyToTrain;

  /// Corners label in summary
  ///
  /// In en, this message translates to:
  /// **'Corners'**
  String get corners;

  /// Notification label in summary
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notification;

  /// Cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Start training button
  ///
  /// In en, this message translates to:
  /// **'Start Training'**
  String get startTraining;

  /// Settings saved confirmation message
  ///
  /// In en, this message translates to:
  /// **'Settings saved successfully!'**
  String get settingsSaved;

  /// Help dialog title
  ///
  /// In en, this message translates to:
  /// **'Training Settings Help'**
  String get trainingSettingsHelp;

  /// Help text for sets
  ///
  /// In en, this message translates to:
  /// **'Number of training rounds you want to complete. Each set contains multiple shots.'**
  String get setsHelp;

  /// Help text for shots
  ///
  /// In en, this message translates to:
  /// **'How many corner movements in each set. More shots = longer training per set.'**
  String get shotsHelp;

  /// Help text for speed
  ///
  /// In en, this message translates to:
  /// **'How fast the corner calls come:\n• 1.0x = Beginner (slow)\n• 2.5x = Intermediate\n• 4.0x = Professional (very fast)'**
  String get speedHelp;

  /// Help text for rest
  ///
  /// In en, this message translates to:
  /// **'Recovery time between each set. Use this time to catch your breath and prepare for the next set.'**
  String get restHelp;

  /// Help text for notification modes
  ///
  /// In en, this message translates to:
  /// **'• Ringtone: Simple beep sounds\n• Speech: Voice calls out the shot name (\"Clear\", \"Smash\", etc.)'**
  String get notificationHelp;

  /// Help dialog close button
  ///
  /// In en, this message translates to:
  /// **'Got it!'**
  String get gotIt;

  /// Training start confirmation message
  ///
  /// In en, this message translates to:
  /// **'Training session starting soon! 🏸'**
  String get trainingStartingSoon;

  /// Top-left label for current shot progress
  ///
  /// In en, this message translates to:
  /// **'Shots'**
  String get shotsLabel;

  /// Stop training button label
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopLabel;

  /// Pause training button label
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseLabel;

  /// Resume training button label
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeLabel;

  /// Restart training button label
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get againLabel;

  /// Exit training button label
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitLabel;

  /// Enter fullscreen training view for a larger direction pad
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get enterFullscreen;

  /// Leave fullscreen training view and show settings panel
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get exitFullscreen;

  /// Direction label shown under current shot name
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get directionLabel;

  /// Label shown when all shots are done
  ///
  /// In en, this message translates to:
  /// **'Training Completed'**
  String get trainingCompletedLabel;

  /// Label shown when user stops training
  ///
  /// In en, this message translates to:
  /// **'Training Stopped'**
  String get trainingStoppedLabel;

  /// Back-court shot type clear
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get shotClear;

  /// Back-court shot type drop
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get shotDrop;

  /// Back-court shot type smash
  ///
  /// In en, this message translates to:
  /// **'Smash'**
  String get shotSmash;

  /// Front-court shot type lift
  ///
  /// In en, this message translates to:
  /// **'Lift'**
  String get shotLift;

  /// Front-court shot type block
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get shotBlock;

  /// Front-court shot type kill
  ///
  /// In en, this message translates to:
  /// **'Tap'**
  String get shotKill;

  /// Mid-court shot type drive
  ///
  /// In en, this message translates to:
  /// **'Drive'**
  String get shotDrive;

  /// Skip rest dialog button label
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipLabel;

  /// Save preset button/tooltip
  ///
  /// In en, this message translates to:
  /// **'Save Preset'**
  String get savePreset;

  /// Load preset button/tooltip
  ///
  /// In en, this message translates to:
  /// **'Load Preset'**
  String get loadPreset;

  /// Help text for the load preset icon in setup
  ///
  /// In en, this message translates to:
  /// **'In the top bar, tap this icon to open saved presets. Select one to apply corners, shots, speed, rest time, and notification mode.'**
  String get loadPresetHelp;

  /// Help text for the save preset icon in setup
  ///
  /// In en, this message translates to:
  /// **'In the top bar, tap this icon to store your current setup as a preset. Give it a name so you can reload the same configuration later.'**
  String get savePresetHelp;

  /// Presets list title
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get presets;

  /// Empty state in presets list
  ///
  /// In en, this message translates to:
  /// **'No saved presets yet. Tap the save icon to add one.'**
  String get noPresetsYet;

  /// Input label for preset name
  ///
  /// In en, this message translates to:
  /// **'Preset name'**
  String get presetNameLabel;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Delete button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Default suggested preset name
  ///
  /// In en, this message translates to:
  /// **'Preset {number}'**
  String defaultPresetName(int number);

  /// Subtitle summary for a saved preset
  ///
  /// In en, this message translates to:
  /// **'{sets}×{shots} shots · x{speed} · {rest}s rest'**
  String presetSummary(int sets, int shots, String speed, int rest);

  /// Snackbar after saving a preset
  ///
  /// In en, this message translates to:
  /// **'Preset \"{name}\" saved'**
  String presetSaved(String name);

  /// Snackbar after deleting a preset
  ///
  /// In en, this message translates to:
  /// **'Preset \"{name}\" deleted'**
  String presetDeleted(String name);

  /// Validation message when saving without corners
  ///
  /// In en, this message translates to:
  /// **'Select at least one corner before saving'**
  String get selectCornersFirst;

  /// Settings screen title and entry point
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Appearance section header in settings
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// Language section header in settings
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Theme mode option: follow system
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Theme mode option: light
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme mode option: dark
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Title of optional shot filter section
  ///
  /// In en, this message translates to:
  /// **'Shot selection'**
  String get shotSelection;

  /// Lowercase qualifier appended to optional section titles
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get optional;

  /// Validation error when saving a preset with a duplicate name
  ///
  /// In en, this message translates to:
  /// **'Already exists. Try a different name.'**
  String get presetNameExists;

  /// No description provided for @shotSelectionHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick which shot types to call during training. Leave empty to use all shots available for the selected corners.'**
  String get shotSelectionHelp;

  /// Singles court mode toggle label
  ///
  /// In en, this message translates to:
  /// **'Singles'**
  String get singlesLabel;

  /// Doubles court mode toggle label
  ///
  /// In en, this message translates to:
  /// **'Doubles'**
  String get doublesLabel;

  /// Undo last action
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoLabel;

  /// Redo last undone action
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redoLabel;

  /// Reset tactical board to default markers and remove all drawings
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get clearBoard;

  /// Title of the rename player marker dialog
  ///
  /// In en, this message translates to:
  /// **'Rename player'**
  String get renamePlayerTitle;

  /// Freehand drawing tool
  ///
  /// In en, this message translates to:
  /// **'Pencil'**
  String get toolPencil;

  /// Arrow drawing tool
  ///
  /// In en, this message translates to:
  /// **'Arrow'**
  String get toolArrow;

  /// Shuttle placement tool
  ///
  /// In en, this message translates to:
  /// **'Shuttle'**
  String get toolShuttle;

  /// Player marker placement tool
  ///
  /// In en, this message translates to:
  /// **'Add player'**
  String get toolMarker;

  /// Help title for player markers
  ///
  /// In en, this message translates to:
  /// **'Player markers'**
  String get tacticalBoardHelpMarkersTitle;

  /// Help text for player markers
  ///
  /// In en, this message translates to:
  /// **'Drag a marker to move it. Press and hold for about 1 second without moving to rename it. Blue and red markers represent each team.'**
  String get tacticalBoardHelpMarkers;

  /// Help text for pencil tool
  ///
  /// In en, this message translates to:
  /// **'Draw freehand lines to show paths or areas.'**
  String get tacticalBoardHelpPencil;

  /// Help text for arrow tool
  ///
  /// In en, this message translates to:
  /// **'Drag on the court to draw an arrow showing direction or movement.'**
  String get tacticalBoardHelpArrow;

  /// Help title for stroke color picker
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get tacticalBoardHelpColorsTitle;

  /// Help text for stroke color picker
  ///
  /// In en, this message translates to:
  /// **'Tap a color to choose the stroke color for pencil and arrow tools.'**
  String get tacticalBoardHelpColors;

  /// Help text for undo button
  ///
  /// In en, this message translates to:
  /// **'Undo the last drawing or marker change.'**
  String get tacticalBoardHelpUndo;

  /// Help text for clear board button
  ///
  /// In en, this message translates to:
  /// **'Reset player markers to their default positions and remove all drawings.'**
  String get tacticalBoardHelpClear;

  /// Help text for sequence mode
  ///
  /// In en, this message translates to:
  /// **'Tap the movie icon to enter sequence mode. The current board is saved as Step 1. Draw arrows or lines to show the next move, then tap Add Step — markers and shuttle keep their positions, all drawings are cleared so you can draw the next move cleanly. Tap a step chip to load that position. Press Play to animate through all steps. Tap × to exit.'**
  String get tacticalBoardHelpSequence;

  /// Help text for the shuttle placement tool
  ///
  /// In en, this message translates to:
  /// **'Select the shuttle tool and tap anywhere on the court to place the shuttlecock. Drag it to reposition. The shuttle stays in place when you add a sequence step.'**
  String get tacticalBoardHelpShuttle;

  /// Learning hub screen title
  ///
  /// In en, this message translates to:
  /// **'Learning Hub'**
  String get learningHubTitle;

  /// Footwork resource category
  ///
  /// In en, this message translates to:
  /// **'Footwork'**
  String get categoryFootwork;

  /// Technique (strokes, grips, serves) resource category
  ///
  /// In en, this message translates to:
  /// **'Technique'**
  String get categoryTechnique;

  /// Tactics resource category
  ///
  /// In en, this message translates to:
  /// **'Tactics'**
  String get categoryTactics;

  /// Fitness resource category
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get categoryFitness;

  /// Pro matches resource category
  ///
  /// In en, this message translates to:
  /// **'Pro Matches'**
  String get categoryProMatches;

  /// Toggle button to enter/exit step-sequence mode on the tactical board
  ///
  /// In en, this message translates to:
  /// **'Sequence'**
  String get sequenceMode;

  /// Save current board state as a new sequence frame
  ///
  /// In en, this message translates to:
  /// **'Add Step'**
  String get addStep;

  /// Start playing through all sequence frames
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playSequence;

  /// Stop sequence playback
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopSequence;

  /// Label for a sequence frame chip
  ///
  /// In en, this message translates to:
  /// **'Step {n}'**
  String stepLabel(int n);

  /// Empty state hint shown in the sequence bar
  ///
  /// In en, this message translates to:
  /// **'Draw something, then tap Add Step to record a frame.'**
  String get sequenceEmpty;

  /// Confirmation message when exiting sequence mode with steps recorded
  ///
  /// In en, this message translates to:
  /// **'Exit sequence mode? All recorded steps will be discarded.'**
  String get sequenceExitConfirm;

  /// Help dialog title for the split step technique
  ///
  /// In en, this message translates to:
  /// **'Split step'**
  String get splitStep;

  /// Help dialog explanation of the split step
  ///
  /// In en, this message translates to:
  /// **'Before each called shot, do a small hop and land on both feet with knees bent, then push off toward the corner. Return to the center after every shot.'**
  String get splitStepHelp;

  /// Button that opens a split step tutorial video
  ///
  /// In en, this message translates to:
  /// **'Watch how (video)'**
  String get watchSplitStepVideo;

  /// Help dialog action that opens the Learning Hub
  ///
  /// In en, this message translates to:
  /// **'More videos'**
  String get moreFootworkVideos;

  /// Filter chip that clears a Learning Hub filter
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// Learning Hub empty state when filters hide everything
  ///
  /// In en, this message translates to:
  /// **'No videos match these filters.'**
  String get noResourcesMatch;

  /// Label above the Learning Hub category filter chips
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get filterCategories;

  /// Label above the Learning Hub language filter chips
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get filterLanguages;

  /// Button that resets all Learning Hub filters
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// Tooltip on the CC icon listing creator-uploaded subtitle languages
  ///
  /// In en, this message translates to:
  /// **'Subtitles by the creator: {languages}'**
  String subtitlesAvailable(String languages);

  /// SnackBar when no app can open an external link
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get linkOpenFailed;

  /// Learning Hub error when the resource list fails to load
  ///
  /// In en, this message translates to:
  /// **'Could not load the videos.'**
  String get learningHubLoadFailed;

  /// Button that retries a failed action
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Built-in preset with match-like rally and rest times
  ///
  /// In en, this message translates to:
  /// **'Match rhythm'**
  String get matchRhythmPreset;

  /// Explains the built-in Match rhythm preset
  ///
  /// In en, this message translates to:
  /// **'Short rallies with rest between them, like a real match.'**
  String get matchRhythmDescription;

  /// Label above built-in recommended presets
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;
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
      <String>['de', 'en', 'vi'].contains(locale.languageCode);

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
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
