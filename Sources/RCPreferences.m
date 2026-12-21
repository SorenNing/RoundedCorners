#import "RCPreferences.h"
#import <math.h>

NSString *const RCPreferencesSuiteName = @"com.ning.roundedcorners";
NSString *const RCPreferencesChangedNotification = @"com.ning.roundedcorners.preferencesChanged";

static BOOL gHomeQQAtLaunch = NO;
static BOOL gDisableSeparatorAtLaunch = NO;

static double RCClampDouble(double val, double minV, double maxV, double fallback) {
    if (isnan(val) || isinf(val)) return fallback;
    if (val < minV) return minV;
    if (val > maxV) return maxV;
    return val;
}

static NSString *RCDepthPrefix(RCDepthTarget target) {
    switch (target) {
        case RCDepthHome: return @"home";
        case RCDepthContacts: return @"contacts";
        case RCDepthDiscover: return @"discover";
        case RCDepthMe: return @"me";
        case RCDepthMomentsPost: return @"moments.post";
    }
    return @"home";
}

static NSString *RCOwnAlbumPartKey(NSInteger idx) {
    static NSArray<NSString *> *keys = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        keys = @[@"text", @"publish", @"privatePublish", @"menu", @"operateButton",
                 @"pinGuide", @"pinButton", @"likes", @"comments", @"inputInner", @"inputTop"];
    });
    if (idx < 0 || idx >= (NSInteger)keys.count) return @"text";
    return keys[idx];
}

static NSString *RCFavoritesPrefix(NSInteger idx) {
    static NSArray<NSString *> *keys = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        keys = @[@"search", @"items", @"expanded", @"menu"];
    });
    if (idx < 0 || idx >= (NSInteger)keys.count) return @"items";
    return keys[idx];
}

static NSString *RCServicePrefix(NSInteger idx) {
    return idx == 1 ? @"wallet" : @"home";
}

static NSString *RCAddFriendPrefix(NSInteger idx) {
    static NSArray<NSString *> *keys = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        keys = @[@"search", @"searchEntered", @"functions", @"qrCode"];
    });
    if (idx < 0 || idx >= (NSInteger)keys.count) return @"functions";
    return keys[idx];
}

static NSString *RCPaymentPrefix(NSInteger idx) {
    static NSArray<NSString *> *keys = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        keys = @[@"profile", @"main", @"search"];
    });
    if (idx < 0 || idx >= (NSInteger)keys.count) return @"main";
    return keys[idx];
}

static NSString *RCRedPacketPrefix(NSInteger idx) {
    return idx == 1 ? @"group" : @"friend";
}

static NSString *RCMomentsExtraPrefix(NSInteger idx) {
    static NSArray<NSString *> *keys = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        keys = @[@"moments.menu", @"moments.reactions", @"moments.banner"];
    });
    if (idx < 0 || idx >= (NSInteger)keys.count) return @"moments.menu";
    return keys[idx];
}

NSUserDefaults *RCDefaults(void) {
    static NSUserDefaults *defaults = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        defaults = [[NSUserDefaults alloc] initWithSuiteName:RCPreferencesSuiteName];
        if (!defaults) defaults = [NSUserDefaults standardUserDefaults];
    });
    return defaults;
}

void RCLoadPreferences(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSUserDefaults *d = RCDefaults();
        gHomeQQAtLaunch = [d boolForKey:@"homeQQ.enabled"];
        gDisableSeparatorAtLaunch = [d boolForKey:@"other.disableInterfaceSeparator"];
    });
}

void RCNotifyPreferencesChanged(void) {
    [RCDefaults() synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:RCPreferencesChangedNotification object:nil];
}

BOOL RCAuthAllowed(void) {
    return YES;
}

#pragma mark - Area Preferences (45 areas)

NSString *RCAreaIdentifier(RCAreaID area) {
    static NSArray<NSString *> *ids = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        ids = @[
            @"profile", @"functions", @"settings", @"homeSearch", @"homeDevice",
            @"homePinned", @"homeChats", @"contactsSearch", @"contactsEntries", @"contactsPeople",
            @"discover", @"appSettingsSearch", @"appSettingsGroups", @"appSettingsChildren", @"friendHeader",
            @"friendGroups", @"friendActions", @"groupMembers", @"groupGroups", @"friendAlbum",
            @"friendDetail", @"contactsChildSearch", @"contactsChildList", @"homePlusMenu", @"homeSearchEntered",
            @"contactsSearchEntered", @"appSettingsSearchEntered", @"contactsChildSearchEntered", @"homeSwipeMenu", @"friendPermissions",
            @"groupManagement", @"groupNotifications", @"groupChatBackground", @"enterpriseProfile.header", @"enterpriseProfile.middle",
            @"enterpriseProfile.info", @"enterpriseProfile.buttons", @"enterpriseProfile.detail", @"enterpriseProfile.permissions", @"redRecipient.search",
            @"redRecipient.searchEntered", @"redRecipient.list", @"transferPayee.search", @"transferPayee.searchEntered", @"transferPayee.list"
        ];
    });
    if (area < 0 || area >= (NSInteger)ids.count) return @"profile";
    return ids[area];
}

NSString *RCAreaTitle(RCAreaID area) {
    static NSArray<NSString *> *titles = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        titles = @[
            @"顶部资料", @"中间功能", @"底部设置", @"顶部搜索", @"分组/设备登录/收藏语录",
            @"置顶聊天", @"普通聊天", @"顶部搜索", @"顶部功能入口", @"联系人列表",
            @"启用发现页圆角", @"设置页搜索", @"设置首页分组", @"设置二级列表", @"顶部好友资料",
            @"朋友资料", @"底部操作按钮", @"群成员整体", @"群聊资料分组", @"朋友圈及附加资料",
            @"资料页详情圆角", @"二级页面搜索", @"二级页面列表", @"加号展开菜单圆角", @"搜索进入圆角",
            @"搜索进入圆角", @"搜索进入圆角", @"二级搜索进入圆角", @"左滑菜单圆角", @"设置权限圆角",
            @"群管理页面圆角", @"以下消息仍通知圆角", @"设置聊天背景圆角", @"顶部名字", @"中间资料",
            @"企业信息", @"底部按钮", @"朋友资料页", @"权限圆角", @"搜索框常态圆角",
            @"搜索框输入态圆角", @"成员列表分组圆角", @"收款方搜索框常态圆角", @"收款方搜索框输入态圆角", @"收款方列表分组圆角"
        ];
    });
    if (area < 0 || area >= (NSInteger)titles.count) return @"区域";
    return titles[area];
}

NSString *RCAreaDescription(RCAreaID area) {
    static NSArray<NSString *> *descs = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        descs = @[
            @"调整“我”页面顶部资料卡的圆角和边距。",
            @"将服务、收藏等功能按分组显示为圆角卡片。",
            @"调整“我”页面底部设置卡片的圆角和边距。",
            @"调整当前页面搜索入口的圆角和边距。",
            @"将主页相邻的分组栏、设备登录提示与收藏语录合为圆角卡片，缺少任意项时按剩余项显示，并与下方聊天保留卡片间距。",
            @"置顶聊天合为一张圆角卡片，与普通聊天之间保留主页卡片间距。",
            @"将普通聊天合为圆角卡片。",
            @"调整当前页面搜索入口的圆角和边距。",
            @"将新的朋友、群聊等顶部入口合为一张圆角卡片。",
            @"按分类将联系人显示为圆角卡片。",
            @"将发现页各组入口显示为圆角卡片。",
            @"调整当前页面搜索入口的圆角和边距。",
            @"将微信设置首页各组功能显示为圆角卡片。",
            @"调整个人资料、账号安全、聊天背景及服务通知管理等设置子页面的列表圆角和左右边距。",
            @"调整好友资料页顶部头像、昵称等资料卡的圆角和边距。",
            @"将备注、权限等朋友资料显示为独立圆角卡片。",
            @"调整发消息、音视频通话等底部按钮区域的圆角。",
            @"调整群成员区域的圆角背景，头像排列保持原样。",
            @"将群名称、公告等群资料按分组显示为圆角卡片。",
            @"将朋友圈及附加资料显示为圆角卡片。",
            @"调整朋友资料详情列表的圆角和左右边距。",
            @"调整通讯录二级页面搜索入口的圆角和边距。",
            @"调整通讯录二级页面列表的圆角和边距。",
            @"调整主页右上角加号菜单的圆角。",
            @"调整从本页进入搜索后的输入框圆角。",
            @"调整从本页进入搜索后的输入框圆角。",
            @"调整从本页进入搜索后的输入框圆角。",
            @"调整通讯录二级页面进入搜索后的输入框圆角。",
            @"调整微信主页及折叠列表中的左滑操作菜单圆角。",
            @"调整好友资料页中设置权限页面的分组圆角和左右边距。",
            @"调整群管理页面的分组圆角和左右边距。",
            @"调整以下消息仍通知页面的分组圆角和左右边距。",
            @"调整从群聊资料页进入的聊天背景页面圆角和左右边距。",
            @"将企业好友的头像、名字与企业名称显示为独立圆角卡片。",
            @"将朋友资料和朋友圈合为一张卡片。",
            @"将来源、企业、实名等企业信息合为一张卡片。",
            @"按当前联系人状态，将底部操作按钮显示为一张卡片。",
            @"调整企业朋友资料页的备注与权限、更多信息两组圆角和边距。",
            @"调整从企业朋友资料页进入的权限页面分组圆角和左右边距。",
            @"调整指定领取人尚未点击搜索时的搜索框圆角和左右边距。",
            @"调整指定领取人点进搜索后输入框的圆角。",
            @"指定领取人按字母分别显示为圆角卡片。",
            @"调整选择收款方页面尚未点击搜索时的搜索框圆角和左右边距。",
            @"调整选择收款方点进搜索后输入框的圆角。",
            @"选择收款方时按字母分别绘制成员卡片。"
        ];
    });
    if (area < 0 || area >= (NSInteger)descs.count) return @"";
    return descs[area];
}

BOOL RCAreaEnabled(RCAreaID area) {
    NSString *key = [NSString stringWithFormat:@"%@.%@", RCAreaIdentifier(area), @"enabled"];
    id val = [RCDefaults() objectForKey:key];
    if (val == nil) return YES;
    return [val boolValue];
}

double RCAreaRadius(RCAreaID area) {
    NSString *key = [NSString stringWithFormat:@"%@.%@", RCAreaIdentifier(area), @"radius"];
    id val = [RCDefaults() objectForKey:key];
    double fallback = (area == RCAreaMeProfile) ? 12.0 : 15.0;
    if (![val respondsToSelector:@selector(doubleValue)]) return fallback;
    return RCClampDouble([val doubleValue], 0.0, 100.0, fallback);
}

double RCAreaMargin(RCAreaID area) {
    NSString *key = [NSString stringWithFormat:@"%@.%@", RCAreaIdentifier(area), @"margin"];
    id val = [RCDefaults() objectForKey:key];
    double fallback = (area == RCAreaMeProfile) ? 16.0 : 12.0;
    if (![val respondsToSelector:@selector(doubleValue)]) return fallback;
    return RCClampDouble([val doubleValue], 0.0, 80.0, fallback);
}

void RCSetAreaPreference(RCAreaID area, NSString *field, id value) {
    if (!field.length) return;
    NSString *key = [NSString stringWithFormat:@"%@.%@", RCAreaIdentifier(area), field];
    if (value) [RCDefaults() setObject:value forKey:key];
    else [RCDefaults() removeObjectForKey:key];
    RCNotifyPreferencesChanged();
}

#pragma mark - Pages & Card Spacing

NSString *RCPageTitle(RCPageIndex page) {
    switch (page) {
        case RCPageRoot: return @"Rounded Corners";
        case RCPageHome: return @"微信主页";
        case RCPageContacts: return @"通讯录页";
        case RCPageDiscover: return @"发现页";
        case RCPageMe: return @"我的页面";
        case RCPageAppSettings: return @"微信设置页";
        case RCPageFriendProfile: return @"好友资料页";
        case RCPageGroupProfile: return @"群聊资料页";
        case RCPageChat: return @"聊天页圆角";
        case RCPageMoments: return @"朋友圈圆角";
        case RCPageAvatar: return @"头像圆角";
        case RCPageMomentsDetail: return @"朋友圈详情页圆角";
        case RCPageForward: return @"转发页面";
        case RCPageHomePlugins: return @"兼容其他插件";
        case RCPageHomeQQ: return @"WeChatX QQ 分组设置";
        case RCPageEnterpriseProfile: return @"企业好友资料页";
        case RCPageOtherFeatures: return @"其他功能";
        case RCPageFavorites: return @"收藏页圆角";
        case RCPageService: return @"服务页圆角";
        case RCPageAddFriend: return @"添加好友页面";
        case RCPagePayment: return @"微信支付页";
        case RCPageRedPacket: return @"红包转账页圆角";
        case RCPageRedRecipient: return @"专属红包";
        case RCPageTransferPayee: return @"选择收款方";
    }
    return @"Rounded Corners";
}

static NSString *RCCardSpacingKeyForPage(RCPageIndex page) {
    switch (page) {
        case RCPageHome: return @"home.cardSpacing";
        case RCPageContacts: return @"contacts.cardSpacing";
        case RCPageForward: return @"forward.cardSpacing";
        default: return nil;
    }
}

double RCCardSpacingForPage(RCPageIndex page) {
    NSString *key = RCCardSpacingKeyForPage(page);
    if (!key) return 10.0;
    id val = [RCDefaults() objectForKey:key];
    if (![val respondsToSelector:@selector(doubleValue)]) return 10.0;
    return RCClampDouble([val doubleValue], 0.0, 50.0, 10.0);
}

void RCSetCardSpacingForPage(RCPageIndex page, double value) {
    NSString *key = RCCardSpacingKeyForPage(page);
    if (!key) return;
    [RCDefaults() setDouble:RCClampDouble(value, 0.0, 50.0, 10.0) forKey:key];
    RCNotifyPreferencesChanged();
}

#pragma mark - Chat & Forward Corners (27 items)

NSString *RCChatCornerIdentifier(RCChatCornerID cid) {
    static NSArray<NSString *> *ids = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        ids = @[
            @"chat.sticker", @"chat.image", @"chat.video", @"chat.menu", @"chat.file",
            @"chat.stickerPreview", @"chat.albumPicker", @"chat.bubble", @"chat.reference",
            @"chat.inputInner", @"chat.inputOuter", @"chat.voiceTranscript", @"chat.avatar",
            @"chat.pinned", @"chat.stickerPreview.buttons", @"chat.voiceTranscript.pending",
            @"chat.pinned.button", @"forward.preview", @"forward.input", @"forward.buttons",
            @"forward.search", @"forward.recent", @"forward.pinned", @"forward.ordinary",
            @"forward.top", @"forward.otherApps", @"chat.record"
        ];
    });
    if (cid < 0 || cid >= (NSInteger)ids.count) return @"chat.bubble";
    return ids[cid];
}

NSString *RCChatCornerTitle(RCChatCornerID cid) {
    static NSArray<NSString *> *titles = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        titles = @[
            @"表情包圆角", @"图片圆角", @"视频圆角", @"长按菜单圆角", @"文件圆角",
            @"表情包预览圆角", @"相册选择圆角", @"聊天气泡圆角", @"引用消息圆角",
            @"输入框内圆角", @"输入框外圆角", @"语音转文字框圆角", @"头像圆角",
            @"置顶消息圆角", @"删除及发送按钮圆角", @"转换过程中圆角", @"移除置顶按钮圆角",
            @"转发预览圆角", @"预览内输入框", @"预览内取消和发送", @"搜索框圆角",
            @"最近转发圆角", @"最近聊天置顶圆角", @"最近聊天普通会话圆角", @"顶部两边圆角",
            @"转到其他应用圆角", @"合并消息圆角"
        ];
    });
    if (cid < 0 || cid >= (NSInteger)titles.count) return @"圆角";
    return titles[cid];
}

double RCChatCornerDefaultRadius(RCChatCornerID cid) {
    switch (cid) {
        case RCChatCornerBubble: return 18.0;
        case RCChatCornerInputInner: return 18.0;
        case RCChatCornerInputOuter: return 24.0;
        case RCChatCornerAvatar: return 100.0; // percentage: 0 square, 100 circle
        default: return 15.0;
    }
}

BOOL RCChatCornerEnabled(RCChatCornerID cid) {
    NSString *key = [NSString stringWithFormat:@"%@.enabled", RCChatCornerIdentifier(cid)];
    id val = [RCDefaults() objectForKey:key];
    if (val == nil) return YES;
    return [val boolValue];
}

double RCChatCornerRadius(RCChatCornerID cid) {
    NSString *idStr = RCChatCornerIdentifier(cid);
    NSString *key = (cid == RCChatCornerStickerPreviewButtons ||
                     cid == RCChatCornerVoiceTranscriptPending ||
                     cid == RCChatCornerPinnedButton)
        ? [NSString stringWithFormat:@"%@.radius", idStr]
        : [NSString stringWithFormat:@"%@.radius", idStr];
    id val = [RCDefaults() objectForKey:key];
    double defVal = RCChatCornerDefaultRadius(cid);
    double maxVal = (cid == RCChatCornerAvatar) ? 100.0 : 80.0;
    if (![val respondsToSelector:@selector(doubleValue)]) return defVal;
    return RCClampDouble([val doubleValue], 0.0, maxVal, defVal);
}

void RCSetChatCornerEnabled(RCChatCornerID cid, BOOL enabled) {
    NSString *key = [NSString stringWithFormat:@"%@.enabled", RCChatCornerIdentifier(cid)];
    [RCDefaults() setBool:enabled forKey:key];
    RCNotifyPreferencesChanged();
}

void RCSetChatCornerRadius(RCChatCornerID cid, double radius) {
    NSString *key = [NSString stringWithFormat:@"%@.radius", RCChatCornerIdentifier(cid)];
    double maxVal = (cid == RCChatCornerAvatar) ? 100.0 : 80.0;
    [RCDefaults() setDouble:RCClampDouble(radius, 0.0, maxVal, RCChatCornerDefaultRadius(cid)) forKey:key];
    RCNotifyPreferencesChanged();
}

double RCRecordMessageMargin(void) {
    id val = [RCDefaults() objectForKey:@"chat.record.margin"];
    return [val respondsToSelector:@selector(doubleValue)] ? RCClampDouble([val doubleValue], 0.0, 80.0, 15.0) : 15.0;
}

double RCRecordMessageSpacing(void) {
    id val = [RCDefaults() objectForKey:@"chat.record.spacing"];
    return [val respondsToSelector:@selector(doubleValue)] ? RCClampDouble([val doubleValue], 0.0, 50.0, 10.0) : 10.0;
}

void RCSetRecordMessageParameter(NSString *field, double value) {
    if (!field.length) return;
    NSString *key = [@"chat.record." stringByAppendingString:field];
    [RCDefaults() setDouble:RCClampDouble(value, 0.0, 80.0, 15.0) forKey:key];
    RCNotifyPreferencesChanged();
}

double RCForwardCardMargin(RCChatCornerID cid) {
    NSString *key = [NSString stringWithFormat:@"%@.margin", RCChatCornerIdentifier(cid)];
    id val = [RCDefaults() objectForKey:key];
    return [val respondsToSelector:@selector(doubleValue)] ? RCClampDouble([val doubleValue], 0.0, 80.0, 15.0) : 15.0;
}

void RCSetForwardCardMargin(RCChatCornerID cid, double value) {
    NSString *key = [NSString stringWithFormat:@"%@.margin", RCChatCornerIdentifier(cid)];
    [RCDefaults() setDouble:RCClampDouble(value, 0.0, 80.0, 15.0) forKey:key];
    RCNotifyPreferencesChanged();
}

BOOL RCForwardHideBottom(void) {
    return [RCDefaults() boolForKey:@"forward.hideBottom"];
}

void RCSetForwardHideBottom(BOOL hidden) {
    [RCDefaults() setBool:hidden forKey:@"forward.hideBottom"];
    RCNotifyPreferencesChanged();
}

#pragma mark - Avatar Border

UIColor *RCAvatarBorderColor(BOOL isDark) {
    NSString *key = isDark ? @"chat.avatar.borderDark" : @"chat.avatar.borderLight";
    NSDictionary *dict = [RCDefaults() dictionaryForKey:key];
    if ([dict isKindOfClass:[NSDictionary class]] && dict[@"red"]) {
        CGFloat r = [dict[@"red"] doubleValue];
        CGFloat g = [dict[@"green"] doubleValue];
        CGFloat b = [dict[@"blue"] doubleValue];
        CGFloat a = dict[@"alpha"] ? [dict[@"alpha"] doubleValue] : 1.0;
        return [UIColor colorWithRed:r green:g blue:b alpha:a];
    }
    return isDark ? [UIColor colorWithWhite:1.0 alpha:0.25] : [UIColor colorWithWhite:0.0 alpha:0.12];
}

double RCAvatarBorderWidth(void) {
    id val = [RCDefaults() objectForKey:@"chat.avatar.borderWidth"];
    return [val respondsToSelector:@selector(doubleValue)] ? RCClampDouble([val doubleValue], 0.0, 10.0, 0.0) : 0.0;
}

void RCSetAvatarBorderColor(CGFloat r, CGFloat g, CGFloat b, CGFloat a, BOOL isDark) {
    NSString *key = isDark ? @"chat.avatar.borderDark" : @"chat.avatar.borderLight";
    [RCDefaults() setObject:@{@"red": @(r), @"green": @(g), @"blue": @(b), @"alpha": @(a)} forKey:key];
    RCNotifyPreferencesChanged();
}

void RCSetAvatarBorderWidth(double width) {
    [RCDefaults() setDouble:RCClampDouble(width, 0.0, 10.0, 0.0) forKey:@"chat.avatar.borderWidth"];
    RCNotifyPreferencesChanged();
}

#pragma mark - Contacts / Home / Profile Effects

BOOL RCHomePinnedHideFold(void) { return [RCDefaults() boolForKey:@"homePinned.hideFold"]; }
void RCSetHomePinnedHideFold(BOOL hide) { [RCDefaults() setBool:hide forKey:@"homePinned.hideFold"]; RCNotifyPreferencesChanged(); }

BOOL RCContactsHideFloatingHeaders(void) { return [RCDefaults() boolForKey:@"contacts.hideFloatingHeaders"]; }
void RCSetContactsHideFloatingHeaders(BOOL hide) { [RCDefaults() setBool:hide forKey:@"contacts.hideFloatingHeaders"]; RCNotifyPreferencesChanged(); }

BOOL RCContactsHideRightIndex(void) { return [RCDefaults() boolForKey:@"contacts.hideRightIndex"]; }
void RCSetContactsHideRightIndex(BOOL hide) { [RCDefaults() setBool:hide forKey:@"contacts.hideRightIndex"]; RCNotifyPreferencesChanged(); }

BOOL RCContactsFooterTransparent(void) {
    id v = [RCDefaults() objectForKey:@"contacts.footerTransparent"];
    return v ? [v boolValue] : YES;
}
void RCSetContactsFooterTransparent(BOOL transparent) { [RCDefaults() setBool:transparent forKey:@"contacts.footerTransparent"]; RCNotifyPreferencesChanged(); }

BOOL RCProfileNavTransparentEnabled(void) { return [RCDefaults() boolForKey:@"profileEffects.navigationTransparentEnabled"]; }
BOOL RCProfilePullBackgroundEnabled(void) { return [RCDefaults() boolForKey:@"profileEffects.pullBackgroundEnabled"]; }
BOOL RCEnterpriseNavTransparentEnabled(void) { return [RCDefaults() boolForKey:@"enterpriseProfile.navigationTransparentEnabled"]; }

void RCSetProfileEffectPreference(NSString *field, id value) {
    if (!field.length) return;
    [RCDefaults() setObject:value forKey:[@"profileEffects." stringByAppendingString:field]];
    RCNotifyPreferencesChanged();
}

void RCSetEnterpriseNavTransparent(BOOL enabled) {
    [RCDefaults() setBool:enabled forKey:@"enterpriseProfile.navigationTransparentEnabled"];
    RCNotifyPreferencesChanged();
}

#pragma mark - Moments & Own Album

BOOL RCMomentsMediaEnabled(void) {
    id v = [RCDefaults() objectForKey:@"moments.enabled"];
    return v ? [v boolValue] : YES;
}
double RCMomentsMediaRadius(void) {
    id v = [RCDefaults() objectForKey:@"moments.radius"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 50.0, 12.0) : 12.0;
}
void RCSetMomentsMediaEnabled(BOOL enabled) { [RCDefaults() setBool:enabled forKey:@"moments.enabled"]; RCNotifyPreferencesChanged(); }
void RCSetMomentsMediaRadius(double radius) { [RCDefaults() setDouble:RCClampDouble(radius, 0.0, 50.0, 12.0) forKey:@"moments.radius"]; RCNotifyPreferencesChanged(); }

BOOL RCMomentsPostEnabled(void) {
    id v = [RCDefaults() objectForKey:@"moments.post.enabled"];
    return v ? [v boolValue] : YES;
}
double RCMomentsPostRadius(void) {
    id v = [RCDefaults() objectForKey:@"moments.post.radius"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 15.0) : 15.0;
}
double RCMomentsPostMargin(void) {
    id v = [RCDefaults() objectForKey:@"moments.post.margin"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 50.0, 12.0) : 12.0;
}
double RCMomentsPostSpacing(void) {
    id v = [RCDefaults() objectForKey:@"moments.post.spacing"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 50.0, 10.0) : 10.0;
}
void RCSetMomentsPostPreference(NSString *field, id value) {
    if (!field.length) return;
    [RCDefaults() setObject:value forKey:[@"moments.post." stringByAppendingString:field]];
    RCNotifyPreferencesChanged();
}

BOOL RCMomentsExtraEnabled(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[RCMomentsExtraPrefix(idx) stringByAppendingString:@".enabled"]];
    return v ? [v boolValue] : YES;
}
double RCMomentsExtraRadius(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[RCMomentsExtraPrefix(idx) stringByAppendingString:@".radius"]];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 50.0, 15.0) : 15.0;
}
void RCSetMomentsExtraPreference(NSInteger idx, NSString *field, id value) {
    if (!field.length) return;
    [RCDefaults() setObject:value forKey:[NSString stringWithFormat:@"%@.%@", RCMomentsExtraPrefix(idx), field]];
    RCNotifyPreferencesChanged();
}

BOOL RCMomentsInputEnabled(void) {
    id v = [RCDefaults() objectForKey:@"moments.input.enabled"];
    return v ? [v boolValue] : YES;
}
double RCMomentsInputRadius(void) {
    id v = [RCDefaults() objectForKey:@"moments.input.inputRadius"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 50.0, 20.0) : 20.0;
}
double RCMomentsInputTopRadius(void) {
    id v = [RCDefaults() objectForKey:@"moments.input.topRadius"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 50.0, 24.0) : 24.0;
}
void RCSetMomentsInputPreference(NSString *field, id value) {
    if (!field.length) return;
    [RCDefaults() setObject:value forKey:[@"moments.input." stringByAppendingString:field]];
    RCNotifyPreferencesChanged();
}

BOOL RCMomentsDetailEnabled(void) {
    id v = [RCDefaults() objectForKey:@"moments.detail.enabled"];
    return v ? [v boolValue] : YES;
}
double RCMomentsDetailRadius(void) {
    id v = [RCDefaults() objectForKey:@"moments.detail.radius"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 15.0) : 15.0;
}
double RCMomentsDetailMargin(void) {
    id v = [RCDefaults() objectForKey:@"moments.detail.margin"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 50.0, 12.0) : 12.0;
}
double RCMomentsDetailBottomPadding(void) {
    id v = [RCDefaults() objectForKey:@"moments.detail.bottomPadding"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 80.0, 16.0) : 16.0;
}
void RCSetMomentsDetailPreference(NSString *field, id value) {
    if (!field.length) return;
    [RCDefaults() setObject:value forKey:[@"moments.detail." stringByAppendingString:field]];
    RCNotifyPreferencesChanged();
}

BOOL RCOwnAlbumEnabled(void) {
    id v = [RCDefaults() objectForKey:@"moments.ownAlbum.enabled"];
    return v ? [v boolValue] : YES;
}
void RCSetOwnAlbumEnabled(BOOL enabled) { [RCDefaults() setBool:enabled forKey:@"moments.ownAlbum.enabled"]; RCNotifyPreferencesChanged(); }
double RCOwnAlbumRadius(void) {
    id v = [RCDefaults() objectForKey:@"moments.ownAlbum.radius"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 15.0) : 15.0;
}
void RCSetOwnAlbumRadius(double radius) { [RCDefaults() setDouble:RCClampDouble(radius, 0.0, 60.0, 15.0) forKey:@"moments.ownAlbum.radius"]; RCNotifyPreferencesChanged(); }

BOOL RCOwnAlbumPartEnabled(NSInteger idx) {
    if (!RCOwnAlbumEnabled()) return NO;
    NSString *key = [NSString stringWithFormat:@"moments.ownAlbum.%@.enabled", RCOwnAlbumPartKey(idx)];
    id v = [RCDefaults() objectForKey:key];
    return v ? [v boolValue] : YES;
}
double RCOwnAlbumPartRadius(NSInteger idx) {
    NSString *key = [NSString stringWithFormat:@"moments.ownAlbum.%@.radius", RCOwnAlbumPartKey(idx)];
    id v = [RCDefaults() objectForKey:key];
    double fallback = (idx == 10) ? 24.0 : 15.0;
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, fallback) : fallback;
}
void RCSetOwnAlbumPartPreference(NSInteger idx, NSString *field, id value) {
    if (!field.length) return;
    NSString *key = [NSString stringWithFormat:@"moments.ownAlbum.%@.%@", RCOwnAlbumPartKey(idx), field];
    [RCDefaults() setObject:value forKey:key];
    RCNotifyPreferencesChanged();
}

#pragma mark - Favorites / Service / AddFriend / Payment / RedPacket / Transfer

BOOL RCFavoritesEnabled(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"favorites.%@.enabled", RCFavoritesPrefix(idx)]];
    return v ? [v boolValue] : YES;
}
double RCFavoritesRadius(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"favorites.%@.radius", RCFavoritesPrefix(idx)]];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 15.0) : 15.0;
}
double RCFavoritesMargin(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"favorites.%@.margin", RCFavoritesPrefix(idx)]];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 12.0) : 12.0;
}
void RCSetFavoritesPreference(NSInteger idx, NSString *field, id value) {
    [RCDefaults() setObject:value forKey:[NSString stringWithFormat:@"favorites.%@.%@", RCFavoritesPrefix(idx), field]];
    RCNotifyPreferencesChanged();
}

BOOL RCServiceEnabled(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"service.%@.enabled", RCServicePrefix(idx)]];
    return v ? [v boolValue] : YES;
}
double RCServiceRadius(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"service.%@.radius", RCServicePrefix(idx)]];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 15.0) : 15.0;
}
double RCServiceMargin(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"service.%@.margin", RCServicePrefix(idx)]];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 12.0) : 12.0;
}
void RCSetServicePreference(NSInteger idx, NSString *field, id value) {
    [RCDefaults() setObject:value forKey:[NSString stringWithFormat:@"service.%@.%@", RCServicePrefix(idx), field]];
    RCNotifyPreferencesChanged();
}

BOOL RCAddFriendEnabled(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"addFriend.%@.enabled", RCAddFriendPrefix(idx)]];
    return v ? [v boolValue] : YES;
}
double RCAddFriendRadius(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"addFriend.%@.radius", RCAddFriendPrefix(idx)]];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 15.0) : 15.0;
}
double RCAddFriendMargin(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"addFriend.%@.margin", RCAddFriendPrefix(idx)]];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 10.0) : 10.0;
}
void RCSetAddFriendPreference(NSInteger idx, NSString *field, id value) {
    [RCDefaults() setObject:value forKey:[NSString stringWithFormat:@"addFriend.%@.%@", RCAddFriendPrefix(idx), field]];
    RCNotifyPreferencesChanged();
}

BOOL RCPaymentEnabled(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"payment.%@.enabled", RCPaymentPrefix(idx)]];
    return v ? [v boolValue] : YES;
}
double RCPaymentRadius(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"payment.%@.radius", RCPaymentPrefix(idx)]];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 15.0) : 15.0;
}
double RCPaymentMargin(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"payment.%@.margin", RCPaymentPrefix(idx)]];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 15.0) : 15.0;
}
void RCSetPaymentPreference(NSInteger idx, NSString *field, id value) {
    [RCDefaults() setObject:value forKey:[NSString stringWithFormat:@"payment.%@.%@", RCPaymentPrefix(idx), field]];
    RCNotifyPreferencesChanged();
}

BOOL RCRedPacketEnabled(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"redPacket.%@.enabled", RCRedPacketPrefix(idx)]];
    return v ? [v boolValue] : YES;
}
double RCRedPacketPageRadius(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"redPacket.%@.pageRadius", RCRedPacketPrefix(idx)]];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 15.0) : 15.0;
}
double RCRedPacketKeyboardRadius(NSInteger idx) {
    id v = [RCDefaults() objectForKey:[NSString stringWithFormat:@"redPacket.%@.keyboardRadius", RCRedPacketPrefix(idx)]];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 60.0, 15.0) : 15.0;
}
void RCSetRedPacketPreference(NSInteger idx, NSString *field, id value) {
    [RCDefaults() setObject:value forKey:[NSString stringWithFormat:@"redPacket.%@.%@", RCRedPacketPrefix(idx), field]];
    RCNotifyPreferencesChanged();
}

BOOL RCRedKeyboardEnabled(void) {
    id v = [RCDefaults() objectForKey:@"redPacket.keyboard.enabled"];
    return v ? [v boolValue] : YES;
}
double RCRedKeyboardRadius(void) {
    id v = [RCDefaults() objectForKey:@"redPacket.keyboard.radius"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 40.0, 12.0) : 12.0;
}
void RCSetRedKeyboardPreference(NSString *field, id value) {
    [RCDefaults() setObject:value forKey:[@"redPacket.keyboard." stringByAppendingString:field]];
    RCNotifyPreferencesChanged();
}

BOOL RCTransferEnabled(void) {
    id v = [RCDefaults() objectForKey:@"transfer.enabled"];
    return v ? [v boolValue] : YES;
}
void RCSetTransferEnabled(BOOL enabled) { [RCDefaults() setBool:enabled forKey:@"transfer.enabled"]; RCNotifyPreferencesChanged(); }
BOOL RCRedRecipientHideIndex(void) { return [RCDefaults() boolForKey:@"redRecipient.hideIndex"]; }
void RCSetRedRecipientHideIndex(BOOL hide) { [RCDefaults() setBool:hide forKey:@"redRecipient.hideIndex"]; RCNotifyPreferencesChanged(); }
BOOL RCTransferPayeeHideIndex(void) { return [RCDefaults() boolForKey:@"transferPayee.hideIndex"]; }
void RCSetTransferPayeeHideIndex(BOOL hide) { [RCDefaults() setBool:hide forKey:@"transferPayee.hideIndex"]; RCNotifyPreferencesChanged(); }

#pragma mark - Depth Shadow

BOOL RCDepthEnabled(RCDepthTarget target) {
    return [RCDefaults() boolForKey:[NSString stringWithFormat:@"%@.depthShadowEnabled", RCDepthPrefix(target)]];
}
BOOL RCDepthSkipDark(RCDepthTarget target) {
    return [RCDefaults() boolForKey:[NSString stringWithFormat:@"%@.depthShadowSkipDark", RCDepthPrefix(target)]];
}
void RCSetDepthEnabled(RCDepthTarget target, BOOL enabled) {
    [RCDefaults() setBool:enabled forKey:[NSString stringWithFormat:@"%@.depthShadowEnabled", RCDepthPrefix(target)]];
    RCNotifyPreferencesChanged();
}
void RCSetDepthSkipDark(RCDepthTarget target, BOOL skipDark) {
    [RCDefaults() setBool:skipDark forKey:[NSString stringWithFormat:@"%@.depthShadowSkipDark", RCDepthPrefix(target)]];
    RCNotifyPreferencesChanged();
}

#pragma mark - Other / Global / HomeQQ / Compat

BOOL RCDisableInterfaceSeparator(void) { return gDisableSeparatorAtLaunch; }
void RCSetDisableInterfaceSeparator(BOOL disabled) {
    [RCDefaults() setBool:disabled forKey:@"other.disableInterfaceSeparator"];
    RCNotifyPreferencesChanged();
}

double RCGlobalRadius(void) {
    id v = [RCDefaults() objectForKey:@"other.globalRadius"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 100.0, 15.0) : 15.0;
}
double RCGlobalMargin(void) {
    id v = [RCDefaults() objectForKey:@"other.globalMargin"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 80.0, 12.0) : 12.0;
}

void RCApplyGlobalRadius(double radius) {
    double r = RCClampDouble(radius, 0.0, 100.0, 15.0);
    NSUserDefaults *d = RCDefaults();
    [d setDouble:r forKey:@"other.globalRadius"];
    for (NSInteger a = 0; a < RCAreaCount; a++) {
        [d setDouble:r forKey:[NSString stringWithFormat:@"%@.radius", RCAreaIdentifier((RCAreaID)a)]];
    }
    for (NSInteger c = 0; c < RCChatCornerCount; c++) {
        if (c == RCChatCornerAvatar) continue;
        [d setDouble:MIN(r, 80.0) forKey:[NSString stringWithFormat:@"%@.radius", RCChatCornerIdentifier((RCChatCornerID)c)]];
    }
    [d setDouble:MIN(r, 50.0) forKey:@"moments.radius"];
    [d setDouble:MIN(r, 60.0) forKey:@"moments.post.radius"];
    [d setDouble:MIN(r, 60.0) forKey:@"moments.detail.radius"];
    [d setDouble:MIN(r, 60.0) forKey:@"moments.ownAlbum.radius"];
    [d setDouble:MIN(r, 50.0) forKey:@"moments.input.inputRadius"];
    [d setDouble:MIN(r, 50.0) forKey:@"moments.input.topRadius"];
    for (NSInteger i = 0; i < 3; i++) [d setDouble:MIN(r, 50.0) forKey:[NSString stringWithFormat:@"%@.radius", RCMomentsExtraPrefix(i)]];
    for (NSInteger i = 0; i < 11; i++) [d setDouble:MIN(r, 60.0) forKey:[NSString stringWithFormat:@"moments.ownAlbum.%@.radius", RCOwnAlbumPartKey(i)]];
    for (NSInteger i = 0; i < 4; i++) [d setDouble:MIN(r, 60.0) forKey:[NSString stringWithFormat:@"favorites.%@.radius", RCFavoritesPrefix(i)]];
    for (NSInteger i = 0; i < 2; i++) [d setDouble:MIN(r, 60.0) forKey:[NSString stringWithFormat:@"service.%@.radius", RCServicePrefix(i)]];
    for (NSInteger i = 0; i < 4; i++) [d setDouble:MIN(r, 60.0) forKey:[NSString stringWithFormat:@"addFriend.%@.radius", RCAddFriendPrefix(i)]];
    for (NSInteger i = 0; i < 3; i++) [d setDouble:MIN(r, 60.0) forKey:[NSString stringWithFormat:@"payment.%@.radius", RCPaymentPrefix(i)]];
    [d setDouble:MIN(r, 40.0) forKey:@"redPacket.keyboard.radius"];
    RCNotifyPreferencesChanged();
}

void RCApplyGlobalMargin(double margin) {
    double m = RCClampDouble(margin, 0.0, 80.0, 12.0);
    NSUserDefaults *d = RCDefaults();
    [d setDouble:m forKey:@"other.globalMargin"];
    for (NSInteger a = 0; a < RCAreaCount; a++) {
        [d setDouble:m forKey:[NSString stringWithFormat:@"%@.margin", RCAreaIdentifier((RCAreaID)a)]];
    }
    [d setDouble:m forKey:@"chat.record.margin"];
    [d setDouble:m forKey:@"forward.recent.margin"];
    [d setDouble:m forKey:@"forward.pinned.margin"];
    [d setDouble:m forKey:@"forward.ordinary.margin"];
    [d setDouble:MIN(m, 50.0) forKey:@"moments.post.margin"];
    [d setDouble:MIN(m, 50.0) forKey:@"moments.detail.margin"];
    [d setDouble:MIN(m, 60.0) forKey:@"favorites.items.margin"];
    [d setDouble:MIN(m, 60.0) forKey:@"service.wallet.margin"];
    [d setDouble:MIN(m, 60.0) forKey:@"addFriend.functions.margin"];
    [d setDouble:MIN(m, 60.0) forKey:@"payment.profile.margin"];
    RCNotifyPreferencesChanged();
}

BOOL RCHomeQQEnabledAtLaunch(void) { return gHomeQQAtLaunch; }
BOOL RCHomeQQStoredEnabled(void) { return [RCDefaults() boolForKey:@"homeQQ.enabled"]; }
void RCSetHomeQQStoredEnabled(BOOL enabled) { [RCDefaults() setBool:enabled forKey:@"homeQQ.enabled"]; RCNotifyPreferencesChanged(); }
BOOL RCHomeQQNeedsRestart(void) { return RCHomeQQStoredEnabled() != RCHomeQQEnabledAtLaunch(); }
BOOL RCHomeQQTilesEnabled(void) { return [RCDefaults() boolForKey:@"homeQQ.titles.enabled"]; }
BOOL RCHomeQQChatsEnabled(void) {
    id v = [RCDefaults() objectForKey:@"homeQQ.chats.enabled"];
    return v ? [v boolValue] : YES;
}
void RCSetHomeQQSubEnabled(BOOL isChats, BOOL enabled) {
    [RCDefaults() setBool:enabled forKey:isChats ? @"homeQQ.chats.enabled" : @"homeQQ.titles.enabled"];
    RCNotifyPreferencesChanged();
}
double RCHomeQQSpacing(void) {
    id v = [RCDefaults() objectForKey:@"homeQQ.spacing"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 50.0, 10.0) : 10.0;
}
double RCHomeQQSearchSpacing(void) {
    id v = [RCDefaults() objectForKey:@"homeQQ.searchSpacing"];
    return [v respondsToSelector:@selector(doubleValue)] ? RCClampDouble([v doubleValue], 0.0, 50.0, 10.0) : 10.0;
}
void RCSetHomeQQSpacing(double v) { [RCDefaults() setDouble:RCClampDouble(v, 0.0, 50.0, 10.0) forKey:@"homeQQ.spacing"]; RCNotifyPreferencesChanged(); }
void RCSetHomeQQSearchSpacing(double v) { [RCDefaults() setDouble:RCClampDouble(v, 0.0, 50.0, 10.0) forKey:@"homeQQ.searchSpacing"]; RCNotifyPreferencesChanged(); }

BOOL RCWeChatXGroupsCompatible(void) { return [RCDefaults() boolForKey:@"homeDevice.wechatXGroupsCompatible"]; }
void RCSetWeChatXGroupsCompatible(BOOL compat) { [RCDefaults() setBool:compat forKey:@"homeDevice.wechatXGroupsCompatible"]; RCNotifyPreferencesChanged(); }
BOOL RCThemeBoxGroupsCompatible(void) { return [RCDefaults() boolForKey:@"homeDevice.themeBoxGroupsCompatible"]; }
void RCSetThemeBoxGroupsCompatible(BOOL compat) { [RCDefaults() setBool:compat forKey:@"homeDevice.themeBoxGroupsCompatible"]; RCNotifyPreferencesChanged(); }
BOOL RCThemeBoxKeepBackground(void) { return [RCDefaults() boolForKey:@"homeDevice.themeBoxKeepBackground"]; }
void RCSetThemeBoxKeepBackground(BOOL keep) { [RCDefaults() setBool:keep forKey:@"homeDevice.themeBoxKeepBackground"]; RCNotifyPreferencesChanged(); }
BOOL RCWCPulseGroupsCompatible(void) { return [RCDefaults() boolForKey:@"homeDevice.wcPulseGroupsCompatible"]; }
void RCSetWCPulseGroupsCompatible(BOOL compat) { [RCDefaults() setBool:compat forKey:@"homeDevice.wcPulseGroupsCompatible"]; RCNotifyPreferencesChanged(); }
BOOL RCThemeBoxMiniProgramFixEnabled(void) { return [RCDefaults() boolForKey:@"home.themeBoxMiniProgramFixEnabled"]; }
void RCSetThemeBoxMiniProgramFixEnabled(BOOL enabled) { [RCDefaults() setBool:enabled forKey:@"home.themeBoxMiniProgramFixEnabled"]; RCNotifyPreferencesChanged(); }

BOOL RCThemeCompatibleForPage(RCPageIndex page) {
    NSString *key = [NSString stringWithFormat:@"page.%ld.themeCompatible", (long)page];
    return [RCDefaults() boolForKey:key];
}
void RCSetThemeCompatibleForPage(RCPageIndex page, BOOL enabled) {
    NSString *key = [NSString stringWithFormat:@"page.%ld.themeCompatible", (long)page];
    [RCDefaults() setBool:enabled forKey:key];
    RCNotifyPreferencesChanged();
}

#pragma mark - Generic Field Access

double RCNumericValueForKey(NSString *fullKey, double fallback) {
    if (!fullKey.length) return fallback;
    id val = [RCDefaults() objectForKey:fullKey];
    if ([val respondsToSelector:@selector(doubleValue)]) return [val doubleValue];
    return fallback;
}

void RCSetNumericValueForKey(NSString *fullKey, double value) {
    if (!fullKey.length) return;
    [RCDefaults() setDouble:value forKey:fullKey];
    RCNotifyPreferencesChanged();
}

#pragma mark - Export / Import JSON

NSData *RCExportConfigurationJSON(NSError **error) {
    NSMutableDictionary *settings = [NSMutableDictionary dictionary];
    NSDictionary *all = [RCDefaults() dictionaryRepresentation];
    for (NSString *k in all) {
        if ([k hasPrefix:@"ui.expanded."]) continue;
        id v = all[k];
        if ([v isKindOfClass:[NSString class]] || [v isKindOfClass:[NSNumber class]] || [v isKindOfClass:[NSDictionary class]]) {
            settings[k] = v;
        }
    }
    NSDictionary *payload = @{
        @"schema": @"com.ning.roundedcorners.configuration",
        @"version": @"1.0",
        @"settings": settings
    };
    return [NSJSONSerialization dataWithJSONObject:payload options:NSJSONWritingPrettyPrinted error:error];
}

BOOL RCImportConfigurationFromURL(NSURL *url, NSString **errorMessage) {
    if (!url) {
        if (errorMessage) *errorMessage = @"配置文件路径无效。";
        return NO;
    }
    BOOL secured = [url startAccessingSecurityScopedResource];
    NSError *readErr = nil;
    NSData *data = [NSData dataWithContentsOfURL:url options:0 error:&readErr];
    if (secured) [url stopAccessingSecurityScopedResource];
    if (!data || data.length == 0 || data.length > 1024 * 1024) {
        if (errorMessage) *errorMessage = @"配置文件为空或过大。";
        return NO;
    }
    NSError *jsonErr = nil;
    id obj = [NSJSONSerialization JSONObjectWithData:data options:0 error:&jsonErr];
    if (![obj isKindOfClass:[NSDictionary class]]) {
        if (errorMessage) *errorMessage = @"配置文件不是有效的 JSON，可能内容已损坏。";
        return NO;
    }
    NSDictionary *root = (NSDictionary *)obj;
    NSString *schema = root[@"schema"];
    if (schema && ![schema isEqualToString:@"com.ning.roundedcorners.configuration"] &&
        ![schema isEqualToString:@"com.wkk.wechatmecorners.configuration"]) {
        if (errorMessage) *errorMessage = @"请选择 Rounded Corners 或 WCurve 导出的配置文件。";
        return NO;
    }
    NSDictionary *settings = [root[@"settings"] isKindOfClass:[NSDictionary class]] ? root[@"settings"] : root;
    NSUserDefaults *d = RCDefaults();
    for (NSString *k in settings) {
        if (![k isKindOfClass:[NSString class]] || [k isEqualToString:@"schema"] || [k isEqualToString:@"version"]) continue;
        id v = settings[k];
        if ([v isKindOfClass:[NSString class]] || [v isKindOfClass:[NSNumber class]] || [v isKindOfClass:[NSDictionary class]]) {
            [d setObject:v forKey:k];
        }
    }
    RCNotifyPreferencesChanged();
    return YES;
}
