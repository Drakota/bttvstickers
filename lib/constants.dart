import 'package:bttvstickers/models/category.dart';
import 'package:material_ui/material_ui.dart';

// General constants
const kAppTitle = "BTTV Stickers";
const kDefaultPadding = 10.0;
const kDefaultBorderRadius = 10.0;
const kDefaultIconSize = 28.0;
const kDefaultSnackBarLifetime = Duration(milliseconds: 500);
const kDefaultDebounceTime = Duration(milliseconds: 250);
const kDefaultCardBorderSize = 2.0;

// API constants
const kEmotesApiBaseUrl = "https://api.betterttv.net/3";
const kTopEmotesUrl = "$kEmotesApiBaseUrl/emotes/shared/top";
const kTrendingEmotesUrl = "$kEmotesApiBaseUrl/emotes/shared/trending";
const kSharedEmotesUrl = "$kEmotesApiBaseUrl/emotes/shared";
const kSharedSearchEmotesUrl = "$kSharedEmotesUrl/search";
const kGlobalEmotesUrl = "$kEmotesApiBaseUrl/cached/emotes/global";
const kEmoteCdnUrl = "https://cdn.betterttv.net/emote";
// BTTV now answers {"message": "unauthorized"} on the shared emote
// endpoints (top, trending, shared, search) unless the request looks
// like it comes from betterttv.com
const kEmotesApiHeaders = {
  "Origin": "https://betterttv.com",
  "Referer": "https://betterttv.com/",
};

// InfiniteScrollView constants
const kItemLimit = 50;

// Data persistance constants
const kSettingsFileName = "settings";
const kPackFileName = "pack";
// The keyboard uses the same id for packs saved up to 2.2.0
const kFirstPackId = "first";
const kFirstPackName = "Your pack";

// Settings constants
const kStoreListingUrl =
    "https://play.google.com/store/apps/details?id=com.drakota.bttvstickers";
const kDefaultTheme = ThemeMode.system;

// NavBar constants
const kNavBarHeight = 60.0;
const kSmallNavBarHeight = 40.0;
const kNavBarElevation = 2.0;

// TextField constants
const kTextFieldFontSize = 18.0;

// Route constants
const kOverlayRouteTime = Duration(milliseconds: 400);

// SettingsScreen constants
const kSettingsSpacing = 16.0;
const kSettingsSectionSpacing = kSettingsSpacing * 2;
const kSettingsTextSize = 16.0;
const kSettingsControlHeight = 52.0;
const kSettingsControlIconSize = 20.0;
const kSettingsControlOpacity = 0.5;
const kSettingsControlSelectedOpacity = 0.22;
const kSettingsControlBorderOpacity = 0.25;
const kSettingsSubheaderTextSize = 20.0;
const kSettingsSubheaderInset = 4.0;
const kSettingsSubheaderSpacing = 12.0;
const kSettingsGroupBorderRadius = 20.0;
const kSettingsGroupDividerOpacity = 0.2;
const kSettingsRowTextInset = 56.0;
const kSettingsRowIconSize = 24.0;
const kSettingsRowVerticalPadding = 18.0;

// SettingsHeader constants
const kSettingsHeaderSlideDistance = 8.0;

// ClearPackTile constants
const kClearPackTileBorderRadius = 16.0;
const kClearPackTileOpacity = 0.12;
const kClearPackTileBorderOpacity = 0.5;
const kClearPackTileIconSpacing = 12.0;

// LayeredPage constants
const kLayerHeaderHeight = 52.0;
const kLayerRadius = 28.0;
const kLayerLogoSize = 32.0;
const kLayerButtonInset = 4.0;

// FloatingBar constants
const kFloatingBarHeight = 72.0;
const kFloatingBarElevation = 6.0;
const kFloatingBarMargin = 14.0;
const kFloatingBarBlur = 24.0;
const kFloatingBarOpacity = 0.65;
const kFloatingBarBorderOpacity = 0.08;
const kFloatingBarShadowBlur = 28.0;
const kFloatingBarShadowColor = Color(0x59000000);
const kFloatingBarShadowOffset = Offset(0.0, 8.0);
const kFloatingBarContentInset = 4.0;
const kFloatingBarChipFontSize = 15.0;
const kFloatingBarChipSpacing = 6.0;
const kFloatingBarChipPadding = 6.0;
const kFloatingBarChipBorderOpacity = 0.5;
const kFloatingBarChipListPadding = EdgeInsets.only(left: 10.0, right: 16.0);
const kFloatingBarScrimHeight = 140.0;
const kFloatingBarScrimOpacity = 0.85;
const kFloatingBarSwitchTime = Duration(milliseconds: 200);
// Space taken by the bar and its margins
const kFloatingBarInset = kFloatingBarHeight + kFloatingBarMargin * 2;
// Room at the end of emote lists, also clearing the save button
const kFloatingBarClearance = kFloatingBarInset + 56.0;
// Feeds shown as chips, in order, and how they are labelled. `shared`,
// BTTV's newest shared emotes, is shown as New.
const kFeedCategories = [
  Category.top,
  Category.trending,
  Category.shared,
  Category.global,
];
const kCategoryLabels = {
  Category.top: "Top",
  Category.trending: "Trending",
  Category.shared: "New",
  Category.global: "Global",
  Category.added: "Your pack",
};

// Save failure constants
const kSaveFailureMargin = EdgeInsets.all(kDefaultPadding);

// PackButton constants
const kPackSaveFailureMargin = EdgeInsets.fromLTRB(
  kDefaultPadding,
  0.0,
  kDefaultPadding,
  kFloatingBarClearance,
);
const kPackButtonFadeOutTime = Duration(milliseconds: 250);
const kPackButtonFontSize = 15.0;
const kPackButtonSpacing = 8.0;
const kPackButtonPadding = EdgeInsets.symmetric(
  horizontal: 20.0,
  vertical: 12.0,
);

// ErrorCard constants
const kErrorCardImageWidth = 200.0;
const kErrorCardTextSpacing = 10.0;

// NetworkCard constants
const kNetworkCardImageWidth = 50.0;

// EmptyPack constants
const kEmptyPackImageWidth = 220.0;
// Keeps the illustration from filling short screens
const kEmptyPackImageHeightFactor = 0.35;
const kEmptyPackImageOpacity = 0.07;
const kEmptyPackTitleSize = 20.0;
const kEmptyPackTitleOpacity = 0.38;
const kEmptyPackHintOpacity = 0.28;

// EmoteList constants
const kEmoteListSpacing = 8.0;
// Four columns on phones from 360 to 450 wide in portrait
const kEmoteTileMaxWidth = 100.0;

// EmoteTile constants
const kEmoteTileFadeInTime = Duration(milliseconds: 350);
const kEmoteTileImageHeight = 52.0;
const kEmoteTileImageWidth = 52.0;
const kEmoteTileImageSubtitleSpacing = 6.0;
const kEmoteTilePadding = EdgeInsets.fromLTRB(6.0, 8.0, 6.0, 6.0);
const kEmoteTileBorderRadius = 16.0;
const kEmoteTileBorderWidth = 1.0;
const kEmoteTileBorderOpacity = 0.25;
const kEmoteTileSelectedBorderWidth = 2.0;
const kEmoteTileSelectedOpacity = 0.18;
const kEmoteTilePressedScale = 0.94;
const kEmoteTileStateTime = Duration(milliseconds: 150);
const kEmoteTileCheckSize = 18.0;
const kEmoteTileCheckIconSize = 13.0;
const kEmoteTileCheckInset = 6.0;
const kEmoteTileDotSize = 8.0;
const kEmoteTileDotInset = 8.0;

// SetupScreen constants
const kSetupMaxWidth = 560.0;
const kSetupStepSpacing = 12.0;
const kSetupStepBorderWidth = 2.0;
const kSetupStepTime = Duration(milliseconds: 250);
const kSetupWaitingOpacity = 0.5;
const kSetupContentSpacing = 12.0;
const kSetupBadgeSize = 28.0;
const kSetupBadgeIconSize = 18.0;
const kSetupBadgeSpacing = 12.0;
const kSetupSentEmoteHeight = 96.0;
const kSetupTestBoxRadius = 24.0;
const kSetupTestBoxPadding = EdgeInsets.symmetric(
  horizontal: 18.0,
  vertical: 14.0,
);
