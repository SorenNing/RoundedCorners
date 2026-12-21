#import "RCChatEngine.h"
#import "RCCardEngine.h"
#import "RCPreferences.h"
#import "RCHooks.h"

static char kRCAvatarOrigBorderWKey;

static void RCStyleAvatarView(UIView *avatarView);
static void RCStyleCommonMessageCell(UIView *cell);
static void RCStyleMediaMessageCell(UIView *cell, RCChatCornerID cornerID);
static void RCStyleReaderMessageCell(UIView *cell);
static void RCStyleEmoticonCell(UIView *cell, RCChatCornerID cornerID);
static void RCStyleInputToolView(UIView *toolView);
static void RCStyleReferView(UIView *referView);
static void RCStyleTipsBannerView(UIView *tipsView);
static void RCStyleShareConfirmView(UIView *sheetView);
static void RCStyleSessionSelectView(UIView *selectView);
static void RCStyleForwardOtherAppsSheet(UIView *sheetView);

static inline CACornerMask RCAllCornersMask(void) {
    return kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner | kCALayerMinXMaxYCorner | kCALayerMaxXMaxYCorner;
}

static inline CACornerMask RCTopCornersMask(void) {
    return kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;
}

static void RCStyleViewRecursiveImages(UIView *root, CGFloat radius, NSInteger depth) {
    if (!root || depth <= 0 || root.hidden) return;
    if (RCIsGlassLayerOrView(root) || RCIsInsideProtectedContainer(root)) return;
    if ([root isKindOfClass:[UIImageView class]] && root.bounds.size.width >= 24.0 && root.bounds.size.height >= 24.0) {
        RCApplyRadiusToView(root, radius, RCAllCornersMask(), YES);
    }
    if (root.subviews.count > 48) return;
    for (UIView *sub in root.subviews) {
        RCStyleViewRecursiveImages(sub, radius, depth - 1);
    }
}

static void RCStyleAvatarView(UIView *avatarView) {
    if (!avatarView || !avatarView.window || RCIsInsideProtectedContainer(avatarView)) return;
    if (!RCChatCornerEnabled(RCChatCornerAvatar)) return;

    CGSize sz = avatarView.bounds.size;
    if (sz.width < 12.0 || sz.height < 12.0 || sz.width > 360.0) return;

    double pct = RCChatCornerRadius(RCChatCornerAvatar);
    CGFloat radius = MIN(sz.width, sz.height) * 0.5 * (pct / 100.0);
    RCApplyRadiusToView(avatarView, radius, RCAllCornersMask(), YES);

    UIView *imgView = RCIvarView(avatarView, "m_headImageView") ?: RCIvarView(avatarView, "_imageView");
    if (imgView) RCApplyRadiusToView(imgView, radius, RCAllCornersMask(), YES);
    for (UIView *sub in avatarView.subviews) {
        if ([sub isKindOfClass:[UIImageView class]] && fabs(sub.bounds.size.width - sz.width) < 4.0) {
            RCApplyRadiusToView(sub, radius, RCAllCornersMask(), YES);
        }
    }

    double bw = RCAvatarBorderWidth();
    if (bw > 0.01) {
        if (!objc_getAssociatedObject(avatarView, &kRCAvatarOrigBorderWKey)) {
            objc_setAssociatedObject(avatarView, &kRCAvatarOrigBorderWKey, @(avatarView.layer.borderWidth), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        BOOL isDark = (avatarView.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark);
        UIColor *bc = RCAvatarBorderColor(isDark);
        [CATransaction begin];
        [CATransaction setDisableActions:YES];
        avatarView.layer.borderWidth = bw;
        avatarView.layer.borderColor = bc.CGColor;
        [CATransaction commit];
    } else {
        NSNumber *orig = objc_getAssociatedObject(avatarView, &kRCAvatarOrigBorderWKey);
        if (orig) {
            [CATransaction begin];
            [CATransaction setDisableActions:YES];
            avatarView.layer.borderWidth = orig.doubleValue;
            [CATransaction commit];
            objc_setAssociatedObject(avatarView, &kRCAvatarOrigBorderWKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
    }
}

static void RCStyleCommonMessageCell(UIView *cell) {
    if (!cell || !cell.window || RCIsInsideProtectedContainer(cell)) return;

    // 1) Message Bubble (respect WeChatGlassPlatter if attached)
    if (RCChatCornerEnabled(RCChatCornerBubble) && !RCViewHasGlassPlatter(cell)) {
        CGFloat r = RCChatCornerRadius(RCChatCornerBubble);
        UIView *bgView = RCIvarView(cell, "m_bgImageView") ?: RCIvarView(cell, "m_contentBgImageView") ?: RCIvarView(cell, "_plainBgView");
        if (bgView && !RCViewHasGlassPlatter(bgView)) {
            RCApplyRadiusToView(bgView, r, RCAllCornersMask(), YES);
        }
        UIView *maskView = RCIvarView(cell, "m_maskImageView");
        if (maskView && !RCViewHasGlassPlatter(maskView)) {
            RCApplyRadiusToView(maskView, r, RCAllCornersMask(), YES);
        }
    }

    // 2) Embedded Reply / Reference Bubble
    if (RCChatCornerEnabled(RCChatCornerReference)) {
        UIView *replyView = RCIvarView(cell, "m_msgReplyView") ?: RCPropView(cell, @"msgReplyView");
        if (replyView) {
            RCStyleReferView(replyView);
        }
    }

    // 3) Voice Transcript / Text Translation View
    if (RCChatCornerEnabled(RCChatCornerVoiceTranscript)) {
        double rDone = RCChatCornerRadius(RCChatCornerVoiceTranscript);
        double rPend = RCChatCornerRadius(RCChatCornerVoiceTranscriptPending);
        UIView *transView = RCIvarView(cell, "m_translateView") ?: RCIvarView(cell, "m_voiceTranslateView");
        if (transView) {
            BOOL translating = NO;
            for (UIView *sub in transView.subviews) {
                if ([sub isKindOfClass:[UIActivityIndicatorView class]] && !sub.hidden) {
                    translating = YES;
                    break;
                }
            }
            RCApplyRadiusToView(transView, translating ? rPend : rDone, RCAllCornersMask(), !RCViewHasGlassPlatter(transView));
        }
    }
}

static void RCStyleMediaMessageCell(UIView *cell, RCChatCornerID cornerID) {
    if (!cell || !cell.window || RCIsInsideProtectedContainer(cell)) return;
    if (!RCChatCornerEnabled(cornerID)) return;
    CGFloat r = RCChatCornerRadius(cornerID);

    UIView *contentView = RCIvarView(cell, "m_contentView") ?: RCIvarView(cell, "m_imageView") ?: RCIvarView(cell, "m_bgImageView");
    if (contentView && !RCViewHasGlassPlatter(contentView)) {
        RCApplyRadiusToView(contentView, r, RCAllCornersMask(), YES);
    }
    UIView *thumb = RCIvarView(cell, "m_thumbImageView") ?: RCIvarView(cell, "m_videoThumbView");
    if (thumb) {
        RCApplyRadiusToView(thumb, r, RCAllCornersMask(), YES);
    }
    if (cornerID == RCChatCornerFile) {
        UIView *card = RCIvarView(cell, "m_bgImageView") ?: RCIvarView(cell, "m_maskImageView");
        if (card && !RCViewHasGlassPlatter(card)) {
            RCApplyRadiusToView(card, r, RCAllCornersMask(), YES);
        }
    }
    RCStyleViewRecursiveImages(cell, r, 3);
}

static void RCStyleReaderMessageCell(UIView *cell) {
    if (!cell || !cell.window || RCIsInsideProtectedContainer(cell)) return;
    if (!RCChatCornerEnabled(RCChatCornerFile)) return;
    CGFloat r = RCChatCornerRadius(RCChatCornerFile);
    UIView *content = RCIvarView(cell, "m_contentView") ?: cell.subviews.firstObject;
    if (content && content.bounds.size.width > 120.0 && !RCViewHasGlassPlatter(content)) {
        RCApplyRadiusToView(content, r, RCAllCornersMask(), YES);
    }
}

static void RCStyleEmoticonCell(UIView *cell, RCChatCornerID cornerID) {
    if (!cell || !cell.window || RCIsInsideProtectedContainer(cell)) return;
    if (!RCChatCornerEnabled(cornerID)) return;
    CGFloat r = RCChatCornerRadius(cornerID);
    if (!RCViewHasGlassPlatter(cell)) {
        RCApplyRadiusToView(cell, r, RCAllCornersMask(), YES);
    }
    RCStyleViewRecursiveImages(cell, r, 3);

    if (cornerID == RCChatCornerStickerPreview) {
        CGFloat btnR = RCChatCornerRadius(RCChatCornerStickerPreviewButtons);
        for (UIView *sub in cell.subviews) {
            if ([sub isKindOfClass:[UIButton class]] && !RCViewHasGlassPlatter(sub)) {
                RCApplyRadiusToView(sub, btnR, RCAllCornersMask(), YES);
            }
        }
    }
}

static void RCStyleInputToolView(UIView *toolView) {
    if (!toolView || !toolView.window || RCIsInsideProtectedContainer(toolView)) return;

    if (RCChatCornerEnabled(RCChatCornerInputOuter) && !RCViewHasGlassPlatter(toolView)) {
        CGFloat rOuter = RCChatCornerRadius(RCChatCornerInputOuter);
        RCApplyRadiusToView(toolView, rOuter, RCTopCornersMask(), NO);
    }

    if (RCChatCornerEnabled(RCChatCornerInputInner)) {
        CGFloat rInner = RCChatCornerRadius(RCChatCornerInputInner);
        UIView *growText = RCIvarView(toolView, "_textView") ?: RCIvarView(toolView, "m_textView");
        if (growText && !RCViewHasGlassPlatter(growText)) {
            RCApplyRadiusToView(growText, rInner, RCAllCornersMask(), YES);
        }
        UIView *growBg = RCIvarView(toolView, "_backgroundView");
        if (growBg && !RCViewHasGlassPlatter(growBg)) {
            RCApplyRadiusToView(growBg, rInner, RCAllCornersMask(), YES);
        }
        UIView *recordBtn = RCIvarView(toolView, "_recordButton") ?: RCIvarView(toolView, "m_recordButton");
        if (recordBtn && !RCViewHasGlassPlatter(recordBtn)) {
            RCApplyRadiusToView(recordBtn, rInner, RCAllCornersMask(), YES);
        }
        for (UIView *sub in toolView.subviews) {
            NSString *cn = NSStringFromClass(sub.class);
            if ([cn isEqualToString:@"MMGrowTextView"]) {
                if (!RCViewHasGlassPlatter(sub)) {
                    RCApplyRadiusToView(sub, rInner, RCAllCornersMask(), YES);
                }
                UIView *innerBg = RCIvarView(sub, "_backgroundView");
                if (innerBg && !RCViewHasGlassPlatter(innerBg)) {
                    RCApplyRadiusToView(innerBg, rInner, RCAllCornersMask(), YES);
                }
            }
        }
    }

    if (RCChatCornerEnabled(RCChatCornerReference)) {
        UIView *refer = RCIvarView(toolView, "_msgReferView") ?: RCIvarView(toolView, "m_msgReferView");
        if (refer) RCStyleReferView(refer);
    }
}

static void RCStyleReferView(UIView *referView) {
    if (!referView || RCIsInsideProtectedContainer(referView)) return;
    if (!RCChatCornerEnabled(RCChatCornerReference)) return;
    CGFloat r = RCChatCornerRadius(RCChatCornerReference);
    if (!RCViewHasGlassPlatter(referView)) {
        RCApplyRadiusToView(referView, r, RCAllCornersMask(), YES);
    }

    UIView *thumb = RCIvarView(referView, "m_thumbImageView") ?: RCIvarView(referView, "_thumbImageView");
    if (thumb) {
        CGFloat thumbR = MIN(r, MIN(thumb.bounds.size.width, thumb.bounds.size.height) * 0.35);
        RCApplyRadiusToView(thumb, thumbR > 0 ? thumbR : 6.0, RCAllCornersMask(), YES);
    }
}

static void RCStyleTipsBannerView(UIView *tipsView) {
    if (!tipsView || !tipsView.window || RCIsInsideProtectedContainer(tipsView)) return;
    if (!RCChatCornerEnabled(RCChatCornerPinned)) return;
    CGFloat r = RCChatCornerRadius(RCChatCornerPinned);
    if (!RCViewHasGlassPlatter(tipsView)) {
        RCApplyRadiusToView(tipsView, r, RCAllCornersMask(), YES);
    }
    for (UIView *sub in tipsView.subviews) {
        if ([sub isKindOfClass:[UIView class]] && sub.bounds.size.width > 120.0 && sub.bounds.size.height > 24.0 && !RCViewHasGlassPlatter(sub)) {
            RCApplyRadiusToView(sub, r, RCAllCornersMask(), NO);
        }
        if ([sub isKindOfClass:[UIButton class]] && !RCViewHasGlassPlatter(sub)) {
            CGFloat btnR = RCChatCornerRadius(RCChatCornerPinnedButton);
            RCApplyRadiusToView(sub, btnR, RCAllCornersMask(), YES);
        }
    }
}

static void RCStyleShareConfirmView(UIView *sheetView) {
    if (!sheetView || !sheetView.window || RCIsInsideProtectedContainer(sheetView)) return;
    if (RCChatCornerEnabled(RCForwardCornerPreview)) {
        CGFloat rPrev = RCChatCornerRadius(RCForwardCornerPreview);
        UIView *content = RCIvarView(sheetView, "_contentView") ?: RCIvarView(sheetView, "m_contentView");
        if (content && !RCViewHasGlassPlatter(content)) {
            RCApplyRadiusToView(content, rPrev, RCAllCornersMask(), YES);
        }
        RCStyleViewRecursiveImages(sheetView, rPrev, 3);
    }
    if (RCChatCornerEnabled(RCForwardCornerInput)) {
        CGFloat rIn = RCChatCornerRadius(RCForwardCornerInput);
        for (UIView *sub in sheetView.subviews) {
            if (([sub isKindOfClass:[UITextView class]] || [sub isKindOfClass:[UITextField class]] ||
                 [NSStringFromClass(sub.class) containsString:@"GrowTextView"]) && !RCViewHasGlassPlatter(sub)) {
                RCApplyRadiusToView(sub, rIn, RCAllCornersMask(), YES);
            }
        }
    }
    if (RCChatCornerEnabled(RCForwardCornerButtons)) {
        CGFloat rBtn = RCChatCornerRadius(RCForwardCornerButtons);
        for (UIView *sub in sheetView.subviews) {
            if ([sub isKindOfClass:[UIButton class]] && !RCViewHasGlassPlatter(sub)) {
                RCApplyRadiusToView(sub, rBtn, RCAllCornersMask(), YES);
            }
            for (UIView *sub2 in sub.subviews) {
                if ([sub2 isKindOfClass:[UIButton class]] && !RCViewHasGlassPlatter(sub2)) {
                    RCApplyRadiusToView(sub2, rBtn, RCAllCornersMask(), YES);
                }
            }
        }
    }
}

static void RCStyleSessionSelectView(UIView *selectView) {
    if (!selectView || !selectView.window || RCIsInsideProtectedContainer(selectView)) return;

    if (RCChatCornerEnabled(RCForwardCornerSearch)) {
        UIView *searchPanel = RCIvarView(selectView, "m_searchPanelView") ?: RCIvarView(selectView, "_searchPanelView");
        if (searchPanel) {
            RCStyleSearchBar(searchPanel, RCChatCornerRadius(RCForwardCornerSearch), 0.0, YES);
        }
    }
    if (RCChatCornerEnabled(RCForwardCornerTop)) {
        CGFloat rTop = RCChatCornerRadius(RCForwardCornerTop);
        UIView *header = RCIvarView(selectView, "m_headerView") ?: RCIvarView(selectView, "_searchBarContainer");
        if (header && !RCViewHasGlassPlatter(header)) {
            RCApplyRadiusToView(header, rTop, kCALayerMinXMaxYCorner | kCALayerMaxXMaxYCorner, NO);
        }
    }
    if (RCChatCornerEnabled(RCForwardCornerRecent)) {
        CGFloat rRec = RCChatCornerRadius(RCForwardCornerRecent);
        for (UIView *sub in selectView.subviews) {
            if ([NSStringFromClass(sub.class) containsString:@"RecentForward"] && !RCViewHasGlassPlatter(sub)) {
                RCApplyRadiusToView(sub, rRec, RCAllCornersMask(), YES);
            }
        }
    }
    if (RCForwardHideBottom()) {
        UIView *bottomMask = RCIvarView(selectView, "_footerBottomView") ?: RCIvarView(selectView, "m_bottomView");
        if (bottomMask && bottomMask.subviews.count == 0 && !RCViewHasGlassPlatter(bottomMask)) {
            bottomMask.backgroundColor = [UIColor clearColor];
        }
    }
}

static void RCStyleForwardOtherAppsSheet(UIView *sheetView) {
    if (!sheetView || !sheetView.window || RCIsInsideProtectedContainer(sheetView)) return;
    if (!RCChatCornerEnabled(RCForwardCornerOtherApps)) return;
    CGFloat r = RCChatCornerRadius(RCForwardCornerOtherApps);
    for (UIView *sub in sheetView.subviews) {
        if (([sub isKindOfClass:[UICollectionView class]] || [sub isKindOfClass:[UITableView class]]) &&
            !RCViewHasGlassPlatter(sub)) {
            RCApplyRadiusToView(sub, r, RCAllCornersMask(), YES);
        }
    }
}

void RCInstallChatEngine(void) {
    for (NSString *clsName in @[@"MMHeadImageView", @"FakeHeadImageView"]) {
        Class cls = RCClass(clsName);
        if (!cls) continue;
        RCSwizzleVoid0(cls, @selector(layoutSubviews), ^(id selfObj) { RCStyleAvatarView((UIView *)selfObj); });
        RCSwizzleVoid0(cls, @selector(didMoveToWindow), ^(id selfObj) { RCStyleAvatarView((UIView *)selfObj); });
        RCSwizzleVoid1Obj(cls, @selector(traitCollectionDidChange:), ^(id selfObj, __unused id prev) { RCStyleAvatarView((UIView *)selfObj); });
    }

    for (NSString *clsName in @[@"CommonMessageCellView", @"TextMessageCellView", @"VoiceMessageCellView"]) {
        Class cls = RCClass(clsName);
        if (!cls) continue;
        RCSwizzleVoid0(cls, @selector(layoutSubviews), ^(id selfObj) { RCStyleCommonMessageCell((UIView *)selfObj); });
        RCSwizzleVoid0(cls, NSSelectorFromString(@"layoutContentView"), ^(id selfObj) { RCStyleCommonMessageCell((UIView *)selfObj); });
        RCSwizzleVoid0(cls, @selector(didMoveToWindow), ^(id selfObj) { RCStyleCommonMessageCell((UIView *)selfObj); });
        RCSwizzleVoid1Obj(cls, NSSelectorFromString(@"setViewModel:"), ^(id selfObj, __unused id vm) { RCStyleCommonMessageCell((UIView *)selfObj); });
    }

    struct { const char *cls; RCChatCornerID cid; } mediaMap[] = {
        {"ImageMessageCellView", RCChatCornerImage},
        {"VideoMessageCellView", RCChatCornerVideo},
        {"AppFileMessageCellView", RCChatCornerFile},
        {"AppFileMessageCellViewV2", RCChatCornerFile},
        {"MMEmoticonView", RCChatCornerSticker},
        {"EmoticonViewWithPreview", RCChatCornerStickerPreview},
        {"EmoticonBoardCrossCollectionEmoticonCell", RCChatCornerStickerPreview},
        {"EmoticonCustomManageMultiImagePreviewCell", RCChatCornerStickerPreview},
        {"MMAssetView", RCChatCornerAlbumPicker},
        {"WCAlbumPickerCollectionCellView", RCChatCornerAlbumPicker},
        {"MMAssetSelectedCollectionViewCell", RCChatCornerAlbumPicker},
        {"MMMenuContentView", RCChatCornerMenu},
    };
    for (size_t i = 0; i < sizeof(mediaMap)/sizeof(mediaMap[0]); i++) {
        Class cls = RCClass([NSString stringWithUTF8String:mediaMap[i].cls]);
        if (!cls) continue;
        RCChatCornerID cid = mediaMap[i].cid;
        RCSwizzleVoid0(cls, @selector(layoutSubviews), ^(id selfObj) {
            UIView *v = (UIView *)selfObj;
            if (cid == RCChatCornerSticker || cid == RCChatCornerStickerPreview) RCStyleEmoticonCell(v, cid);
            else if (cid == RCChatCornerMenu) {
                if (RCChatCornerEnabled(RCChatCornerMenu) && !RCViewHasGlassPlatter(v)) {
                    RCApplyRadiusToView(v, RCChatCornerRadius(RCChatCornerMenu), RCAllCornersMask(), YES);
                }
            } else RCStyleMediaMessageCell(v, cid);
        });
        RCSwizzleVoid0(cls, @selector(didMoveToWindow), ^(id selfObj) {
            UIView *v = (UIView *)selfObj;
            if (cid == RCChatCornerSticker || cid == RCChatCornerStickerPreview) RCStyleEmoticonCell(v, cid);
            else if (cid == RCChatCornerMenu) {
                if (RCChatCornerEnabled(RCChatCornerMenu) && !RCViewHasGlassPlatter(v)) {
                    RCApplyRadiusToView(v, RCChatCornerRadius(RCChatCornerMenu), RCAllCornersMask(), YES);
                }
            } else RCStyleMediaMessageCell(v, cid);
        });
    }

    for (NSString *readerCls in @[@"ReaderMessageCellView", @"WCPayRecepictReaderMessageCellView", @"MultiColumnReaderMessageCellView"]) {
        Class cls = RCClass(readerCls);
        if (!cls) continue;
        RCSwizzleVoid0(cls, NSSelectorFromString(@"addCornerToContentView"), ^(id selfObj) { RCStyleReaderMessageCell((UIView *)selfObj); });
    }

    Class inputCls = RCClass(@"MMInputToolView");
    if (inputCls) {
        RCSwizzleVoid0(inputCls, @selector(layoutSubviews), ^(id selfObj) { RCStyleInputToolView((UIView *)selfObj); });
        RCSwizzleVoid0(inputCls, @selector(didMoveToWindow), ^(id selfObj) { RCStyleInputToolView((UIView *)selfObj); });
    }
    Class growCls = RCClass(@"MMGrowTextView");
    if (growCls) {
        RCSwizzleVoid0(growCls, @selector(layoutSubviews), ^(id selfObj) {
            UIView *v = (UIView *)selfObj;
            if ([NSStringFromClass(v.superview.class) isEqualToString:@"MMInputToolView"]) {
                RCStyleInputToolView(v.superview);
            }
        });
    }
    Class referCls = RCClass(@"MMInputMsgReferView");
    if (referCls) {
        RCSwizzleVoid0(referCls, @selector(layoutSubviews), ^(id selfObj) { RCStyleReferView((UIView *)selfObj); });
        RCSwizzleVoid0(referCls, NSSelectorFromString(@"doLayout"), ^(id selfObj) { RCStyleReferView((UIView *)selfObj); });
    }
    for (NSString *tipsName in @[@"MMMsgCommonTipsView", @"MMMsgHeaderTipsView"]) {
        Class cls = RCClass(tipsName);
        if (!cls) continue;
        RCSwizzleVoid0(cls, @selector(layoutSubviews), ^(id selfObj) { RCStyleTipsBannerView((UIView *)selfObj); });
        RCSwizzleVoid0(cls, @selector(didMoveToWindow), ^(id selfObj) { RCStyleTipsBannerView((UIView *)selfObj); });
    }

    Class preConfirmCls = RCClass(@"SharePreConfirmSheetView");
    if (preConfirmCls) {
        RCSwizzleVoid0(preConfirmCls, NSSelectorFromString(@"layoutUI"), ^(id selfObj) { RCStyleShareConfirmView((UIView *)selfObj); });
        RCSwizzleVoid0(preConfirmCls, @selector(didMoveToWindow), ^(id selfObj) { RCStyleShareConfirmView((UIView *)selfObj); });
    }
    Class sessionSelCls = RCClass(@"SessionSelectView");
    if (sessionSelCls) {
        RCSwizzleVoid0(sessionSelCls, @selector(layoutSubviews), ^(id selfObj) { RCStyleSessionSelectView((UIView *)selfObj); });
        RCSwizzleVoid0(sessionSelCls, @selector(didMoveToWindow), ^(id selfObj) { RCStyleSessionSelectView((UIView *)selfObj); });
    }
    Class forwardOtherCls = RCClass(@"ForwardToOtherAppPageSheet");
    if (forwardOtherCls) {
        RCSwizzleVoid0(forwardOtherCls, NSSelectorFromString(@"layoutUI"), ^(id selfObj) { RCStyleForwardOtherAppsSheet((UIView *)selfObj); });
    }
    Class forwardOtherCell = RCClass(@"ForwardToOtherAppCell");
    if (forwardOtherCell) {
        RCSwizzleVoid0(forwardOtherCell, @selector(layoutSubviews), ^(id selfObj) {
            UIView *v = (UIView *)selfObj;
            if (RCChatCornerEnabled(RCForwardCornerOtherApps) && !RCViewHasGlassPlatter(v)) {
                RCApplyRadiusToView(v, RCChatCornerRadius(RCForwardCornerOtherApps), RCAllCornersMask(), YES);
            }
        });
    }
}