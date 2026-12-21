#ifndef RCPreferences_H
#define RCPreferences_H

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

extern NSString *const RCPreferencesSuiteName;
extern NSString *const RCPreferencesChangedNotification;

typedef NS_ENUM(NSInteger, RCPageIndex) {
    RCPageRoot              = -1,
    RCPageHome              = 0,
    RCPageContacts          = 1,
    RCPageDiscover          = 2,
    RCPageMe                = 3,
    RCPageAppSettings       = 4,
    RCPageFriendProfile     = 5,
    RCPageGroupProfile      = 6,
    RCPageChat              = 100,
    RCPageMoments           = 101,
    RCPageAvatar            = 102,
    RCPageMomentsDetail     = 103,
    RCPageForward           = 104,
    RCPageHomePlugins       = 105,
    RCPageHomeQQ            = 106,
    RCPageEnterpriseProfile = 107,
    RCPageOtherFeatures     = 108,
    RCPageFavorites         = 109,
    RCPageService           = 110,
    RCPageAddFriend         = 111,
    RCPagePayment           = 112,
    RCPageRedPacket         = 113,
    RCPageRedRecipient      = 114,
    RCPageTransferPayee     = 115,
};

typedef NS_ENUM(NSInteger, RCAreaID) {
    RCAreaMeProfile = 0,
    RCAreaMeFunctions = 1,
    RCAreaMeSettings = 2,
    RCAreaHomeSearch = 3,
    RCAreaHomeDevice = 4,
    RCAreaHomePinned = 5,
    RCAreaHomeChats = 6,
    RCAreaContactsSearch = 7,
    RCAreaContactsEntries = 8,
    RCAreaContactsPeople = 9,
    RCAreaDiscover = 10,
    RCAreaAppSettingsSearch = 11,
    RCAreaAppSettingsGroups = 12,
    RCAreaAppSettingsChildren = 13,
    RCAreaFriendHeader = 14,
    RCAreaFriendGroups = 15,
    RCAreaFriendActions = 16,
    RCAreaGroupMembers = 17,
    RCAreaGroupGroups = 18,
    RCAreaFriendAlbum = 19,
    RCAreaFriendDetail = 20,
    RCAreaContactsChildSearch = 21,
    RCAreaContactsChildList = 22,
    RCAreaHomePlusMenu = 23,
    RCAreaHomeSearchEntered = 24,
    RCAreaContactsSearchEntered = 25,
    RCAreaAppSettingsSearchEntered = 26,
    RCAreaContactsChildSearchEntered = 27,
    RCAreaHomeSwipeMenu = 28,
    RCAreaFriendPermissions = 29,
    RCAreaGroupManagement = 30,
    RCAreaGroupNotifications = 31,
    RCAreaGroupChatBackground = 32,
    RCAreaEnterpriseHeader = 33,
    RCAreaEnterpriseMiddle = 34,
    RCAreaEnterpriseInfo = 35,
    RCAreaEnterpriseButtons = 36,
    RCAreaEnterpriseDetail = 37,
    RCAreaEnterprisePermissions = 38,
    RCAreaRedRecipientSearch = 39,
    RCAreaRedRecipientSearchEntered = 40,
    RCAreaRedRecipientList = 41,
    RCAreaTransferPayeeSearch = 42,
    RCAreaTransferPayeeSearchEntered = 43,
    RCAreaTransferPayeeList = 44,
    RCAreaCount = 45,
};

typedef NS_ENUM(NSInteger, RCChatCornerID) {
    RCChatCornerSticker = 0,
    RCChatCornerImage = 1,
    RCChatCornerVideo = 2,
    RCChatCornerMenu = 3,
    RCChatCornerFile = 4,
    RCChatCornerStickerPreview = 5,
    RCChatCornerAlbumPicker = 6,
    RCChatCornerBubble = 7,
    RCChatCornerReference = 8,
    RCChatCornerInputInner = 9,
    RCChatCornerInputOuter = 10,
    RCChatCornerVoiceTranscript = 11,
    RCChatCornerAvatar = 12,
    RCChatCornerPinned = 13,
    RCChatCornerStickerPreviewButtons = 14,
    RCChatCornerVoiceTranscriptPending = 15,
    RCChatCornerPinnedButton = 16,
    RCForwardCornerPreview = 17,
    RCForwardCornerInput = 18,
    RCForwardCornerButtons = 19,
    RCForwardCornerSearch = 20,
    RCForwardCornerRecent = 21,
    RCForwardCornerPinned = 22,
    RCForwardCornerOrdinary = 23,
    RCForwardCornerTop = 24,
    RCForwardCornerOtherApps = 25,
    RCChatCornerRecord = 26,
    RCChatCornerCount = 27,
};

typedef NS_ENUM(NSInteger, RCDepthTarget) {
    RCDepthHome = 0,
    RCDepthContacts = 1,
    RCDepthDiscover = 2,
    RCDepthMe = 3,
    RCDepthMomentsPost = 4,
};

#ifdef __cplusplus
extern "C" {
#endif

NSUserDefaults *RCDefaults(void);
void RCLoadPreferences(void);
void RCNotifyPreferencesChanged(void);
BOOL RCAuthAllowed(void);

// Area preferences (45 areas)
NSString *RCAreaIdentifier(RCAreaID area);
NSString *RCAreaTitle(RCAreaID area);
NSString *RCAreaDescription(RCAreaID area);
BOOL RCAreaEnabled(RCAreaID area);
double RCAreaRadius(RCAreaID area);
double RCAreaMargin(RCAreaID area);
void RCSetAreaPreference(RCAreaID area, NSString *field, id value);

// Page-level helpers
NSString *RCPageTitle(RCPageIndex page);
double RCCardSpacingForPage(RCPageIndex page);
void RCSetCardSpacingForPage(RCPageIndex page, double value);

// Chat & Forward corner preferences (27 items)
NSString *RCChatCornerIdentifier(RCChatCornerID cid);
NSString *RCChatCornerTitle(RCChatCornerID cid);
double RCChatCornerDefaultRadius(RCChatCornerID cid);
BOOL RCChatCornerEnabled(RCChatCornerID cid);
double RCChatCornerRadius(RCChatCornerID cid);
void RCSetChatCornerEnabled(RCChatCornerID cid, BOOL enabled);
void RCSetChatCornerRadius(RCChatCornerID cid, double radius);

// Record detail / forward card margins & special chat settings
double RCRecordMessageMargin(void);
double RCRecordMessageSpacing(void);
void RCSetRecordMessageParameter(NSString *field, double value);
double RCForwardCardMargin(RCChatCornerID cid);
void RCSetForwardCardMargin(RCChatCornerID cid, double value);
BOOL RCForwardHideBottom(void);
void RCSetForwardHideBottom(BOOL hidden);

// Avatar border
UIColor *RCAvatarBorderColor(BOOL isDark);
double RCAvatarBorderWidth(void);
void RCSetAvatarBorderColor(CGFloat r, CGFloat g, CGFloat b, CGFloat a, BOOL isDark);
void RCSetAvatarBorderWidth(double width);

// Contacts & Home options
BOOL RCHomePinnedHideFold(void);
void RCSetHomePinnedHideFold(BOOL hide);
BOOL RCContactsHideFloatingHeaders(void);
void RCSetContactsHideFloatingHeaders(BOOL hide);
BOOL RCContactsHideRightIndex(void);
void RCSetContactsHideRightIndex(BOOL hide);
BOOL RCContactsFooterTransparent(void);
void RCSetContactsFooterTransparent(BOOL transparent);

// Profile effects
BOOL RCProfileNavTransparentEnabled(void);
BOOL RCProfilePullBackgroundEnabled(void);
BOOL RCEnterpriseNavTransparentEnabled(void);
void RCSetProfileEffectPreference(NSString *field, id value);
void RCSetEnterpriseNavTransparent(BOOL enabled);

// Moments & Own Album
BOOL RCMomentsMediaEnabled(void);
double RCMomentsMediaRadius(void);
void RCSetMomentsMediaEnabled(BOOL enabled);
void RCSetMomentsMediaRadius(double radius);

BOOL RCMomentsPostEnabled(void);
double RCMomentsPostRadius(void);
double RCMomentsPostMargin(void);
double RCMomentsPostSpacing(void);
void RCSetMomentsPostPreference(NSString *field, id value);

BOOL RCMomentsExtraEnabled(NSInteger idx); // 0=menu, 1=reactions, 2=banner
double RCMomentsExtraRadius(NSInteger idx);
void RCSetMomentsExtraPreference(NSInteger idx, NSString *field, id value);

BOOL RCMomentsInputEnabled(void);
double RCMomentsInputRadius(void);
double RCMomentsInputTopRadius(void);
void RCSetMomentsInputPreference(NSString *field, id value);

BOOL RCMomentsDetailEnabled(void);
double RCMomentsDetailRadius(void);
double RCMomentsDetailMargin(void);
double RCMomentsDetailBottomPadding(void);
void RCSetMomentsDetailPreference(NSString *field, id value);

BOOL RCOwnAlbumEnabled(void);
void RCSetOwnAlbumEnabled(BOOL enabled);
double RCOwnAlbumRadius(void);
void RCSetOwnAlbumRadius(double radius);
BOOL RCOwnAlbumPartEnabled(NSInteger idx); // 0..10
double RCOwnAlbumPartRadius(NSInteger idx);
void RCSetOwnAlbumPartPreference(NSInteger idx, NSString *field, id value);

// Favorites / Service / AddFriend / Payment / RedPacket / Transfer
BOOL RCFavoritesEnabled(NSInteger idx); // 0=search,1=items,2=expanded,3=menu
double RCFavoritesRadius(NSInteger idx);
double RCFavoritesMargin(NSInteger idx);
void RCSetFavoritesPreference(NSInteger idx, NSString *field, id value);

BOOL RCServiceEnabled(NSInteger idx); // 0=home, 1=wallet
double RCServiceRadius(NSInteger idx);
double RCServiceMargin(NSInteger idx);
void RCSetServicePreference(NSInteger idx, NSString *field, id value);

BOOL RCAddFriendEnabled(NSInteger idx); // 0=search,1=searchEntered,2=functions,3=qrCode
double RCAddFriendRadius(NSInteger idx);
double RCAddFriendMargin(NSInteger idx);
void RCSetAddFriendPreference(NSInteger idx, NSString *field, id value);

BOOL RCPaymentEnabled(NSInteger idx); // 0=profile,1=main,2=search
double RCPaymentRadius(NSInteger idx);
double RCPaymentMargin(NSInteger idx);
void RCSetPaymentPreference(NSInteger idx, NSString *field, id value);

BOOL RCRedPacketEnabled(NSInteger idx); // 0=friend, 1=group
double RCRedPacketPageRadius(NSInteger idx);
double RCRedPacketKeyboardRadius(NSInteger idx);
void RCSetRedPacketPreference(NSInteger idx, NSString *field, id value);

BOOL RCRedKeyboardEnabled(void);
double RCRedKeyboardRadius(void);
void RCSetRedKeyboardPreference(NSString *field, id value);

BOOL RCTransferEnabled(void);
void RCSetTransferEnabled(BOOL enabled);
BOOL RCRedRecipientHideIndex(void);
void RCSetRedRecipientHideIndex(BOOL hide);
BOOL RCTransferPayeeHideIndex(void);
void RCSetTransferPayeeHideIndex(BOOL hide);

// Depth shadow
BOOL RCDepthEnabled(RCDepthTarget target);
BOOL RCDepthSkipDark(RCDepthTarget target);
void RCSetDepthEnabled(RCDepthTarget target, BOOL enabled);
void RCSetDepthSkipDark(RCDepthTarget target, BOOL skipDark);

// Other / Global / Home QQ / Plugins compat
BOOL RCDisableInterfaceSeparator(void);
void RCSetDisableInterfaceSeparator(BOOL disabled);
double RCGlobalRadius(void);
double RCGlobalMargin(void);
void RCApplyGlobalRadius(double radius);
void RCApplyGlobalMargin(double margin);

BOOL RCHomeQQEnabledAtLaunch(void);
BOOL RCHomeQQStoredEnabled(void);
void RCSetHomeQQStoredEnabled(BOOL enabled);
BOOL RCHomeQQNeedsRestart(void);
BOOL RCHomeQQTilesEnabled(void);
BOOL RCHomeQQChatsEnabled(void);
void RCSetHomeQQSubEnabled(BOOL isChats, BOOL enabled);
double RCHomeQQSpacing(void);
double RCHomeQQSearchSpacing(void);
void RCSetHomeQQSpacing(double v);
void RCSetHomeQQSearchSpacing(double v);
BOOL RCWeChatXGroupsCompatible(void);
void RCSetWeChatXGroupsCompatible(BOOL compat);
BOOL RCThemeBoxGroupsCompatible(void);
void RCSetThemeBoxGroupsCompatible(BOOL compat);
BOOL RCThemeBoxKeepBackground(void);
void RCSetThemeBoxKeepBackground(BOOL keep);
BOOL RCWCPulseGroupsCompatible(void);
void RCSetWCPulseGroupsCompatible(BOOL compat);
BOOL RCThemeBoxMiniProgramFixEnabled(void);
void RCSetThemeBoxMiniProgramFixEnabled(BOOL enabled);
BOOL RCThemeCompatibleForPage(RCPageIndex page);
void RCSetThemeCompatibleForPage(RCPageIndex page, BOOL enabled);

// Export / Import JSON
NSData *RCExportConfigurationJSON(NSError **error);
BOOL RCImportConfigurationFromURL(NSURL *url, NSString **errorMessage);

// Generic numeric read/write for UI fields
double RCNumericValueForKey(NSString *fullKey, double fallback);
void RCSetNumericValueForKey(NSString *fullKey, double value);

#ifdef __cplusplus
}
#endif

#endif
