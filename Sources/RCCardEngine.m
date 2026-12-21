#import "RCCardEngine.h"
#import "RCHooks.h"
#import "RCSettingsController.h"

static char kRCCanvasKey;
static char kRCApplyingFrameKey;
static char kRCOrigBgColorKey;
static char kRCTableOrigBgKey;
static char kRCSavedCellBgKey;
static char kRCSeparatorHiddenKey;

@interface RCCardCanvasView : UIView
@property (nonatomic, weak) UITableView *tableView;
@property (nonatomic, strong) NSMutableArray<CALayer *> *cardLayers;
@property (nonatomic, copy) NSString *lastLayoutSignature;
- (void)syncWithTableView:(UITableView *)tableView;
@end

static void RCRefreshTableViewCards(UITableView *tableView);
static void RCApplyStyleToCell(UITableViewCell *cell, UITableView *tableView);
static void RCHideHairlineIfNeeded(UIView *view);
static void RCAutoStyleSearchBar(UIView *searchBar);
static void RCStyleContactsExtras(UITableView *tableView);
static void RCStyleProfileController(UIViewController *vc);

static UIColor *RCCardSurfaceColor(UITraitCollection *tc) {
    BOOL isDark = (tc.userInterfaceStyle == UIUserInterfaceStyleDark);
    return isDark ? [UIColor colorWithRed:0.110 green:0.110 blue:0.118 alpha:1.0]
                  : [UIColor colorWithRed:1.000 green:1.000 blue:1.000 alpha:1.0];
}

static RCSectionCardStyle RCMakeCardStyle(RCAreaID area, double cardSpacing, RCDepthTarget depthTarget, BOOL hasDepth) {
    RCSectionCardStyle st = {0};
    st.active = RCAreaEnabled(area);
    st.area = area;
    st.radius = RCAreaRadius(area);
    st.margin = RCAreaMargin(area);
    st.cardSpacing = cardSpacing;
    if (hasDepth) {
        st.depthShadow = RCDepthEnabled(depthTarget);
        st.skipDarkShadow = RCDepthSkipDark(depthTarget);
    }
    return st;
}

static RCSectionCardStyle RCMakeCustomStyle(BOOL active, double radius, double margin, double cardSpacing, BOOL depth, BOOL skipDark) {
    RCSectionCardStyle st = {0};
    st.active = active;
    st.area = RCAreaCount;
    st.radius = radius;
    st.margin = margin;
    st.cardSpacing = cardSpacing;
    st.depthShadow = depth;
    st.skipDarkShadow = skipDark;
    return st;
}

RCSectionCardStyle RCResolveSectionStyle(UITableView *tableView, NSInteger section) {
    RCSectionCardStyle none = {0};
    if (!tableView || RCIsInsideProtectedContainer(tableView)) return none;
    UIViewController *vc = RCOwningViewController(tableView);
    if (!vc || [vc isKindOfClass:[RCSettingsController class]]) return none;
    NSString *vcName = NSStringFromClass(vc.class);

    // Home (NewMainFrameViewController)
    if ([vcName isEqualToString:@"NewMainFrameViewController"]) {
        if (RCHomeQQEnabledAtLaunch()) {
            return RCMakeCustomStyle(RCHomeQQChatsEnabled(),
                                     RCNumericValueForKey(@"homeQQ.chats.radius", 15.0),
                                     RCNumericValueForKey(@"homeQQ.chats.margin", 12.0),
                                     RCHomeQQSpacing(), NO, NO);
        }
        double sp = RCCardSpacingForPage(RCPageHome);
        NSInteger totalSecs = tableView.numberOfSections;
        if (totalSecs >= 3 && section == 0) {
            return RCMakeCardStyle(RCAreaHomeDevice, sp, RCDepthHome, YES);
        }
        if (totalSecs >= 2 && section < totalSecs - 1) {
            // Check whether section 0 is device banner or pinned chats
            for (UITableViewCell *cell in tableView.visibleCells) {
                NSIndexPath *ip = [tableView indexPathForCell:cell];
                if (ip && ip.section == section) {
                    NSString *cn = NSStringFromClass(cell.class);
                    if ([cn containsString:@"Banner"] || [cn containsString:@"WebMM"] || [cn containsString:@"Device"]) {
                        return RCMakeCardStyle(RCAreaHomeDevice, sp, RCDepthHome, YES);
                    }
                    break;
                }
            }
            return RCMakeCardStyle(RCAreaHomePinned, sp, RCDepthHome, YES);
        }
        return RCMakeCardStyle(RCAreaHomeChats, sp, RCDepthHome, YES);
    }

    // Contacts
    if ([vcName isEqualToString:@"ContactsViewController"]) {
        double sp = RCCardSpacingForPage(RCPageContacts);
        if (section == 0) return RCMakeCardStyle(RCAreaContactsEntries, sp, RCDepthContacts, YES);
        return RCMakeCardStyle(RCAreaContactsPeople, sp, RCDepthContacts, YES);
    }
    if ([vcName isEqualToString:@"BrandAndEnterpriseContactsViewController"] ||
        [vcName isEqualToString:@"BrandAndServiceContactsViewController"] ||
        [vcName isEqualToString:@"BrandContactsViewController"] ||
        [vcName isEqualToString:@"BrandServiceContactsViewController"] ||
        [vcName isEqualToString:@"ContactTagListViewController"] ||
        [vcName isEqualToString:@"ChatRoomListViewController"] ||
        [vcName isEqualToString:@"EnterpriseBrandContactListViewController"] ||
        [vcName isEqualToString:@"EnterpriseBrandContactsForListViewController"]) {
        return RCMakeCardStyle(RCAreaContactsChildList, 10.0, RCDepthContacts, NO);
    }

    // Discover
    if ([vcName isEqualToString:@"FindFriendEntryViewController"]) {
        return RCMakeCardStyle(RCAreaDiscover, 10.0, RCDepthDiscover, YES);
    }

    // Me (MoreViewController)
    if ([vcName isEqualToString:@"MoreViewController"]) {
        NSInteger total = tableView.numberOfSections;
        if (section == 0) return RCMakeCardStyle(RCAreaMeProfile, 10.0, RCDepthMe, YES);
        if (total > 1 && section == total - 1) return RCMakeCardStyle(RCAreaMeSettings, 10.0, RCDepthMe, YES);
        return RCMakeCardStyle(RCAreaMeFunctions, 10.0, RCDepthMe, YES);
    }

    // WeChat Settings & Subpages
    if ([vcName isEqualToString:@"NewSettingViewController"]) {
        RCSectionCardStyle st = RCMakeCardStyle(RCAreaAppSettingsGroups, 10.0, RCDepthHome, NO);
        st.preserveExistingBg = RCThemeCompatibleForPage(RCPageAppSettings);
        return st;
    }
    if ([vcName hasPrefix:@"Setting"] || [vcName hasPrefix:@"Settings"] ||
        [vcName isEqualToString:@"WCStoragePlainSettingViewController"]) {
        RCSectionCardStyle st = RCMakeCardStyle(RCAreaAppSettingsChildren, 10.0, RCDepthHome, NO);
        st.preserveExistingBg = RCThemeCompatibleForPage(RCPageAppSettings);
        return st;
    }

    // Friend Profile & Subpages
    if ([vcName isEqualToString:@"ContactInfoViewController"]) {
        NSInteger total = tableView.numberOfSections;
        if (section == 0) return RCMakeCardStyle(RCAreaFriendHeader, 10.0, RCDepthHome, NO);
        if (total >= 3 && section == total - 1) return RCMakeCardStyle(RCAreaFriendActions, 10.0, RCDepthHome, NO);
        return RCMakeCardStyle(RCAreaFriendGroups, 10.0, RCDepthHome, NO);
    }
    if ([vcName isEqualToString:@"ContactSetPermissionsViewController"] ||
        [vcName isEqualToString:@"ContactsAuthorityManageDetailViewController"]) {
        return RCMakeCardStyle(RCAreaFriendPermissions, 10.0, RCDepthHome, NO);
    }
    if ([vcName isEqualToString:@"ContactSettingViewController"]) {
        return RCMakeCardStyle(RCAreaFriendDetail, 10.0, RCDepthHome, NO);
    }

    // Group Profile & Subpages
    if ([vcName isEqualToString:@"ChatRoomInfoViewController"]) {
        if (section == 0) return RCMakeCardStyle(RCAreaGroupMembers, 10.0, RCDepthHome, NO);
        return RCMakeCardStyle(RCAreaGroupGroups, 10.0, RCDepthHome, NO);
    }
    if ([vcName isEqualToString:@"ChatRoomManagementViewController"]) {
        return RCMakeCardStyle(RCAreaGroupManagement, 10.0, RCDepthHome, NO);
    }
    if ([vcName isEqualToString:@"ChatRoomStillNotificationMsgViewController"]) {
        return RCMakeCardStyle(RCAreaGroupNotifications, 10.0, RCDepthHome, NO);
    }
    if ([vcName isEqualToString:@"ChatBackgroundEntranceViewController"]) {
        return RCMakeCardStyle(RCAreaGroupChatBackground, 10.0, RCDepthHome, NO);
    }

    // Enterprise Profile
    if ([vcName isEqualToString:@"OpenIMContactInfoViewController"]) {
        NSInteger total = tableView.numberOfSections;
        if (section == 0) return RCMakeCardStyle(RCAreaEnterpriseHeader, 10.0, RCDepthHome, NO);
        if (total >= 3 && section == total - 1) return RCMakeCardStyle(RCAreaEnterpriseButtons, 10.0, RCDepthHome, NO);
        return RCMakeCardStyle(RCAreaEnterpriseInfo, 10.0, RCDepthHome, NO);
    }

    // Add Friend
    if ([vcName isEqualToString:@"AddFriendEntryViewController"]) {
        NSInteger total = tableView.numberOfSections;
        if (total > 1 && section == total - 1 && RCAddFriendEnabled(3)) {
            return RCMakeCustomStyle(YES, RCAddFriendRadius(3), RCAddFriendMargin(2), 10.0, NO, NO);
        }
        return RCMakeCustomStyle(RCAddFriendEnabled(2), RCAddFriendRadius(2), RCAddFriendMargin(2), 10.0, NO, NO);
    }

    // Favorites
    if ([vcName containsString:@"Fav"] && ![vcName containsString:@"Setting"]) {
        return RCMakeCustomStyle(RCFavoritesEnabled(1), RCFavoritesRadius(1), RCFavoritesMargin(1), 10.0, NO, NO);
    }

    // Payment / Service Notice
    if ([vcName containsString:@"WCPay"] && [vcName containsString:@"Detail"]) {
        return RCMakeCustomStyle(RCPaymentEnabled(0), RCPaymentRadius(0), RCPaymentMargin(0), 10.0, NO, NO);
    }

    // RedPacket Recipient & Transfer Payee
    if ([vcName containsString:@"RedEnvelopes"] && [vcName containsString:@"Member"]) {
        return RCMakeCardStyle(RCAreaRedRecipientList, 10.0, RCDepthHome, NO);
    }
    if ([vcName containsString:@"Transfer"] && [vcName containsString:@"Select"]) {
        return RCMakeCardStyle(RCAreaTransferPayeeList, 10.0, RCDepthHome, NO);
    }

    // Merged chat record detail
    if ([vcName isEqualToString:@"MsgRecordDetailViewController"]) {
        return RCMakeCustomStyle(RCChatCornerEnabled(RCChatCornerRecord),
                                 RCChatCornerRadius(RCChatCornerRecord),
                                 RCRecordMessageMargin(),
                                 RCRecordMessageSpacing(),
                                 NO, NO);
    }

    // Forward SessionSelectView
    if ([vcName isEqualToString:@"SessionSelectController"] || [vcName isEqualToString:@"ForwardMessageLogicController"]) {
        double sp = RCCardSpacingForPage(RCPageForward);
        if (section == 0) {
            return RCMakeCustomStyle(RCChatCornerEnabled(RCForwardCornerPinned),
                                     RCChatCornerRadius(RCForwardCornerPinned),
                                     RCForwardCardMargin(RCForwardCornerPinned),
                                     sp, NO, NO);
        }
        return RCMakeCustomStyle(RCChatCornerEnabled(RCForwardCornerOrdinary),
                                 RCChatCornerRadius(RCForwardCornerOrdinary),
                                 RCForwardCardMargin(RCForwardCornerOrdinary),
                                 sp, NO, NO);
    }

    return none;
}

@implementation RCCardCanvasView

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.userInteractionEnabled = NO;
        self.accessibilityElementsHidden = YES;
        self.backgroundColor = [UIColor clearColor];
        self.opaque = NO;
        self.layer.zPosition = -1.0;
        _cardLayers = [NSMutableArray array];
    }
    return self;
}

- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection {
    [super traitCollectionDidChange:previousTraitCollection];
    if ([self.traitCollection hasDifferentColorAppearanceComparedToTraitCollection:previousTraitCollection]) {
        self.lastLayoutSignature = nil;
        UITableView *tv = self.tableView;
        if (tv) [self syncWithTableView:tv];
    }
}

- (void)syncWithTableView:(UITableView *)tableView {
    if (!tableView || !tableView.window) return;
    self.tableView = tableView;
    CGRect bounds = tableView.bounds;
    if (bounds.size.width < 40.0 || bounds.size.height < 40.0) return;

    // Position the canvas directly over the visible bounds (in tableView's content coordinate system)
    if (!CGRectEqualToRect(self.frame, bounds)) {
        [CATransaction begin];
        [CATransaction setDisableActions:YES];
        self.frame = bounds;
        [CATransaction commit];
    }

    NSArray<UITableViewCell *> *visible = tableView.visibleCells;
    if (visible.count == 0) {
        for (CALayer *l in self.cardLayers) l.hidden = YES;
        return;
    }

    // Group visible cells by section (each cell rect converted to self.bounds)
    NSMutableDictionary<NSNumber *, NSValue *> *sectionRects = [NSMutableDictionary dictionary];
    NSMutableArray<NSNumber *> *orderedSections = [NSMutableArray array];
    for (UITableViewCell *cell in visible) {
        if (cell.hidden || cell.alpha < 0.01) continue;
        NSIndexPath *ip = [tableView indexPathForCell:cell];
        if (!ip) continue;
        NSNumber *secKey = @(ip.section);
        CGRect cf = [cell convertRect:cell.bounds toView:self];
        if (CGRectIsEmpty(cf)) continue;
        NSValue *existing = sectionRects[secKey];
        if (!existing) {
            sectionRects[secKey] = [NSValue valueWithCGRect:cf];
            [orderedSections addObject:secKey];
        } else {
            CGRect r = CGRectUnion(existing.CGRectValue, cf);
            sectionRects[secKey] = [NSValue valueWithCGRect:r];
        }
    }

    // Build cards for active sections
    NSMutableArray<NSDictionary *> *cards = [NSMutableArray array];
    NSMutableString *sig = [NSMutableString stringWithFormat:@"%.0f:", bounds.size.width];
    BOOL isDark = (self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark);
    [sig appendFormat:@"%d:", isDark ? 1 : 0];

    for (NSNumber *secNum in orderedSections) {
        NSInteger sec = secNum.integerValue;
        RCSectionCardStyle st = RCResolveSectionStyle(tableView, sec);
        if (!st.active || st.preserveExistingBg) continue;
        CGRect r = sectionRects[secNum].CGRectValue;
        CGFloat x = st.margin;
        CGFloat w = MAX(0.0, bounds.size.width - st.margin * 2.0);
        if (w < 20.0) continue;
        CGRect cardRect = CGRectMake(x, r.origin.y, w, r.size.height);
        [cards addObject:@{
            @"rect": [NSValue valueWithCGRect:cardRect],
            @"radius": @(st.radius),
            @"depth": @(st.depthShadow && !(isDark && st.skipDarkShadow))
        }];
        [sig appendFormat:@"%ld:%.1f,%.1f,%.1f,%.1f,%.1f;",
         (long)sec, cardRect.origin.x, cardRect.origin.y, cardRect.size.width, cardRect.size.height, st.radius];
    }

    if ([sig isEqualToString:self.lastLayoutSignature]) return;
    self.lastLayoutSignature = sig;

    while (self.cardLayers.count < cards.count) {
        CALayer *l = [CALayer layer];
        l.cornerCurve = kCACornerCurveContinuous;
        [self.layer addSublayer:l];
        [self.cardLayers addObject:l];
    }

    UIColor *fill = RCCardSurfaceColor(self.traitCollection);
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    for (NSUInteger i = 0; i < self.cardLayers.count; i++) {
        CALayer *l = self.cardLayers[i];
        if (i >= cards.count) {
            l.hidden = YES;
            continue;
        }
        NSDictionary *info = cards[i];
        CGRect rect = [info[@"rect"] CGRectValue];
        CGFloat radius = [info[@"radius"] doubleValue];
        CGFloat clampedR = MIN(radius, MIN(rect.size.width, rect.size.height) * 0.5);
        BOOL depth = [info[@"depth"] boolValue];

        l.hidden = NO;
        l.frame = rect;
        l.cornerCurve = kCACornerCurveContinuous;
        l.cornerRadius = clampedR;
        l.backgroundColor = fill.CGColor;
        if (depth) {
            l.shadowColor = [UIColor blackColor].CGColor;
            l.shadowOpacity = isDark ? 0.25f : 0.08f;
            l.shadowOffset = CGSizeMake(0, 3);
            l.shadowRadius = 8.0;
        } else {
            l.shadowOpacity = 0.0f;
        }
    }
    [CATransaction commit];
}

@end

static void RCRefreshTableViewCards(UITableView *tableView) {
    if (!tableView || !tableView.window || RCIsInsideProtectedContainer(tableView)) return;
    UIViewController *vc = RCOwningViewController(tableView);
    if (!vc || [vc isKindOfClass:[RCSettingsController class]]) return;

    // Check if at least section 0 or visible cells want card styling
    RCSectionCardStyle s0 = RCResolveSectionStyle(tableView, 0);
    BOOL anyActive = s0.active;
    BOOL preserveBg = s0.preserveExistingBg;
    if (!anyActive && tableView.visibleCells.count > 0) {
        NSIndexPath *ip = [tableView indexPathForCell:tableView.visibleCells.firstObject];
        if (ip) {
            RCSectionCardStyle sv = RCResolveSectionStyle(tableView, ip.section);
            anyActive = sv.active;
            preserveBg = sv.preserveExistingBg;
        }
    }

    RCCardCanvasView *canvas = objc_getAssociatedObject(tableView, &kRCCanvasKey);
    if (!anyActive) {
        if (canvas) canvas.hidden = YES;
        UIColor *savedTableBg = objc_getAssociatedObject(tableView, &kRCTableOrigBgKey);
        if (savedTableBg) {
            tableView.backgroundColor = savedTableBg;
            objc_setAssociatedObject(tableView, &kRCTableOrigBgKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        return;
    }

    if (!preserveBg && !tableView.backgroundView && !RCViewHasGlassPlatter(tableView)) {
        if (!objc_getAssociatedObject(tableView, &kRCTableOrigBgKey) && tableView.backgroundColor) {
            objc_setAssociatedObject(tableView, &kRCTableOrigBgKey, tableView.backgroundColor, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        UIColor *groupedBg = [UIColor systemGroupedBackgroundColor];
        if (tableView.backgroundColor != groupedBg) {
            tableView.backgroundColor = groupedBg;
        }
    }

    if (!canvas) {
        canvas = [[RCCardCanvasView alloc] initWithFrame:tableView.bounds];
        objc_setAssociatedObject(tableView, &kRCCanvasKey, canvas, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    if (canvas.superview != tableView) {
        [tableView insertSubview:canvas atIndex:0];
    } else if (tableView.subviews.firstObject != canvas) {
        [tableView sendSubviewToBack:canvas];
    }
    canvas.hidden = NO;
    [canvas syncWithTableView:tableView];

    for (UITableViewCell *cell in tableView.visibleCells) {
        RCApplyStyleToCell(cell, tableView);
    }
    RCStyleContactsExtras(tableView);
}

static void RCApplyStyleToCell(UITableViewCell *cell, UITableView *tableView) {
    if (!cell || !tableView || RCIsInsideProtectedContainer(cell)) return;
    NSIndexPath *ip = [tableView indexPathForCell:cell];
    if (!ip) return;
    RCSectionCardStyle st = RCResolveSectionStyle(tableView, ip.section);
    if (!st.active) {
        UIColor *origBg = objc_getAssociatedObject(cell, &kRCOrigBgColorKey);
        if (origBg) {
            cell.backgroundColor = origBg;
            objc_setAssociatedObject(cell, &kRCOrigBgColorKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        return;
    }

    // Indent cell horizontally to match card margin without triggering recursion
    CGFloat tableW = tableView.bounds.size.width;
    CGFloat targetW = MAX(40.0, tableW - st.margin * 2.0);
    CGRect cf = cell.frame;
    if (tableW > 80.0 && (fabs(cf.origin.x - st.margin) > 0.5 || fabs(cf.size.width - targetW) > 0.5)) {
        if (![objc_getAssociatedObject(cell, &kRCApplyingFrameKey) boolValue]) {
            objc_setAssociatedObject(cell, &kRCApplyingFrameKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            cell.frame = CGRectMake(st.margin, cf.origin.y, targetW, cf.size.height);
            objc_setAssociatedObject(cell, &kRCApplyingFrameKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
    }

    if (!st.preserveExistingBg && !RCViewHasGlassPlatter(cell)) {
        if (!objc_getAssociatedObject(cell, &kRCOrigBgColorKey) && cell.backgroundColor) {
            objc_setAssociatedObject(cell, &kRCOrigBgColorKey, cell.backgroundColor, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        if (cell.backgroundColor != [UIColor clearColor]) {
            cell.backgroundColor = [UIColor clearColor];
        }
        if (cell.backgroundView && !RCIsGlassLayerOrView(cell.backgroundView)) {
            cell.backgroundView.hidden = YES;
        }
    }

    // Round top/bottom row corners for clean selection highlight clipping
    NSInteger rowsInSec = [tableView numberOfRowsInSection:ip.section];
    BOOL isFirst = (ip.row == 0);
    BOOL isLast = (ip.row == rowsInSec - 1);
    CACornerMask mask = 0;
    if (isFirst) mask |= (kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner);
    if (isLast) mask |= (kCALayerMinXMaxYCorner | kCALayerMaxXMaxYCorner);

    CGFloat r = (mask != 0) ? st.radius : 0.0;
    RCApplyRadiusToView(cell, r, mask, (mask != 0));
    if (cell.selectedBackgroundView) {
        RCApplyRadiusToView(cell.selectedBackgroundView, r, mask, YES);
    }

    if (RCDisableInterfaceSeparator()) {
        cell.separatorInset = UIEdgeInsetsMake(0, 10000.0, 0, 0);
    }
}

static void RCHideHairlineIfNeeded(UIView *view) {
    if (!view || !RCDisableInterfaceSeparator()) return;
    CGRect b = view.bounds;
    BOOL isThinH = (b.size.height > 0.25 && b.size.height <= 0.60 && b.size.width > 12.0);
    BOOL isThinV = (b.size.width > 0.25 && b.size.width <= 0.60 && b.size.height > 12.0);
    if (!isThinH && !isThinV) return;
    if (RCIsGlassLayerOrView(view) || RCIsInsideProtectedContainer(view)) return;
    NSString *clsName = NSStringFromClass(view.class);
    if ([clsName containsString:@"Indicator"] || [clsName containsString:@"Slider"] ||
        [clsName containsString:@"Progress"] || [clsName containsString:@"Cursor"]) return;
    if (!view.hidden) {
        view.hidden = YES;
        objc_setAssociatedObject(view, &kRCSeparatorHiddenKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

void RCStyleSearchBar(UIView *searchBar, double radius, double margin, BOOL activeEntered) {
    if (!searchBar || RCIsInsideProtectedContainer(searchBar)) return;
    if (RCViewHasGlassPlatter(searchBar)) {
        RCApplyRadiusToView(searchBar, radius, kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner | kCALayerMinXMaxYCorner | kCALayerMaxXMaxYCorner, NO);
        return;
    }
    UIView *textField = RCIvarView(searchBar, "m_SearchTextField") ?: RCPropView(searchBar, @"searchTextField");
    if (!textField) {
        for (UIView *sub in searchBar.subviews) {
            if ([sub isKindOfClass:[UITextField class]]) { textField = sub; break; }
            for (UIView *sub2 in sub.subviews) {
                if ([sub2 isKindOfClass:[UITextField class]]) { textField = sub2; break; }
            }
            if (textField) break;
        }
    }
    CACornerMask all = kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner | kCALayerMinXMaxYCorner | kCALayerMaxXMaxYCorner;
    if (textField && !RCViewHasGlassPlatter(textField)) {
        RCApplyRadiusToView(textField, radius, all, YES);
        for (UIView *sub in textField.subviews) {
            NSString *sn = NSStringFromClass(sub.class);
            if ([sn containsString:@"Background"] && !RCIsGlassLayerOrView(sub)) {
                RCApplyRadiusToView(sub, radius, all, YES);
            }
        }
    }
    if (!activeEntered && margin > 0.0 && searchBar.superview) {
        CGFloat sw = searchBar.superview.bounds.size.width;
        if (sw > 120.0) {
            CGRect f = searchBar.frame;
            CGFloat targetW = MAX(80.0, sw - margin * 2.0);
            if (fabs(f.origin.x - margin) > 0.5 || fabs(f.size.width - targetW) > 0.5) {
                if (![objc_getAssociatedObject(searchBar, &kRCApplyingFrameKey) boolValue]) {
                    objc_setAssociatedObject(searchBar, &kRCApplyingFrameKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                    searchBar.frame = CGRectMake(margin, f.origin.y, targetW, f.size.height);
                    objc_setAssociatedObject(searchBar, &kRCApplyingFrameKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                }
            }
        }
    }
}

void RCRefreshAllVisibleWindows(void) {
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{ RCRefreshAllVisibleWindows(); });
        return;
    }
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *win in ((UIWindowScene *)scene).windows) {
            NSMutableArray<UIView *> *stack = [NSMutableArray arrayWithObject:win];
            while (stack.count > 0) {
                UIView *v = stack.lastObject;
                [stack removeLastObject];
                if ([v isKindOfClass:[UITableView class]]) {
                    RCCardCanvasView *canvas = objc_getAssociatedObject(v, &kRCCanvasKey);
                    canvas.lastLayoutSignature = nil;
                    [v setNeedsLayout];
                } else {
                    [v setNeedsLayout];
                }
                for (UIView *sub in v.subviews) {
                    if (stack.count < 2048) [stack addObject:sub];
                }
            }
        }
    }
}

void RCInstallCardEngine(void) {
    Class tvCls = [UITableView class];
    RCSwizzleVoid0(tvCls, @selector(layoutSubviews), ^(id selfObj) {
        RCRefreshTableViewCards((UITableView *)selfObj);
    });
    RCSwizzleVoid0(tvCls, @selector(reloadData), ^(id selfObj) {
        RCCardCanvasView *canvas = objc_getAssociatedObject(selfObj, &kRCCanvasKey);
        canvas.lastLayoutSignature = nil;
        RCRefreshTableViewCards((UITableView *)selfObj);
    });
    RCSwizzleVoid0(tvCls, @selector(endUpdates), ^(id selfObj) {
        RCCardCanvasView *canvas = objc_getAssociatedObject(selfObj, &kRCCanvasKey);
        canvas.lastLayoutSignature = nil;
        RCRefreshTableViewCards((UITableView *)selfObj);
    });

    Class cellCls = [UITableViewCell class];
    RCSwizzleVoid0(cellCls, @selector(layoutSubviews), ^(id selfObj) {
        UITableViewCell *cell = (UITableViewCell *)selfObj;
        for (UIView *p = cell.superview; p; p = p.superview) {
            if ([p isKindOfClass:[UITableView class]]) {
                RCApplyStyleToCell(cell, (UITableView *)p);
                break;
            }
        }
    });
    RCSwizzleVoid1Rect(cellCls, @selector(setFrame:), ^(id selfObj, __unused CGRect frame) {
        UITableViewCell *cell = (UITableViewCell *)selfObj;
        if ([objc_getAssociatedObject(cell, &kRCApplyingFrameKey) boolValue]) return;
        for (UIView *p = cell.superview; p; p = p.superview) {
            if ([p isKindOfClass:[UITableView class]]) {
                RCApplyStyleToCell(cell, (UITableView *)p);
                break;
            }
        }
    });
    RCSwizzleVoid0(cellCls, @selector(prepareForReuse), ^(id selfObj) {
        UITableViewCell *cell = (UITableViewCell *)selfObj;
        objc_setAssociatedObject(cell, &kRCSavedCellBgKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    });

    if (RCDisableInterfaceSeparator()) {
        RCSwizzleVoid0([UIView class], @selector(layoutSubviews), ^(id selfObj) {
            RCHideHairlineIfNeeded((UIView *)selfObj);
        });
        RCSwizzleVoid0([UIVisualEffectView class], @selector(layoutSubviews), ^(id selfObj) {
            RCHideHairlineIfNeeded((UIView *)selfObj);
        });
    }

    // Search bars across Home / Contacts / Settings / AddFriend / Payment / Favorites / RedPacket / Transfer
    for (NSString *sbName in @[@"WCSearchBar", @"MMUISearchBar"]) {
        Class cls = RCClass(sbName);
        if (!cls) continue;
        RCSwizzleVoid0(cls, @selector(layoutSubviews), ^(id selfObj) { RCAutoStyleSearchBar((UIView *)selfObj); });
        RCSwizzleVoid0(cls, @selector(didMoveToWindow), ^(id selfObj) { RCAutoStyleSearchBar((UIView *)selfObj); });
    }

    // Home Plus Menu & Swipe Action Menu
    Class plusMenu = RCClass(@"MainFrameActionFloatView");
    if (plusMenu) {
        RCSwizzleVoid0(plusMenu, @selector(layoutSubviews), ^(id selfObj) {
            if (RCAreaEnabled(RCAreaHomePlusMenu) && !RCViewHasGlassPlatter((UIView *)selfObj)) {
                RCApplyRadiusToView((UIView *)selfObj, RCAreaRadius(RCAreaHomePlusMenu),
                                    kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner | kCALayerMinXMaxYCorner | kCALayerMaxXMaxYCorner, YES);
            }
        });
    }
    Class swipePull = RCClass(@"UISwipeActionPullView");
    if (swipePull) {
        RCSwizzleVoid0(swipePull, @selector(layoutSubviews), ^(id selfObj) {
            if (RCAreaEnabled(RCAreaHomeSwipeMenu) && !RCViewHasGlassPlatter((UIView *)selfObj)) {
                RCApplyRadiusToView((UIView *)selfObj, RCAreaRadius(RCAreaHomeSwipeMenu),
                                    kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner | kCALayerMinXMaxYCorner | kCALayerMaxXMaxYCorner, YES);
            }
        });
    }

    // Home pinned fold bar control
    Class mfLogic = RCClass(@"MainFrameLogicController");
    if (mfLogic) {
        RCSwizzleBool0(mfLogic, NSSelectorFromString(@"canFoldTopSession"), ^BOOL(__unused id selfObj, BOOL origVal) {
            return (BOOL)(RCHomePinnedHideFold() ? NO : origVal);
        });
    }
    Class foldView = RCClass(@"MainFrameSectionFoldView");
    if (foldView) {
        RCSwizzleVoid0(foldView, @selector(layoutSubviews), ^(id selfObj) {
            UIView *v = (UIView *)selfObj;
            if (RCHomePinnedHideFold()) {
                v.hidden = YES;
            } else if (RCAreaEnabled(RCAreaHomePinned) && !RCViewHasGlassPlatter(v)) {
                RCApplyRadiusToView(v, RCAreaRadius(RCAreaHomePinned),
                                    kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner | kCALayerMinXMaxYCorner | kCALayerMaxXMaxYCorner, YES);
            }
        });
    }

    // Profile transparent navigation bar & pull background cleanup
    for (NSString *profVC in @[@"ContactInfoViewController", @"ChatRoomInfoViewController", @"OpenIMContactInfoViewController"]) {
        Class cls = RCClass(profVC);
        if (!cls) continue;
        RCSwizzleVoid1Bool(cls, @selector(viewWillAppear:), ^(id selfObj, __unused BOOL animated) {
            RCStyleProfileController((UIViewController *)selfObj);
        });
        RCSwizzleVoid0(cls, @selector(viewDidLayoutSubviews), ^(id selfObj) {
            RCStyleProfileController((UIViewController *)selfObj);
        });
    }
    Class mmVC = RCClass(@"MMUIViewController");
    if (mmVC) {
        RCSwizzleBool0(mmVC, NSSelectorFromString(@"useTransparentNavibar"), ^(id selfObj, BOOL origVal) {
            NSString *cn = NSStringFromClass(((NSObject *)selfObj).class);
            if (([cn isEqualToString:@"ContactInfoViewController"] || [cn isEqualToString:@"ChatRoomInfoViewController"]) &&
                RCProfileNavTransparentEnabled()) {
                return YES;
            }
            if ([cn isEqualToString:@"OpenIMContactInfoViewController"] && RCEnterpriseNavTransparentEnabled()) {
                return YES;
            }
            return origVal;
        });
    }
}

static void RCAutoStyleSearchBar(UIView *searchBar) {
    if (!searchBar || !searchBar.window || RCIsInsideProtectedContainer(searchBar)) return;
    UIViewController *vc = RCOwningViewController(searchBar);
    if (!vc || [vc isKindOfClass:[RCSettingsController class]]) return;
    NSString *cn = NSStringFromClass(vc.class);

    BOOL entered = NO;
    for (UIView *sub in searchBar.subviews) {
        if ([sub isKindOfClass:[UITextField class]] && ((UITextField *)sub).isFirstResponder) { entered = YES; break; }
    }

    if ([cn isEqualToString:@"NewMainFrameViewController"] || [cn isEqualToString:@"FTSHomeViewController"]) {
        RCAreaID a = ([cn isEqualToString:@"FTSHomeViewController"] || entered) ? RCAreaHomeSearchEntered : RCAreaHomeSearch;
        if (RCAreaEnabled(a)) RCStyleSearchBar(searchBar, RCAreaRadius(a), RCAreaMargin(a), a == RCAreaHomeSearchEntered);
    } else if ([cn isEqualToString:@"ContactsViewController"]) {
        RCAreaID a = entered ? RCAreaContactsSearchEntered : RCAreaContactsSearch;
        if (RCAreaEnabled(a)) RCStyleSearchBar(searchBar, RCAreaRadius(a), RCAreaMargin(a), entered);
    } else if ([cn isEqualToString:@"ContactsSearchController"] || [cn containsString:@"ContactsViewController"]) {
        RCAreaID a = ([cn isEqualToString:@"ContactsSearchController"] || entered) ? RCAreaContactsChildSearchEntered : RCAreaContactsChildSearch;
        if (RCAreaEnabled(a)) RCStyleSearchBar(searchBar, RCAreaRadius(a), RCAreaMargin(a), a == RCAreaContactsChildSearchEntered);
    } else if ([cn isEqualToString:@"NewSettingViewController"] || [cn isEqualToString:@"SettingSearchViewController"]) {
        RCAreaID a = ([cn isEqualToString:@"SettingSearchViewController"] || entered) ? RCAreaAppSettingsSearchEntered : RCAreaAppSettingsSearch;
        if (RCAreaEnabled(a)) RCStyleSearchBar(searchBar, RCAreaRadius(a), RCAreaMargin(a), a == RCAreaAppSettingsSearchEntered);
    } else if ([cn isEqualToString:@"AddFriendEntryViewController"]) {
        NSInteger idx = entered ? 1 : 0;
        if (RCAddFriendEnabled(idx)) RCStyleSearchBar(searchBar, RCAddFriendRadius(idx), 12.0, entered);
    } else if ([cn containsString:@"Fav"]) {
        if (RCFavoritesEnabled(0)) RCStyleSearchBar(searchBar, RCFavoritesRadius(0), 12.0, entered);
    } else if ([cn containsString:@"WCPay"]) {
        if (RCPaymentEnabled(2)) RCStyleSearchBar(searchBar, RCPaymentRadius(2), 12.0, entered);
    } else if ([cn containsString:@"RedEnvelopes"] && [cn containsString:@"Member"]) {
        RCAreaID a = entered ? RCAreaRedRecipientSearchEntered : RCAreaRedRecipientSearch;
        if (RCAreaEnabled(a)) RCStyleSearchBar(searchBar, RCAreaRadius(a), RCAreaMargin(a), entered);
    } else if ([cn containsString:@"Transfer"] && [cn containsString:@"Select"]) {
        RCAreaID a = entered ? RCAreaTransferPayeeSearchEntered : RCAreaTransferPayeeSearch;
        if (RCAreaEnabled(a)) RCStyleSearchBar(searchBar, RCAreaRadius(a), RCAreaMargin(a), entered);
    }
}

static void RCStyleContactsExtras(UITableView *tableView) {
    UIViewController *vc = RCOwningViewController(tableView);
    if (!vc) return;
    NSString *cn = NSStringFromClass(vc.class);

    BOOL hideIndex = NO;
    if ([cn isEqualToString:@"ContactsViewController"]) hideIndex = RCContactsHideRightIndex();
    else if ([cn containsString:@"RedEnvelopes"] && [cn containsString:@"Member"]) hideIndex = RCRedRecipientHideIndex();
    else if ([cn containsString:@"Transfer"] && [cn containsString:@"Select"]) hideIndex = RCTransferPayeeHideIndex();

    if (hideIndex) {
        for (UIView *sub in tableView.subviews) {
            if ([NSStringFromClass(sub.class) containsString:@"Index"]) sub.hidden = YES;
        }
    }

    if ([cn isEqualToString:@"ContactsViewController"]) {
        if (RCContactsFooterTransparent() && tableView.tableFooterView && !RCViewHasGlassPlatter(tableView.tableFooterView)) {
            tableView.tableFooterView.backgroundColor = [UIColor clearColor];
        }
        if (RCContactsHideFloatingHeaders()) {
            for (UIView *sub in tableView.subviews) {
                if ([sub isKindOfClass:[UITableViewHeaderFooterView class]] && sub.frame.origin.y <= tableView.contentOffset.y + tableView.adjustedContentInset.top + 2.0) {
                    sub.alpha = 0.0;
                }
            }
        }
    }
}

static void RCStyleProfileController(UIViewController *vc) {
    if (!vc || !vc.isViewLoaded) return;
    NSString *cn = NSStringFromClass(vc.class);
    BOOL wantPullClean = ([cn isEqualToString:@"ContactInfoViewController"] && RCProfilePullBackgroundEnabled()) ||
                         ([cn isEqualToString:@"OpenIMContactInfoViewController"] && RCEnterpriseNavTransparentEnabled());
    if (wantPullClean) {
        for (UIView *sub in vc.view.subviews) {
            if ([sub isKindOfClass:[UITableView class]]) {
                UIView *topHeader = ((UITableView *)sub).tableHeaderView;
                if (topHeader && !RCViewHasGlassPlatter(topHeader)) {
                    topHeader.backgroundColor = [UIColor clearColor];
                }
            }
        }
    }
}
