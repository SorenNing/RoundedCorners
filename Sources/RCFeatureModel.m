#import "RCFeatureModel.h"

@implementation RCSettingFeature

- (BOOL)enabled {
    switch (self.kind) {
        case RCFeatureKindArea: return RCAreaEnabled((RCAreaID)self.target);
        case RCFeatureKindChat:
        case RCFeatureKindAvatar: return RCChatCornerEnabled((RCChatCornerID)self.target);
        case RCFeatureKindRoute: return YES;
        case RCFeatureKindDepthShadow: return RCDepthEnabled((RCDepthTarget)self.target);
        case RCFeatureKindMomentsMedia: return RCMomentsMediaEnabled();
        case RCFeatureKindMomentsPost: return RCMomentsPostEnabled();
        case RCFeatureKindMomentsExtra: return RCMomentsExtraEnabled(self.target);
        case RCFeatureKindMomentsInput: return RCMomentsInputEnabled();
        case RCFeatureKindMomentsDetail: return RCMomentsDetailEnabled();
        case RCFeatureKindOwnAlbumMaster: return RCOwnAlbumEnabled();
        case RCFeatureKindOwnAlbumPart: return RCOwnAlbumPartEnabled(self.target);
        case RCFeatureKindFavorites: return RCFavoritesEnabled(self.target);
        case RCFeatureKindService: return RCServiceEnabled(self.target);
        case RCFeatureKindAddFriend: return RCAddFriendEnabled(self.target);
        case RCFeatureKindPayment: return RCPaymentEnabled(self.target);
        case RCFeatureKindRedPacket: return RCRedPacketEnabled(self.target);
        case RCFeatureKindRedKeyboard: return RCRedKeyboardEnabled();
        case RCFeatureKindTransfer: return RCTransferEnabled();
        case RCFeatureKindGlobalStyle: return YES;
        case RCFeatureKindThemeCompat: return RCThemeCompatibleForPage((RCPageIndex)self.target);
        case RCFeatureKindBoolToggle: {
            if ([self.identifier isEqualToString:@"forward.hideBottom"]) return RCForwardHideBottom();
            if ([self.identifier isEqualToString:@"homePinned.hideFold"]) return RCHomePinnedHideFold();
            if ([self.identifier isEqualToString:@"contacts.hideFloatingHeaders"]) return RCContactsHideFloatingHeaders();
            if ([self.identifier isEqualToString:@"contacts.hideRightIndex"]) return RCContactsHideRightIndex();
            if ([self.identifier isEqualToString:@"contacts.footerTransparent"]) return RCContactsFooterTransparent();
            if ([self.identifier isEqualToString:@"profileEffects.pullBackgroundEnabled"]) return RCProfilePullBackgroundEnabled();
            if ([self.identifier isEqualToString:@"profileEffects.navigationTransparentEnabled"]) return RCProfileNavTransparentEnabled();
            if ([self.identifier isEqualToString:@"enterpriseProfile.navigationTransparentEnabled"]) return RCEnterpriseNavTransparentEnabled();
            if ([self.identifier isEqualToString:@"redRecipient.hideIndex"]) return RCRedRecipientHideIndex();
            if ([self.identifier isEqualToString:@"transferPayee.hideIndex"]) return RCTransferPayeeHideIndex();
            if ([self.identifier isEqualToString:@"other.disableInterfaceSeparator"]) return RCDisableInterfaceSeparator();
            if ([self.identifier isEqualToString:@"homeQQ.enabled"]) return RCHomeQQStoredEnabled();
            if ([self.identifier isEqualToString:@"homeQQ.titles.enabled"]) return RCHomeQQTilesEnabled();
            if ([self.identifier isEqualToString:@"homeQQ.chats.enabled"]) return RCHomeQQChatsEnabled();
            if ([self.identifier isEqualToString:@"homeDevice.wechatXGroupsCompatible"]) return RCWeChatXGroupsCompatible();
            if ([self.identifier isEqualToString:@"homeDevice.themeBoxGroupsCompatible"]) return RCThemeBoxGroupsCompatible();
            if ([self.identifier isEqualToString:@"homeDevice.themeBoxKeepBackground"]) return RCThemeBoxKeepBackground();
            if ([self.identifier isEqualToString:@"homeDevice.wcPulseGroupsCompatible"]) return RCWCPulseGroupsCompatible();
            if ([self.identifier isEqualToString:@"home.themeBoxMiniProgramFixEnabled"]) return RCThemeBoxMiniProgramFixEnabled();
            return NO;
        }
    }
    return NO;
}

- (void)setEnabled:(BOOL)enabled {
    switch (self.kind) {
        case RCFeatureKindArea: RCSetAreaPreference((RCAreaID)self.target, @"enabled", @(enabled)); break;
        case RCFeatureKindChat:
        case RCFeatureKindAvatar: RCSetChatCornerEnabled((RCChatCornerID)self.target, enabled); break;
        case RCFeatureKindRoute:
        case RCFeatureKindGlobalStyle: break;
        case RCFeatureKindDepthShadow: RCSetDepthEnabled((RCDepthTarget)self.target, enabled); break;
        case RCFeatureKindMomentsMedia: RCSetMomentsMediaEnabled(enabled); break;
        case RCFeatureKindMomentsPost: RCSetMomentsPostPreference(@"enabled", @(enabled)); break;
        case RCFeatureKindMomentsExtra: RCSetMomentsExtraPreference(self.target, @"enabled", @(enabled)); break;
        case RCFeatureKindMomentsInput: RCSetMomentsInputPreference(@"enabled", @(enabled)); break;
        case RCFeatureKindMomentsDetail: RCSetMomentsDetailPreference(@"enabled", @(enabled)); break;
        case RCFeatureKindOwnAlbumMaster: RCSetOwnAlbumEnabled(enabled); break;
        case RCFeatureKindOwnAlbumPart: RCSetOwnAlbumPartPreference(self.target, @"enabled", @(enabled)); break;
        case RCFeatureKindFavorites: RCSetFavoritesPreference(self.target, @"enabled", @(enabled)); break;
        case RCFeatureKindService: RCSetServicePreference(self.target, @"enabled", @(enabled)); break;
        case RCFeatureKindAddFriend: RCSetAddFriendPreference(self.target, @"enabled", @(enabled)); break;
        case RCFeatureKindPayment: RCSetPaymentPreference(self.target, @"enabled", @(enabled)); break;
        case RCFeatureKindRedPacket: RCSetRedPacketPreference(self.target, @"enabled", @(enabled)); break;
        case RCFeatureKindRedKeyboard: RCSetRedKeyboardPreference(@"enabled", @(enabled)); break;
        case RCFeatureKindTransfer: RCSetTransferEnabled(enabled); break;
        case RCFeatureKindThemeCompat: RCSetThemeCompatibleForPage((RCPageIndex)self.target, enabled); break;
        case RCFeatureKindBoolToggle: {
            if ([self.identifier isEqualToString:@"forward.hideBottom"]) RCSetForwardHideBottom(enabled);
            else if ([self.identifier isEqualToString:@"homePinned.hideFold"]) RCSetHomePinnedHideFold(enabled);
            else if ([self.identifier isEqualToString:@"contacts.hideFloatingHeaders"]) RCSetContactsHideFloatingHeaders(enabled);
            else if ([self.identifier isEqualToString:@"contacts.hideRightIndex"]) RCSetContactsHideRightIndex(enabled);
            else if ([self.identifier isEqualToString:@"contacts.footerTransparent"]) RCSetContactsFooterTransparent(enabled);
            else if ([self.identifier isEqualToString:@"profileEffects.pullBackgroundEnabled"]) RCSetProfileEffectPreference(@"pullBackgroundEnabled", @(enabled));
            else if ([self.identifier isEqualToString:@"profileEffects.navigationTransparentEnabled"]) RCSetProfileEffectPreference(@"navigationTransparentEnabled", @(enabled));
            else if ([self.identifier isEqualToString:@"enterpriseProfile.navigationTransparentEnabled"]) RCSetEnterpriseNavTransparent(enabled);
            else if ([self.identifier isEqualToString:@"redRecipient.hideIndex"]) RCSetRedRecipientHideIndex(enabled);
            else if ([self.identifier isEqualToString:@"transferPayee.hideIndex"]) RCSetTransferPayeeHideIndex(enabled);
            else if ([self.identifier isEqualToString:@"other.disableInterfaceSeparator"]) RCSetDisableInterfaceSeparator(enabled);
            else if ([self.identifier isEqualToString:@"homeQQ.enabled"]) RCSetHomeQQStoredEnabled(enabled);
            else if ([self.identifier isEqualToString:@"homeQQ.titles.enabled"]) RCSetHomeQQSubEnabled(NO, enabled);
            else if ([self.identifier isEqualToString:@"homeQQ.chats.enabled"]) RCSetHomeQQSubEnabled(YES, enabled);
            else if ([self.identifier isEqualToString:@"homeDevice.wechatXGroupsCompatible"]) RCSetWeChatXGroupsCompatible(enabled);
            else if ([self.identifier isEqualToString:@"homeDevice.themeBoxGroupsCompatible"]) RCSetThemeBoxGroupsCompatible(enabled);
            else if ([self.identifier isEqualToString:@"homeDevice.themeBoxKeepBackground"]) RCSetThemeBoxKeepBackground(enabled);
            else if ([self.identifier isEqualToString:@"homeDevice.wcPulseGroupsCompatible"]) RCSetWCPulseGroupsCompatible(enabled);
            else if ([self.identifier isEqualToString:@"home.themeBoxMiniProgramFixEnabled"]) RCSetThemeBoxMiniProgramFixEnabled(enabled);
            break;
        }
    }
}

- (NSString *)expansionKey {
    return [@"ui.expanded." stringByAppendingString:(self.identifier ?: @"")];
}

- (BOOL)expanded {
    if (!self.hasToggle) return YES;
    if (!self.enabled || self.fields.count == 0) return NO;
    id v = [RCDefaults() objectForKey:[self expansionKey]];
    return v ? [v boolValue] : NO;
}

- (void)setExpanded:(BOOL)expanded {
    BOOL val = self.hasToggle ? (expanded && self.enabled) : YES;
    [RCDefaults() setBool:val forKey:[self expansionKey]];
}

@end

static RCSettingFeature *RCF(NSString *ident, NSString *title, NSString *desc,
                             RCFeatureKind kind, NSInteger target,
                             NSArray<NSString *> *fields, BOOL hasToggle, BOOL restart) {
    RCSettingFeature *f = [RCSettingFeature new];
    f.identifier = ident;
    f.title = title;
    f.explanation = desc;
    f.kind = kind;
    f.target = target;
    f.fields = fields ?: @[];
    f.hasToggle = hasToggle;
    f.restartRequired = restart;
    return f;
}

static RCSettingFeature *RCAreaF(RCAreaID area, NSArray<NSString *> *fields) {
    return RCF(RCAreaIdentifier(area), RCAreaTitle(area), RCAreaDescription(area),
               RCFeatureKindArea, area, fields, YES, NO);
}

static RCSettingFeature *RCChatF(RCChatCornerID cid, NSString *desc, NSArray<NSString *> *fields) {
    return RCF(RCChatCornerIdentifier(cid), RCChatCornerTitle(cid), desc,
               RCFeatureKindChat, cid, fields, YES, NO);
}

static RCSettingFeature *RCRouteF(RCPageIndex page, NSString *ident, NSString *desc) {
    return RCF(ident, RCPageTitle(page), desc, RCFeatureKindRoute, page, @[], NO, NO);
}

static RCSettingFeature *RCDepthF(RCDepthTarget t, NSString *desc) {
    return RCF([NSString stringWithFormat:@"depth.%ld", (long)t],
               @"启用立体阴影", desc, RCFeatureKindDepthShadow, t, @[@"depthSkipDark"], YES, NO);
}

NSArray<NSNumber *> *RCRootCategoryRoutes(void) {
    return @[
        @(RCPageChat),
        @(RCPageAvatar),
        @(RCPageHome),
        @(RCPageForward),
        @(RCPageMoments),
        @(RCPageContacts),
        @(RCPageDiscover),
        @(RCPageMe),
        @(RCPageAppSettings),
        @(RCPageFriendProfile),
        @(RCPageGroupProfile),
        @(RCPageEnterpriseProfile),
        @(RCPageAddFriend),
        @(RCPageFavorites),
        @(RCPageService),
        @(RCPagePayment),
        @(RCPageRedPacket)
    ];
}

BOOL RCHasSpacingForPage(RCPageIndex page) {
    return page == RCPageHome || page == RCPageContacts || page == RCPageForward;
}

NSInteger RCSpacingSectionForPage(RCPageIndex page, NSUInteger featureCount) {
    if (!RCHasSpacingForPage(page)) return NSIntegerMax;
    return (NSInteger)featureCount;
}

NSInteger RCFeatureSectionForIndex(RCPageIndex page, NSUInteger index, NSUInteger featureCount) {
    NSInteger spacing = RCSpacingSectionForPage(page, featureCount);
    return (NSInteger)index + ((NSInteger)index >= spacing ? 1 : 0);
}

NSArray<RCSettingFeature *> *RCFeaturesForPage(RCPageIndex page) {
    switch (page) {
        case RCPageChat:
            return @[
                RCChatF(RCChatCornerBubble, @"调整聊天中消息气泡的圆角。", @[@"radius"]),
                RCChatF(RCChatCornerReference, @"调整消息内引用及输入框下方待发送引用卡片的圆角。", @[@"radius"]),
                RCChatF(RCChatCornerImage, @"调整聊天图片及预览返回时的圆角。", @[@"radius"]),
                RCChatF(RCChatCornerVideo, @"调整聊天视频及预览返回时的圆角。", @[@"radius"]),
                RCChatF(RCChatCornerFile, @"调整聊天中文件卡片的圆角。", @[@"radius"]),
                RCChatF(RCChatCornerSticker, @"调整聊天中表情包的圆角。", @[@"radius"]),
                RCChatF(RCChatCornerStickerPreview, @"调整表情面板、放大预览和管理页缩略图的圆角。", @[@"radius", @"previewButtonsRadius"]),
                RCChatF(RCChatCornerAlbumPicker, @"调整发送前照片、视频缩略图的圆角。", @[@"radius"]),
                RCChatF(RCChatCornerInputInner, @"调整文字输入框和按住说话按钮的圆角。", @[@"radius"]),
                RCChatF(RCChatCornerInputOuter, @"调整底部输入栏上方两角。", @[@"radius"]),
                RCChatF(RCChatCornerMenu, @"调整长按消息弹出菜单的圆角。", @[@"radius"]),
                RCChatF(RCChatCornerVoiceTranscript, @"同时调整语音转文字及文字消息翻译框圆角。", @[@"radius", @"pendingRadius"]),
                RCChatF(RCChatCornerPinned, @"调整聊天顶部置顶消息及提醒卡片圆角。", @[@"radius", @"pinnedButtonRadius"]),
                RCChatF(RCChatCornerRecord, @"将合并消息详情中的每条记录显示为独立圆角卡片。", @[@"radius", @"margin", @"spacing"])
            ];
        case RCPageAvatar:
            return @[
                RCF(@"chat.avatar", @"头像圆角", @"统一调整微信各页面的头像圆角和边框。", RCFeatureKindAvatar, RCChatCornerAvatar, @[@"radius", @"light", @"dark", @"width"], YES, NO)
            ];
        case RCPageHome:
            return @[
                RCAreaF(RCAreaHomeSearch, @[@"radius", @"margin"]),
                RCAreaF(RCAreaHomeSearchEntered, @[@"radius"]),
                RCAreaF(RCAreaHomeDevice, @[@"radius", @"margin"]),
                RCAreaF(RCAreaHomePinned, @[@"radius", @"margin"]),
                RCF(@"homePinned.hideFold", @"隐藏置顶折叠", @"隐藏置顶聊天折叠栏，保持置顶始终展开。", RCFeatureKindBoolToggle, 0, @[], YES, NO),
                RCAreaF(RCAreaHomeChats, @[@"radius", @"margin"]),
                RCAreaF(RCAreaHomePlusMenu, @[@"radius"]),
                RCAreaF(RCAreaHomeSwipeMenu, @[@"radius"]),
                RCDepthF(RCDepthHome, @"为微信主页已开启圆角的卡片增加立体阴影。"),
                RCRouteF(RCPageHomeQQ, @"route.homeQQ", @"打开 QQ 分组的独立兼容设置。"),
                RCRouteF(RCPageHomePlugins, @"route.homePlugins", @"分别配置其他插件的主页兼容功能。")
            ];
        case RCPageHomeQQ:
            return @[
                RCF(@"homeQQ.enabled", @"启用兼容 WeChatX QQ 分组", @"与原主页功能互斥，切换后须重启微信生效。", RCFeatureKindBoolToggle, 0, @[], YES, YES),
                RCF(@"homeQQ.titles.enabled", @"设备登录／收藏语录圆角", @"设备登录提示与收藏语录共用一张卡片。", RCFeatureKindBoolToggle, 0, @[@"radius", @"margin"], YES, NO),
                RCF(@"homeQQ.chats.enabled", @"QQ 分组整体圆角", @"分组标题与展开会话共用完整圆角卡片。", RCFeatureKindBoolToggle, 0, @[@"radius", @"margin", @"spacing", @"searchSpacing"], YES, NO)
            ];
        case RCPageHomePlugins:
            return @[
                RCF(@"homeDevice.wechatXGroupsCompatible", @"兼容 WeChatX 分组", @"兼容 WeChatX 主页分组圆角卡片。", RCFeatureKindBoolToggle, 0, @[], YES, NO),
                RCF(@"homeDevice.themeBoxGroupsCompatible", @"兼容主题盒子分组", @"兼容主题盒子主页分组圆角卡片。", RCFeatureKindBoolToggle, 0, @[], YES, NO),
                RCF(@"homeDevice.themeBoxKeepBackground", @"不调整框内背景色", @"保持主题盒子分组原有的内部背景色。", RCFeatureKindBoolToggle, 0, @[], YES, NO),
                RCF(@"homeDevice.wcPulseGroupsCompatible", @"兼容 WCPulse 分组", @"兼容 WCPulse 主页分组圆角卡片。", RCFeatureKindBoolToggle, 0, @[], YES, NO),
                RCF(@"home.themeBoxMiniProgramFixEnabled", @"主题盒子 Fix", @"修复下拉小程序与相册关闭图标配色异常。", RCFeatureKindBoolToggle, 0, @[], YES, NO)
            ];
        case RCPageForward:
            return @[
                RCChatF(RCForwardCornerPreview, @"调整转发确认页消息预览的圆角。", @[@"radius"]),
                RCChatF(RCForwardCornerInput, @"调整转发确认页输入框的圆角。", @[@"radius"]),
                RCChatF(RCForwardCornerButtons, @"调整转发确认页取消和发送按钮的圆角。", @[@"radius"]),
                RCChatF(RCForwardCornerSearch, @"调整转发页选择聊天时搜索框的圆角。", @[@"radius"]),
                RCChatF(RCForwardCornerRecent, @"调整最近转发卡片的圆角和左右边距。", @[@"radius", @"margin"]),
                RCChatF(RCForwardCornerPinned, @"将最近聊天置顶会话合为一张圆角卡片。", @[@"radius", @"margin"]),
                RCChatF(RCForwardCornerOrdinary, @"将最近聊天普通会话合为一张圆角卡片。", @[@"radius", @"margin"]),
                RCChatF(RCForwardCornerTop, @"调整转发页搜索区域外侧下方两角。", @[@"radius"]),
                RCChatF(RCForwardCornerOtherApps, @"调整“转到其他应用”弹层各组卡片的圆角。", @[@"radius"]),
                RCF(@"forward.hideBottom", @"隐藏底部遮挡", @"隐藏转发页底部空白背景遮挡。", RCFeatureKindBoolToggle, 0, @[], YES, NO)
            ];
        case RCPageMoments:
            return @[
                RCF(@"moments.media", @"朋友圈图片视频圆角", @"调整朋友圈及相册图片、视频与视频号封面圆角。", RCFeatureKindMomentsMedia, 0, @[@"radius"], YES, NO),
                RCF(@"moments.post", @"朋友圈动态圆角", @"将每条朋友圈动态合为一张圆角卡片。", RCFeatureKindMomentsPost, 0, @[@"radius", @"margin", @"postSpacing"], YES, NO),
                RCF(@"moments.menu", @"朋友圈操作菜单圆角", @"调整展开菜单和“··”按钮的圆角。", RCFeatureKindMomentsExtra, 0, @[@"radius"], YES, NO),
                RCF(@"moments.reactions", @"朋友圈点赞评论区域圆角", @"调整点赞与评论背景的圆角。", RCFeatureKindMomentsExtra, 1, @[@"radius"], YES, NO),
                RCF(@"moments.input", @"朋友圈评论输入框圆角", @"调整朋友圈及详情页评论输入框和顶部两角。", RCFeatureKindMomentsInput, 0, @[@"inputRadius", @"topRadius"], YES, NO),
                RCF(@"moments.banner", @"朋友圈动态小横幅圆角", @"调整新消息小横幅的圆角。", RCFeatureKindMomentsExtra, 2, @[@"radius"], YES, NO),
                RCDepthF(RCDepthMomentsPost, @"为已开启圆角的朋友圈动态增加立体阴影。"),
                RCRouteF(RCPageMomentsDetail, @"route.momentsDetail", @"统一设置自己及好友相册动态与详情整卡。")
            ];
        case RCPageMomentsDetail:
            return @[
                RCF(@"moments.detail", @"详情整卡圆角", @"将动态、置顶、点赞和评论合为一张圆角卡片。", RCFeatureKindMomentsDetail, 0, @[@"radius", @"margin", @"bottomPadding"], YES, NO),
                RCF(@"moments.ownAlbum", @"启用以下分项", @"控制下方相册动态、发表入口及详情控件。", RCFeatureKindOwnAlbumMaster, 0, @[@"radius"], YES, NO),
                RCF(@"moments.ownAlbum.text", @"相册动态圆角", @"调整相册中的文字、音乐和分享动态圆角。", RCFeatureKindOwnAlbumPart, 0, @[@"radius"], YES, NO),
                RCF(@"moments.ownAlbum.publish", @"发表入口圆角", @"调整本人相册发表入口圆角。", RCFeatureKindOwnAlbumPart, 1, @[@"radius"], YES, NO),
                RCF(@"moments.ownAlbum.privatePublish", @"私密发表入口圆角", @"调整本人相册私密发表入口圆角。", RCFeatureKindOwnAlbumPart, 2, @[@"radius"], YES, NO),
                RCF(@"moments.ownAlbum.menu", @"展开菜单圆角", @"调整本人详情页展开菜单圆角。", RCFeatureKindOwnAlbumPart, 3, @[@"radius"], YES, NO),
                RCF(@"moments.ownAlbum.operateButton", @"菜单旁按钮圆角", @"调整本人详情页“··”按钮圆角。", RCFeatureKindOwnAlbumPart, 4, @[@"radius"], YES, NO),
                RCF(@"moments.ownAlbum.pinGuide", @"置顶提示圆角", @"调整本人详情页整条置顶提示圆角。", RCFeatureKindOwnAlbumPart, 5, @[@"radius"], YES, NO),
                RCF(@"moments.ownAlbum.pinButton", @"置顶按钮圆角", @"调整本人详情页置顶按钮背景圆角。", RCFeatureKindOwnAlbumPart, 6, @[@"radius"], YES, NO),
                RCF(@"moments.ownAlbum.likes", @"点赞圆角", @"调整本人详情页点赞背景圆角。", RCFeatureKindOwnAlbumPart, 7, @[@"radius"], YES, NO),
                RCF(@"moments.ownAlbum.comments", @"评论圆角", @"调整本人详情页评论背景圆角。", RCFeatureKindOwnAlbumPart, 8, @[@"radius"], YES, NO),
                RCF(@"moments.ownAlbum.inputInner", @"输入框圆角", @"调整本人详情页评论输入框圆角。", RCFeatureKindOwnAlbumPart, 9, @[@"radius"], YES, NO),
                RCF(@"moments.ownAlbum.inputTop", @"输入框顶部两边", @"调整本人详情页输入栏顶部两角。", RCFeatureKindOwnAlbumPart, 10, @[@"radius"], YES, NO)
            ];
        case RCPageContacts:
            return @[
                RCAreaF(RCAreaContactsSearch, @[@"radius", @"margin"]),
                RCAreaF(RCAreaContactsSearchEntered, @[@"radius"]),
                RCAreaF(RCAreaContactsEntries, @[@"radius", @"margin"]),
                RCAreaF(RCAreaContactsPeople, @[@"radius", @"margin"]),
                RCAreaF(RCAreaContactsChildSearch, @[@"radius", @"margin"]),
                RCAreaF(RCAreaContactsChildSearchEntered, @[@"radius"]),
                RCAreaF(RCAreaContactsChildList, @[@"radius", @"margin"]),
                RCF(@"contacts.hideFloatingHeaders", @"隐藏滑动时分类小横幅", @"隐藏通讯录滚动时悬浮的分类标题。", RCFeatureKindBoolToggle, 0, @[], YES, NO),
                RCF(@"contacts.hideRightIndex", @"隐藏通讯录右边索引", @"隐藏通讯录右侧字母索引，顶部搜索仍可使用。", RCFeatureKindBoolToggle, 0, @[], YES, NO),
                RCF(@"contacts.footerTransparent", @"通讯录底部透明", @"去掉联系人数量下方的原生空背景。", RCFeatureKindBoolToggle, 0, @[], YES, NO),
                RCDepthF(RCDepthContacts, @"为通讯录已开启圆角的卡片增加立体阴影。")
            ];
        case RCPageDiscover:
            return @[
                RCAreaF(RCAreaDiscover, @[@"radius", @"margin"]),
                RCDepthF(RCDepthDiscover, @"为发现页已开启圆角的卡片增加立体阴影。")
            ];
        case RCPageMe:
            return @[
                RCAreaF(RCAreaMeProfile, @[@"radius", @"margin"]),
                RCAreaF(RCAreaMeFunctions, @[@"radius", @"margin"]),
                RCAreaF(RCAreaMeSettings, @[@"radius", @"margin"]),
                RCDepthF(RCDepthMe, @"为“我”页面已开启圆角的卡片增加立体阴影。")
            ];
        case RCPageAppSettings:
            return @[
                RCAreaF(RCAreaAppSettingsSearch, @[@"radius", @"margin"]),
                RCAreaF(RCAreaAppSettingsSearchEntered, @[@"radius"]),
                RCAreaF(RCAreaAppSettingsGroups, @[@"radius", @"margin"]),
                RCAreaF(RCAreaAppSettingsChildren, @[@"radius", @"margin"]),
                RCF(@"page.4.themeCompatible", @"兼容其他主题", @"保留主题底图并适配本页卡片背景。", RCFeatureKindThemeCompat, RCPageAppSettings, @[], YES, NO)
            ];
        case RCPageFriendProfile:
            return @[
                RCAreaF(RCAreaFriendHeader, @[@"radius", @"margin"]),
                RCAreaF(RCAreaFriendGroups, @[@"radius", @"margin"]),
                RCAreaF(RCAreaFriendAlbum, @[@"radius", @"margin"]),
                RCAreaF(RCAreaFriendActions, @[@"radius", @"margin"]),
                RCAreaF(RCAreaFriendDetail, @[@"radius", @"margin"]),
                RCAreaF(RCAreaFriendPermissions, @[@"radius", @"margin"]),
                RCF(@"profileEffects.pullBackgroundEnabled", @"去掉下拉白底", @"让好友资料页下拉空白与页面背景一致。", RCFeatureKindBoolToggle, 0, @[], YES, NO),
                RCF(@"profileEffects.navigationTransparentEnabled", @"透明顶栏", @"让好友和群聊资料页顶栏透明。", RCFeatureKindBoolToggle, 0, @[], YES, NO)
            ];
        case RCPageGroupProfile:
            return @[
                RCAreaF(RCAreaGroupMembers, @[@"radius", @"margin"]),
                RCAreaF(RCAreaGroupGroups, @[@"radius", @"margin"]),
                RCAreaF(RCAreaGroupManagement, @[@"radius", @"margin"]),
                RCAreaF(RCAreaGroupNotifications, @[@"radius", @"margin"]),
                RCAreaF(RCAreaGroupChatBackground, @[@"radius", @"margin"]),
                RCF(@"profileEffects.navigationTransparentEnabled", @"透明顶栏", @"让好友和群聊资料页顶栏透明。", RCFeatureKindBoolToggle, 0, @[], YES, NO)
            ];
        case RCPageEnterpriseProfile:
            return @[
                RCAreaF(RCAreaEnterpriseHeader, @[@"radius", @"margin"]),
                RCAreaF(RCAreaEnterpriseMiddle, @[@"radius", @"margin"]),
                RCAreaF(RCAreaEnterpriseInfo, @[@"radius", @"margin"]),
                RCAreaF(RCAreaEnterpriseButtons, @[@"radius", @"margin"]),
                RCAreaF(RCAreaEnterpriseDetail, @[@"radius", @"margin"]),
                RCAreaF(RCAreaEnterprisePermissions, @[@"radius", @"margin"]),
                RCF(@"enterpriseProfile.navigationTransparentEnabled", @"顶部透明", @"去掉企业好友资料页顶部延伸白底。", RCFeatureKindBoolToggle, 0, @[], YES, NO)
            ];
        case RCPageAddFriend:
            return @[
                RCF(@"addFriend.search", @"搜索框圆角", @"调整添加朋友页面的搜索入口圆角。", RCFeatureKindAddFriend, 0, @[@"radius"], YES, NO),
                RCF(@"addFriend.searchEntered", @"二级搜索框圆角", @"调整进入搜索后的输入框圆角。", RCFeatureKindAddFriend, 1, @[@"radius"], YES, NO),
                RCF(@"addFriend.functions", @"功能页圆角", @"将添加朋友页面的原生功能合为完整圆角卡片。", RCFeatureKindAddFriend, 2, @[@"radius", @"margin"], YES, NO),
                RCF(@"addFriend.qrCode", @"二维码圆角", @"调整添加朋友页面底部个人二维码卡片圆角。", RCFeatureKindAddFriend, 3, @[@"radius"], YES, NO)
            ];
        case RCPageFavorites:
            return @[
                RCF(@"favorites.search", @"顶部搜索框圆角", @"调整收藏页顶部搜索框圆角。", RCFeatureKindFavorites, 0, @[@"radius"], YES, NO),
                RCF(@"favorites.items", @"收藏项目圆角", @"调整每条收藏卡片的圆角和左右边距。", RCFeatureKindFavorites, 1, @[@"radius", @"margin"], YES, NO),
                RCF(@"favorites.expanded", @"展开功能圆角", @"调整展开后的类型和标签按钮圆角。", RCFeatureKindFavorites, 2, @[@"radius"], YES, NO),
                RCF(@"favorites.menu", @"长按菜单圆角", @"调整收藏项目长按菜单主体的圆角。", RCFeatureKindFavorites, 3, @[@"radius"], YES, NO)
            ];
        case RCPageService:
            return @[
                RCF(@"service.home", @"首页圆角", @"分别调整服务首页各原生模块的圆角。", RCFeatureKindService, 0, @[@"radius"], YES, NO),
                RCF(@"service.wallet", @"钱包页圆角", @"钱包页按实际区域分别圆角并调整边距。", RCFeatureKindService, 1, @[@"radius", @"margin"], YES, NO)
            ];
        case RCPagePayment:
            return @[
                RCF(@"payment.profile", @"资料页圆角", @"调整微信支付资料页及服务通知来源列表圆角和边距。", RCFeatureKindPayment, 0, @[@"radius", @"margin"], YES, NO),
                RCF(@"payment.main", @"微信支付主页面", @"逐条调整微信支付及服务通知消息卡片圆角。", RCFeatureKindPayment, 1, @[@"radius"], YES, NO),
                RCF(@"payment.search", @"搜索框圆角", @"调整微信支付与服务通知顶部搜索框背景圆角。", RCFeatureKindPayment, 2, @[@"radius"], YES, NO)
            ];
        case RCPageRedPacket:
            return @[
                RCF(@"redPacket.friend", @"好友红包页圆角", @"调整好友发红包页面卡片和发送按钮圆角。", RCFeatureKindRedPacket, 0, @[@"pageRadius", @"keyboardRadius"], YES, NO),
                RCF(@"redPacket.group", @"群红包页圆角", @"调整群红包页面卡片和发送按钮圆角。", RCFeatureKindRedPacket, 1, @[@"pageRadius", @"keyboardRadius"], YES, NO),
                RCF(@"redPacket.keyboard", @"红包转账数字键盘圆角", @"统一调整红包、转账金额数字键盘按键圆角。", RCFeatureKindRedKeyboard, 0, @[@"radius"], YES, NO),
                RCF(@"transfer.enabled", @"选择收款方圆角", @"启用转账选择收款方列表、搜索框与索引适配。", RCFeatureKindTransfer, 0, @[], YES, NO),
                RCRouteF(RCPageRedRecipient, @"route.redRecipient", @"配置专属红包指定领取人列表与搜索。"),
                RCRouteF(RCPageTransferPayee, @"route.transferPayee", @"配置转账选择收款方列表与搜索。")
            ];
        case RCPageRedRecipient:
            return @[
                RCAreaF(RCAreaRedRecipientList, @[@"radius", @"margin"]),
                RCF(@"redRecipient.hideIndex", @"隐藏右侧字母索引", @"仅隐藏指定领取人页面的右侧字母导航。", RCFeatureKindBoolToggle, 0, @[], YES, NO),
                RCAreaF(RCAreaRedRecipientSearch, @[@"radius", @"margin"]),
                RCAreaF(RCAreaRedRecipientSearchEntered, @[@"radius"])
            ];
        case RCPageTransferPayee:
            return @[
                RCAreaF(RCAreaTransferPayeeList, @[@"radius", @"margin"]),
                RCF(@"transferPayee.hideIndex", @"隐藏右侧字母索引", @"仅隐藏选择收款方页面的字母导航。", RCFeatureKindBoolToggle, 0, @[], YES, NO),
                RCAreaF(RCAreaTransferPayeeSearch, @[@"radius", @"margin"]),
                RCAreaF(RCAreaTransferPayeeSearchEntered, @[@"radius"])
            ];
        case RCPageOtherFeatures:
            return @[
                RCF(@"other.globalStyle", @"全局圆角与边距", @"一键统一调整全部功能的圆角或左右边距。", RCFeatureKindGlobalStyle, 0, @[@"globalRadius", @"globalMargin"], NO, NO),
                RCF(@"other.disableInterfaceSeparator", @"禁用界面分割线", @"隐藏微信界面细分割线，保留网页/小程序保护规则；重启微信生效。", RCFeatureKindBoolToggle, 0, @[], YES, YES)
            ];
        default:
            return @[];
    }
}
