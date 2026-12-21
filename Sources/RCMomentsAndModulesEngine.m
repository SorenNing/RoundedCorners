#import "RCMomentsAndModulesEngine.h"
#import "RCCardEngine.h"
#import "RCPreferences.h"
#import "RCHooks.h"

static char kRCMomentsApplyingFrameKey;

static void RCStyleTimelineTableView(UITableView *tv);
static void RCStyleTimelineCellView(UIView *cell);
static void RCStyleOperateFloatView(UIView *floatView);
static void RCStyleCommentBgView(UIView *bgView);
static void RCStyleDecimalKeyboardView(UIView *kbView);
static void RCStyleRedEnvelopesController(UIViewController *vc);
static void RCStyleTransferController(UIViewController *vc);
static void RCStylePayMainCollectionCell(UIView *view);
static void RCStyleFavoritesNode(UIView *nodeView);

static inline CACornerMask RCEveryCornerMask(void) {
    return kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner | kCALayerMinXMaxYCorner | kCALayerMaxXMaxYCorner;
}

static void RCStyleTimelineTableView(UITableView *tv) {
    if (!tv || !tv.window || RCIsInsideProtectedContainer(tv)) return;
    if (!RCMomentsPostEnabled()) return;
    double r = RCMomentsPostRadius();
    double m = RCMomentsPostMargin();
    BOOL depth = RCDepthEnabled(RCDepthMomentsPost);
    BOOL skipDark = RCDepthSkipDark(RCDepthMomentsPost);
    BOOL isDark = (tv.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark);
    BOOL applyDepth = depth && !(isDark && skipDark);

    CGFloat w = tv.bounds.size.width;
    if (w < 120.0) return;
    CGFloat targetW = MAX(80.0, w - m * 2.0);
    UIColor *cardBg = isDark ? [UIColor colorWithRed:0.11 green:0.11 blue:0.118 alpha:1.0]
                             : [UIColor colorWithRed:1.0 green:1.0 blue:1.0 alpha:1.0];

    for (UITableViewCell *cell in tv.visibleCells) {
        if (cell.hidden || cell.alpha < 0.01) continue;
        NSString *cn = NSStringFromClass(cell.class);
        if ([cn containsString:@"Header"] || [cn containsString:@"Cover"]) continue;

        if ([cn containsString:@"Separator"] || [cn containsString:@"Banner"]) {
            if (RCMomentsExtraEnabled(2)) {
                double br = RCMomentsExtraRadius(2);
                RCApplyRadiusToView(cell, br, RCEveryCornerMask(), !RCViewHasGlassPlatter(cell));
            }
            continue;
        }

        CGRect f = cell.frame;
        if (fabs(f.origin.x - m) > 0.5 || fabs(f.size.width - targetW) > 0.5) {
            if (![objc_getAssociatedObject(cell, &kRCMomentsApplyingFrameKey) boolValue]) {
                objc_setAssociatedObject(cell, &kRCMomentsApplyingFrameKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                cell.frame = CGRectMake(m, f.origin.y, targetW, f.size.height);
                objc_setAssociatedObject(cell, &kRCMomentsApplyingFrameKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            }
        }
        if (!RCViewHasGlassPlatter(cell)) {
            cell.backgroundColor = cardBg;
            RCApplyRadiusToView(cell, r, RCEveryCornerMask(), !applyDepth);
            if (applyDepth) {
                [CATransaction begin];
                [CATransaction setDisableActions:YES];
                cell.layer.shadowColor = [UIColor blackColor].CGColor;
                cell.layer.shadowOpacity = isDark ? 0.24f : 0.08f;
                cell.layer.shadowOffset = CGSizeMake(0, 3);
                cell.layer.shadowRadius = 7.0;
                [CATransaction commit];
            } else {
                cell.layer.shadowOpacity = 0.0f;
            }
        }
    }
}

static void RCStyleTimelineCellView(UIView *cell) {
    if (!cell || !cell.window || RCIsInsideProtectedContainer(cell)) return;
    if (RCMomentsMediaEnabled()) {
        double mr = RCMomentsMediaRadius();
        for (UIView *sub in cell.subviews) {
            NSString *cn = NSStringFromClass(sub.class);
            if ([cn containsString:@"Video"] || [cn containsString:@"Image"] || [cn containsString:@"Media"] || [cn containsString:@"Finder"]) {
                if (sub.bounds.size.width >= 36.0 && sub.bounds.size.height >= 36.0 && !RCViewHasGlassPlatter(sub)) {
                    RCApplyRadiusToView(sub, mr, RCEveryCornerMask(), YES);
                }
            }
        }
    }
}

static void RCStyleOperateFloatView(UIView *floatView) {
    if (!floatView || RCIsInsideProtectedContainer(floatView)) return;
    if (!RCMomentsExtraEnabled(0)) return;
    double r = RCMomentsExtraRadius(0);
    if (!RCViewHasGlassPlatter(floatView)) {
        RCApplyRadiusToView(floatView, r, RCEveryCornerMask(), YES);
    }
}

static void RCStyleCommentBgView(UIView *bgView) {
    if (!bgView || RCIsInsideProtectedContainer(bgView)) return;
    if (!RCMomentsExtraEnabled(1)) return;
    double r = RCMomentsExtraRadius(1);
    if (!RCViewHasGlassPlatter(bgView)) {
        RCApplyRadiusToView(bgView, r, RCEveryCornerMask(), YES);
    }
}

static void RCStyleDecimalKeyboardView(UIView *kbView) {
    if (!kbView || !kbView.window || RCIsInsideProtectedContainer(kbView)) return;
    if (!RCRedKeyboardEnabled()) return;
    double r = RCRedKeyboardRadius();
    NSMutableArray<UIView *> *stack = [NSMutableArray arrayWithObject:kbView];
    while (stack.count > 0) {
        UIView *v = stack.lastObject;
        [stack removeLastObject];
        if (v != kbView && ([v isKindOfClass:[UIButton class]] || [NSStringFromClass(v.class) containsString:@"Key"])) {
            CGSize sz = v.bounds.size;
            if (sz.width >= 24.0 && sz.height >= 24.0 && !RCViewHasGlassPlatter(v)) {
                RCApplyRadiusToView(v, r, RCEveryCornerMask(), YES);
            }
        }
        for (UIView *sub in v.subviews) {
            if (stack.count < 256) [stack addObject:sub];
        }
    }
}

static void RCStyleRedEnvelopesController(UIViewController *vc) {
    if (!vc || !vc.isViewLoaded) return;
    BOOL isGroup = [NSStringFromClass(vc.class) containsString:@"Group"];
    NSInteger idx = isGroup ? 1 : 0;
    if (!RCRedPacketEnabled(idx)) return;
    double pageR = RCRedPacketPageRadius(idx);

    NSMutableArray<UIView *> *stack = [NSMutableArray arrayWithObject:vc.view];
    while (stack.count > 0) {
        UIView *v = stack.lastObject;
        [stack removeLastObject];
        if (v != vc.view && !RCViewHasGlassPlatter(v) && !RCIsInsideProtectedContainer(v)) {
            CGSize sz = v.bounds.size;
            if ([v isKindOfClass:[UIButton class]] && sz.width > 100.0 && sz.height >= 36.0) {
                RCApplyRadiusToView(v, pageR, RCEveryCornerMask(), YES);
            } else if (sz.width > 200.0 && sz.height >= 44.0 && sz.height <= 160.0 &&
                       v.backgroundColor && v.backgroundColor != [UIColor clearColor]) {
                RCApplyRadiusToView(v, pageR, RCEveryCornerMask(), YES);
            }
        }
        for (UIView *sub in v.subviews) {
            if (stack.count < 512) [stack addObject:sub];
        }
    }
}

static void RCStyleTransferController(UIViewController *vc) {
    if (!vc || !vc.isViewLoaded || !RCTransferEnabled()) return;
    double r = RCRedKeyboardRadius();
    for (UIView *sub in vc.view.subviews) {
        if ([NSStringFromClass(sub.class) containsString:@"Keyboard"]) {
            RCStyleDecimalKeyboardView(sub);
        } else if (sub.bounds.size.width > 200.0 && sub.bounds.size.height >= 48.0 &&
                   sub.backgroundColor && sub.backgroundColor != [UIColor clearColor] && !RCViewHasGlassPlatter(sub)) {
            RCApplyRadiusToView(sub, r, RCEveryCornerMask(), YES);
        }
    }
}

static void RCStylePayMainCollectionCell(UIView *view) {
    if (!view || RCIsInsideProtectedContainer(view)) return;
    if (!RCServiceEnabled(0)) return;
    double r = RCServiceRadius(0);
    if (!RCViewHasGlassPlatter(view)) {
        RCApplyRadiusToView(view, r, RCEveryCornerMask(), YES);
    }
}

static void RCStyleFavoritesNode(UIView *nodeView) {
    if (!nodeView || RCIsInsideProtectedContainer(nodeView)) return;
    if (!RCFavoritesEnabled(1)) return;
    double r = RCFavoritesRadius(1);
    if (!RCViewHasGlassPlatter(nodeView)) {
        RCApplyRadiusToView(nodeView, r, RCEveryCornerMask(), YES);
    }
}

void RCInstallMomentsAndModulesEngine(void) {
    // 1. Moments Timeline & Cells & Menus & Comments
    Class tlTable = RCClass(@"WCTimelineTableView");
    if (tlTable) {
        RCSwizzleVoid0(tlTable, @selector(layoutSubviews), ^(id selfObj) { RCStyleTimelineTableView((UITableView *)selfObj); });
        RCSwizzleVoid1Obj(tlTable, @selector(traitCollectionDidChange:), ^(id selfObj, __unused id prev) { RCStyleTimelineTableView((UITableView *)selfObj); });
    }
    for (NSString *tlCell in @[@"WCTimeLineCellView", @"WCListBaseCellView"]) {
        Class cls = RCClass(tlCell);
        if (!cls) continue;
        RCSwizzleVoid0(cls, @selector(layoutSubviews), ^(id selfObj) { RCStyleTimelineCellView((UIView *)selfObj); });
    }
    Class snsVideo = RCClass(@"WCSNSNodeVideoView");
    if (snsVideo) {
        RCSwizzleVoid0(snsVideo, @selector(layoutSubviews), ^(id selfObj) {
            if (RCMomentsMediaEnabled() && !RCViewHasGlassPlatter((UIView *)selfObj)) {
                RCApplyRadiusToView((UIView *)selfObj, RCMomentsMediaRadius(), RCEveryCornerMask(), YES);
            }
        });
    }
    Class opFloat = RCClass(@"WCOperateFloatView");
    if (opFloat) {
        RCSwizzleVoid1Rect(opFloat, @selector(setFrame:), ^(id selfObj, __unused CGRect rect) { RCStyleOperateFloatView((UIView *)selfObj); });
        RCSwizzleVoid0(opFloat, @selector(layoutSubviews), ^(id selfObj) { RCStyleOperateFloatView((UIView *)selfObj); });
    }
    Class commentBg = RCClass(@"WCCommentBackgroundView");
    if (commentBg) {
        RCSwizzleVoid1Bool(commentBg, NSSelectorFromString(@"setShowsTopCorners:"), ^(id selfObj, __unused BOOL flag) {
            RCStyleCommentBgView((UIView *)selfObj);
        });
        RCSwizzleVoid0(commentBg, @selector(layoutSubviews), ^(id selfObj) { RCStyleCommentBgView((UIView *)selfObj); });
    }

    // 2. Moments input bar
    Class baseTLVC = RCClass(@"WCBaseTimelineViewController");
    if (baseTLVC) {
        RCSwizzleVoid0(baseTLVC, @selector(viewDidLayoutSubviews), ^(id selfObj) {
            if (!RCMomentsInputEnabled()) return;
            UIViewController *vc = (UIViewController *)selfObj;
            UIView *tool = RCIvarView(vc, "_inputToolView") ?: RCIvarView(vc, "m_inputToolView");
            if (tool && !RCViewHasGlassPlatter(tool)) {
                RCApplyRadiusToView(tool, RCMomentsInputTopRadius(), kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner, NO);
                UIView *tv = RCIvarView(tool, "_textView") ?: RCIvarView(tool, "m_textView");
                if (tv && !RCViewHasGlassPlatter(tv)) {
                    RCApplyRadiusToView(tv, RCMomentsInputRadius(), RCEveryCornerMask(), YES);
                }
            }
        });
    }

    // 3. RedPacket, Transfer & Decimal Keyboard
    Class decKb = RCClass(@"WCPayDecimalKeyboardView");
    if (decKb) {
        RCSwizzleVoid0(decKb, @selector(layoutSubviews), ^(id selfObj) { RCStyleDecimalKeyboardView((UIView *)selfObj); });
        RCSwizzleVoid0(decKb, @selector(didMoveToWindow), ^(id selfObj) { RCStyleDecimalKeyboardView((UIView *)selfObj); });
    }
    Class makeRedVC = RCClass(@"WCRedEnvelopesMakeRedEnvelopesViewController");
    if (makeRedVC) {
        RCSwizzleVoid0(makeRedVC, @selector(viewDidLayoutSubviews), ^(id selfObj) { RCStyleRedEnvelopesController((UIViewController *)selfObj); });
        RCSwizzleVoid0(makeRedVC, NSSelectorFromString(@"reloadContentView"), ^(id selfObj) { RCStyleRedEnvelopesController((UIViewController *)selfObj); });
    }
    Class transferVC = RCClass(@"WCPayTransferMoneyViewController");
    if (transferVC) {
        RCSwizzleVoid0(transferVC, @selector(viewDidLayoutSubviews), ^(id selfObj) { RCStyleTransferController((UIViewController *)selfObj); });
    }

    // 4. Service / Wallet & Favorites
    Class payMain = RCClass(@"WCPayMainViewControllerV2");
    if (payMain) {
        RCSwizzleVoid0(payMain, @selector(viewDidLayoutSubviews), ^(id selfObj) {
            UIViewController *vc = (UIViewController *)selfObj;
            for (UIView *sub in vc.view.subviews) {
                if ([sub isKindOfClass:[UICollectionView class]]) {
                    for (UICollectionViewCell *cell in ((UICollectionView *)sub).visibleCells) {
                        RCStylePayMainCollectionCell(cell);
                    }
                }
            }
        });
    }
    Class favNode = RCClass(@"FavRecordBaseNodeView");
    if (favNode) {
        RCSwizzleVoid0(favNode, @selector(layoutSubviews), ^(id selfObj) { RCStyleFavoritesNode((UIView *)selfObj); });
    }
    Class favFilter = RCClass(@"FavSearchExtendFilterPanel");
    if (favFilter) {
        RCSwizzleVoid0(favFilter, @selector(layoutSubviews), ^(id selfObj) {
            if (!RCFavoritesEnabled(2)) return;
            double r = RCFavoritesRadius(2);
            for (UIView *sub in ((UIView *)selfObj).subviews) {
                if ([sub isKindOfClass:[UIButton class]] && !RCViewHasGlassPlatter(sub)) {
                    RCApplyRadiusToView(sub, r, RCEveryCornerMask(), YES);
                }
            }
        });
    }
}