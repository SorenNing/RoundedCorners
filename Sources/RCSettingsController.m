#import "RCSettingsController.h"
#import "RCHooks.h"
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

static char kRCEntryInjectedKey;
static char kRCFallbackCtrlKey;

static void RCShowAlert(UIViewController *vc, NSString *title, NSString *message) {
    if (!vc) return;
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:nil]];
    [vc presentViewController:alert animated:YES completion:nil];
}

static UIColor *RCSettingsAccentColor(void) {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *tc) {
        return (tc.userInterfaceStyle == UIUserInterfaceStyleDark)
            ? [UIColor colorWithRed:0.20 green:0.78 blue:0.46 alpha:1.0]
            : [UIColor colorWithRed:0.03 green:0.76 blue:0.38 alpha:1.0];
    }];
}

static NSString *RCTitleForField(NSString *field) {
    if ([field isEqualToString:@"radius"]) return @"圆角大小";
    if ([field isEqualToString:@"margin"]) return @"左右边距";
    if ([field isEqualToString:@"spacing"]) return @"间距";
    if ([field isEqualToString:@"searchSpacing"]) return @"搜索与分组间距";
    if ([field isEqualToString:@"postSpacing"]) return @"动态间距";
    if ([field isEqualToString:@"bottomPadding"]) return @"底部留白";
    if ([field isEqualToString:@"inputRadius"]) return @"输入框圆角";
    if ([field isEqualToString:@"topRadius"]) return @"输入框顶部两边";
    if ([field isEqualToString:@"pageRadius"]) return @"页面圆角大小";
    if ([field isEqualToString:@"keyboardRadius"]) return @"数字键盘圆角大小";
    if ([field isEqualToString:@"previewButtonsRadius"]) return @"按钮圆角";
    if ([field isEqualToString:@"pendingRadius"]) return @"转换过程中圆角大小";
    if ([field isEqualToString:@"pinnedButtonRadius"]) return @"移除置顶按钮圆角";
    if ([field isEqualToString:@"light"]) return @"浅色模式边框";
    if ([field isEqualToString:@"dark"]) return @"深色模式边框";
    if ([field isEqualToString:@"width"]) return @"头像边框宽度";
    if ([field isEqualToString:@"depthSkipDark"]) return @"深色模式不运用";
    if ([field isEqualToString:@"globalRadius"]) return @"统一设置全部圆角";
    if ([field isEqualToString:@"globalMargin"]) return @"统一设置全部左右边距";
    return field;
}

static void RCRangeForField(RCSettingFeature *f, NSString *field, double *outMin, double *outMax, double *outDef, NSString **outUnit) {
    double minV = 0.0, maxV = 60.0, defV = 15.0;
    NSString *unit = @" pt";
    if (f.kind == RCFeatureKindAvatar && [field isEqualToString:@"radius"]) {
        maxV = 100.0; defV = 100.0; unit = @"%";
    } else if ([field isEqualToString:@"width"]) {
        maxV = 10.0; defV = 0.0;
    } else if ([field isEqualToString:@"margin"] || [field isEqualToString:@"globalMargin"]) {
        maxV = 80.0; defV = 12.0;
    } else if ([field isEqualToString:@"spacing"] || [field isEqualToString:@"searchSpacing"] || [field isEqualToString:@"postSpacing"]) {
        maxV = 50.0; defV = 10.0;
    } else if ([field isEqualToString:@"bottomPadding"]) {
        maxV = 80.0; defV = 16.0;
    } else if ([field isEqualToString:@"radius"] || [field isEqualToString:@"globalRadius"]) {
        maxV = 100.0; defV = 15.0;
    }
    if (outMin) *outMin = minV;
    if (outMax) *outMax = maxV;
    if (outDef) *outDef = defV;
    if (outUnit) *outUnit = unit;
}

static NSString *RCStorageKeyForFeatureField(RCSettingFeature *f, NSString *field) {
    if (f.kind == RCFeatureKindArea) return [NSString stringWithFormat:@"%@.%@", f.identifier, field];
    if (f.kind == RCFeatureKindChat || f.kind == RCFeatureKindAvatar) {
        if (f.target == RCChatCornerStickerPreview && [field isEqualToString:@"previewButtonsRadius"]) return @"chat.stickerPreview.buttons.radius";
        if (f.target == RCChatCornerVoiceTranscript && [field isEqualToString:@"pendingRadius"]) return @"chat.voiceTranscript.pending.radius";
        if (f.target == RCChatCornerPinned && [field isEqualToString:@"pinnedButtonRadius"]) return @"chat.pinned.button.radius";
        if (f.target == RCChatCornerAvatar && [field isEqualToString:@"width"]) return @"chat.avatar.borderWidth";
        return [NSString stringWithFormat:@"%@.%@", f.identifier, field];
    }
    if (f.kind == RCFeatureKindMomentsMedia) return @"moments.radius";
    if (f.kind == RCFeatureKindMomentsPost) return [field isEqualToString:@"postSpacing"] ? @"moments.post.spacing" : [@"moments.post." stringByAppendingString:field];
    if (f.kind == RCFeatureKindMomentsExtra) return [NSString stringWithFormat:@"%@.%@", f.identifier, field];
    if (f.kind == RCFeatureKindMomentsInput) return [@"moments.input." stringByAppendingString:field];
    if (f.kind == RCFeatureKindMomentsDetail) return [@"moments.detail." stringByAppendingString:field];
    if (f.kind == RCFeatureKindOwnAlbumMaster) return @"moments.ownAlbum.radius";
    if (f.kind == RCFeatureKindOwnAlbumPart) return [NSString stringWithFormat:@"%@.%@", f.identifier, field];
    if (f.kind == RCFeatureKindFavorites || f.kind == RCFeatureKindService ||
        f.kind == RCFeatureKindAddFriend || f.kind == RCFeatureKindPayment ||
        f.kind == RCFeatureKindRedPacket || f.kind == RCFeatureKindRedKeyboard) {
        return [NSString stringWithFormat:@"%@.%@", f.identifier, field];
    }
    if ([f.identifier isEqualToString:@"homeQQ.titles.enabled"]) {
        return [NSString stringWithFormat:@"homeQQ.titles.%@", field];
    }
    if ([f.identifier isEqualToString:@"homeQQ.chats.enabled"]) {
        if ([field isEqualToString:@"spacing"]) return @"homeQQ.spacing";
        if ([field isEqualToString:@"searchSpacing"]) return @"homeQQ.searchSpacing";
        return [NSString stringWithFormat:@"homeQQ.chats.%@", field];
    }
    if (f.kind == RCFeatureKindGlobalStyle) {
        return [field isEqualToString:@"globalRadius"] ? @"other.globalRadius" : @"other.globalMargin";
    }
    return [NSString stringWithFormat:@"%@.%@", f.identifier, field];
}

@implementation RCSettingsController

- (instancetype)init {
    self = [super initWithStyle:UITableViewStyleInsetGrouped];
    if (self) {
        _pageIndex = RCPageRoot;
        self.hidesBottomBarWhenPushed = YES;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    RCLoadPreferences();
    if (self.pageIndex == RCPageRoot) {
        self.features = @[];
    } else {
        self.features = RCFeaturesForPage(self.pageIndex);
    }
    self.title = RCPageTitle(self.pageIndex);
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 52.0;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData];
}

- (RCSettingFeature *)featureForSection:(NSInteger)section {
    if (section < 0 || section >= (NSInteger)self.features.count) return nil;
    return self.features[(NSUInteger)section];
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (self.pageIndex == RCPageRoot) return 3;
    return (NSInteger)self.features.count + (RCHasSpacingForPage(self.pageIndex) ? 1 : 0);
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.pageIndex == RCPageRoot) {
        if (section == 0) return (NSInteger)RCRootCategoryRoutes().count;
        if (section == 1) return 1; // 其他功能
        return 2; // 配置管理：导出/导入
    }
    if (RCHasSpacingForPage(self.pageIndex) && section == (NSInteger)self.features.count) {
        return 1;
    }
    RCSettingFeature *f = [self featureForSection:section];
    if (!f) return 0;
    BOOL hasDescRow = (f.explanation.length > 0 && f.kind != RCFeatureKindRoute);
    if (!f.expanded) return 1;
    return 1 + (NSInteger)f.fields.count + (hasDescRow ? 1 : 0);
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (self.pageIndex == RCPageRoot) {
        if (section == 0) return @"Rounded Corners · 功能模块";
        if (section == 1) return @"全局与高级";
        if (section == 2) return @"配置管理";
        return nil;
    }
    if (RCHasSpacingForPage(self.pageIndex) && section == (NSInteger)self.features.count) {
        return @"页面间距";
    }
    return nil;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (self.pageIndex == RCPageRoot && section == 2) {
        return @"Rounded Corners v1.0 · Ning&wkk\n原生 Objective-C 重构 · 默认全功能解锁";
    }
    if (self.pageIndex == RCPageHomeQQ && section == 0) {
        return RCHomeQQNeedsRestart()
            ? [NSString stringWithFormat:@"已保存主页模式，请从后台完全关闭微信后重新打开生效。"]
            : @"启用后将在微信主页适配 QQ 分组整体圆角卡片。";
    }
    if (self.pageIndex == RCPageOtherFeatures && section == 1) {
        return @"“禁用界面分割线”更改后需完全重启微信后生效。";
    }
    return nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *const kReuse = @"RCCell";
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:kReuse];
    cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    cell.textLabel.numberOfLines = 0;

    if (self.pageIndex == RCPageRoot) {
        if (indexPath.section == 0) {
            RCPageIndex route = (RCPageIndex)[RCRootCategoryRoutes()[(NSUInteger)indexPath.row] integerValue];
            cell.textLabel.text = RCPageTitle(route);
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        } else if (indexPath.section == 1) {
            cell.textLabel.text = RCPageTitle(RCPageOtherFeatures);
            cell.detailTextLabel.text = @"全局圆角/边距";
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        } else {
            cell.textLabel.text = (indexPath.row == 0) ? @"导出配置" : @"导入配置";
            cell.detailTextLabel.text = (indexPath.row == 0) ? @"JSON" : @"兼容 WCurve";
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        }
        return cell;
    }

    if (RCHasSpacingForPage(self.pageIndex) && indexPath.section == (NSInteger)self.features.count) {
        cell.textLabel.text = @"卡片间距";
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%.1f pt", RCCardSpacingForPage(self.pageIndex)];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        return cell;
    }

    RCSettingFeature *f = [self featureForSection:indexPath.section];
    if (indexPath.row == 0) {
        cell.textLabel.text = f.title;
        if (f.kind == RCFeatureKindRoute) {
            cell.detailTextLabel.text = @"进入";
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        } else if (f.hasToggle) {
            UISwitch *sw = [[UISwitch alloc] initWithFrame:CGRectZero];
            sw.on = f.enabled;
            sw.onTintColor = RCSettingsAccentColor();
            sw.tag = indexPath.section;
            [sw addTarget:self action:@selector(featureSwitchChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
            if (f.fields.count > 0 && f.enabled) {
                cell.detailTextLabel.text = f.expanded ? @"收起" : @"展开";
            }
        } else {
            cell.accessoryType = UITableViewCellAccessoryNone;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
        }
        return cell;
    }

    NSInteger fieldIdx = indexPath.row - 1;
    if (fieldIdx < (NSInteger)f.fields.count) {
        NSString *field = f.fields[(NSUInteger)fieldIdx];
        cell.textLabel.text = RCTitleForField(field);
        if ([field isEqualToString:@"depthSkipDark"]) {
            UISwitch *sw = [[UISwitch alloc] initWithFrame:CGRectZero];
            sw.on = RCDepthSkipDark((RCDepthTarget)f.target);
            sw.onTintColor = RCSettingsAccentColor();
            sw.tag = f.target;
            [sw addTarget:self action:@selector(depthSkipDarkSwitchChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = sw;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
        } else if ([field isEqualToString:@"light"] || [field isEqualToString:@"dark"]) {
            BOOL isDark = [field isEqualToString:@"dark"];
            UIView *swatch = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 24, 24)];
            swatch.layer.cornerRadius = 12.0;
            swatch.layer.borderWidth = 1.0;
            swatch.layer.borderColor = [UIColor separatorColor].CGColor;
            swatch.backgroundColor = RCAvatarBorderColor(isDark);
            cell.accessoryView = swatch;
        } else {
            double defV = 15.0;
            NSString *unit = @" pt";
            RCRangeForField(f, field, NULL, NULL, &defV, &unit);
            NSString *key = RCStorageKeyForFeatureField(f, field);
            double cur = RCNumericValueForKey(key, defV);
            cell.detailTextLabel.text = [NSString stringWithFormat:@"%.1f%@", cur, unit];
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        }
        return cell;
    }

    // Explanation footer row inside section
    cell.textLabel.text = f.explanation;
    cell.textLabel.font = [UIFont systemFontOfSize:13.0];
    cell.textLabel.textColor = [UIColor secondaryLabelColor];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

#pragma mark - Actions

- (void)featureSwitchChanged:(UISwitch *)sender {
    RCSettingFeature *f = [self featureForSection:sender.tag];
    if (!f) return;
    BOOL newVal = sender.isOn;
    f.enabled = newVal;
    if (!newVal) f.expanded = NO;
    else if (f.fields.count > 0) f.expanded = YES;
    [self.tableView reloadSections:[NSIndexSet indexSetWithIndex:(NSUInteger)sender.tag]
                  withRowAnimation:UITableViewRowAnimationAutomatic];
    if (f.restartRequired) {
        RCShowAlert(self, @"提示", @"设置已保存，请从后台完全关闭微信后重新打开生效。");
    }
}

- (void)depthSkipDarkSwitchChanged:(UISwitch *)sender {
    RCSetDepthSkipDark((RCDepthTarget)sender.tag, sender.isOn);
}

- (void)promptNumberWithTitle:(NSString *)title
                      message:(NSString *)message
                 initialValue:(double)initialValue
                          min:(double)minV
                          max:(double)maxV
                      handler:(void (^)(double value))handler {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) {
        tf.keyboardType = UIKeyboardTypeDecimalPad;
        tf.text = [NSString stringWithFormat:@"%.1f", initialValue];
        tf.clearButtonMode = UITextFieldViewModeWhileEditing;
    }];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *act) {
        NSString *txt = [alert.textFields.firstObject.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        NSScanner *scanner = [NSScanner scannerWithString:txt ?: @""];
        double parsed = 0.0;
        if (![scanner scanDouble:&parsed] || !scanner.isAtEnd || parsed < minV || parsed > maxV) {
            RCShowAlert(weakSelf, @"输入无效", [NSString stringWithFormat:@"请输入 %g–%g 之间的数字。", minV, maxV]);
            return;
        }
        if (handler) handler(parsed);
        [weakSelf.tableView reloadData];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (self.pageIndex == RCPageRoot) {
        if (indexPath.section == 0) {
            RCPageIndex route = (RCPageIndex)[RCRootCategoryRoutes()[(NSUInteger)indexPath.row] integerValue];
            RCSettingsController *vc = [[RCSettingsController alloc] init];
            vc.pageIndex = route;
            [self.navigationController pushViewController:vc animated:YES];
        } else if (indexPath.section == 1) {
            RCSettingsController *vc = [[RCSettingsController alloc] init];
            vc.pageIndex = RCPageOtherFeatures;
            [self.navigationController pushViewController:vc animated:YES];
        } else {
            if (indexPath.row == 0) [self exportConfiguration];
            else [self importConfiguration];
        }
        return;
    }

    if (RCHasSpacingForPage(self.pageIndex) && indexPath.section == (NSInteger)self.features.count) {
        double cur = RCCardSpacingForPage(self.pageIndex);
        __weak typeof(self) weakSelf = self;
        [self promptNumberWithTitle:@"卡片间距"
                            message:@"范围 0–50 pt，默认 10 pt。"
                       initialValue:cur min:0.0 max:50.0
                            handler:^(double value) {
            RCSetCardSpacingForPage(weakSelf.pageIndex, value);
        }];
        return;
    }

    RCSettingFeature *f = [self featureForSection:indexPath.section];
    if (!f) return;

    if (indexPath.row == 0) {
        if (f.kind == RCFeatureKindRoute) {
            RCSettingsController *vc = [[RCSettingsController alloc] init];
            vc.pageIndex = (RCPageIndex)f.target;
            [self.navigationController pushViewController:vc animated:YES];
            return;
        }
        if (f.hasToggle && f.enabled && f.fields.count > 0) {
            f.expanded = !f.expanded;
            [tableView reloadSections:[NSIndexSet indexSetWithIndex:(NSUInteger)indexPath.section]
                     withRowAnimation:UITableViewRowAnimationAutomatic];
        }
        return;
    }

    NSInteger fieldIdx = indexPath.row - 1;
    if (fieldIdx < 0 || fieldIdx >= (NSInteger)f.fields.count) return;
    NSString *field = f.fields[(NSUInteger)fieldIdx];
    if ([field isEqualToString:@"depthSkipDark"]) return;

    if ([field isEqualToString:@"light"] || [field isEqualToString:@"dark"]) {
        self.colorFeatureID = f.identifier;
        self.editingDarkAvatarColor = [field isEqualToString:@"dark"];
        UIColorPickerViewController *picker = [[UIColorPickerViewController alloc] init];
        picker.delegate = self;
        picker.selectedColor = RCAvatarBorderColor(self.editingDarkAvatarColor);
        picker.supportsAlpha = YES;
        [self presentViewController:picker animated:YES completion:nil];
        return;
    }

    double minV = 0, maxV = 60, defV = 15;
    NSString *unit = @" pt";
    RCRangeForField(f, field, &minV, &maxV, &defV, &unit);
    NSString *key = RCStorageKeyForFeatureField(f, field);
    double cur = RCNumericValueForKey(key, defV);
    NSString *hint = [NSString stringWithFormat:@"范围 %g–%g%@，默认 %g%@。", minV, maxV, unit, defV, unit];
    if (f.kind == RCFeatureKindAvatar && [field isEqualToString:@"radius"]) {
        hint = [hint stringByAppendingString:@"\n0 为直角，100 为圆形。"];
    } else if ([field isEqualToString:@"width"]) {
        hint = [hint stringByAppendingString:@"\n0 隐藏边框。"];
    }

    [self promptNumberWithTitle:RCTitleForField(field)
                        message:hint
                   initialValue:cur min:minV max:maxV
                        handler:^(double value) {
        if (f.kind == RCFeatureKindGlobalStyle) {
            if ([field isEqualToString:@"globalRadius"]) RCApplyGlobalRadius(value);
            else RCApplyGlobalMargin(value);
        } else {
            RCSetNumericValueForKey(key, value);
        }
    }];
}

#pragma mark - UIColorPickerViewControllerDelegate

- (void)colorPickerViewControllerDidSelectColor:(UIColorPickerViewController *)picker {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if ([picker.selectedColor getRed:&r green:&g blue:&b alpha:&a]) {
        RCSetAvatarBorderColor(r, g, b, a, self.editingDarkAvatarColor);
        [self.tableView reloadData];
    }
}

#pragma mark - Export / Import

- (void)exportConfiguration {
    NSError *err = nil;
    NSData *data = RCExportConfigurationJSON(&err);
    if (!data) {
        RCShowAlert(self, @"导出失败", err.localizedDescription ?: @"生成配置失败。");
        return;
    }
    NSURL *dir = [[NSFileManager defaultManager].temporaryDirectory URLByAppendingPathComponent:[NSUUID UUID].UUIDString isDirectory:YES];
    [[NSFileManager defaultManager] createDirectoryAtURL:dir withIntermediateDirectories:YES attributes:nil error:nil];
    NSURL *fileURL = [dir URLByAppendingPathComponent:@"RoundedCorners配置.json"];
    if (![data writeToURL:fileURL options:NSDataWritingAtomic error:&err]) {
        RCShowAlert(self, @"导出失败", err.localizedDescription ?: @"写入文件失败。");
        return;
    }
    self.exportDirectory = dir;
    UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc] initForExportingURLs:@[fileURL] asCopy:YES];
    picker.delegate = self;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)importConfiguration {
    UIDocumentPickerViewController *picker = [[UIDocumentPickerViewController alloc] initForOpeningContentTypes:@[UTTypeJSON] asCopy:YES];
    picker.delegate = self;
    picker.allowsMultipleSelection = NO;
    [self presentViewController:picker animated:YES completion:nil];
}

- (void)documentPicker:(UIDocumentPickerViewController *)controller didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
    if (self.exportDirectory) {
        [[NSFileManager defaultManager] removeItemAtURL:self.exportDirectory error:nil];
        self.exportDirectory = nil;
        return;
    }
    NSURL *url = urls.firstObject;
    if (!url) return;
    NSString *errMsg = nil;
    if (RCImportConfigurationFromURL(url, &errMsg)) {
        [self.tableView reloadData];
        RCShowAlert(self, @"导入成功", @"配置已保存并应用（主页模式与界面分割线需重启微信生效）。");
    } else {
        RCShowAlert(self, @"导入失败", errMsg ?: @"无法读取配置文件。");
    }
}

- (void)documentPickerWasCancelled:(UIDocumentPickerViewController *)controller {
    if (self.exportDirectory) {
        [[NSFileManager defaultManager] removeItemAtURL:self.exportDirectory error:nil];
        self.exportDirectory = nil;
    }
}

@end

#pragma mark - WeChat Settings Integration

static BOOL RCRegisterInWCPluginsMgr(void) {
    static BOOL registered = NO;
    if (registered) return YES;
    Class mgrCls = RCClass(@"WCPluginsMgr");
    Class listVCCls = RCClass(@"WCPluginsViewController");
    SEL sharedSel = NSSelectorFromString(@"sharedInstance");
    SEL regSel = NSSelectorFromString(@"registerControllerWithTitle:version:controller:");
    if (!mgrCls || !listVCCls || ![mgrCls respondsToSelector:sharedSel]) return NO;
    id mgr = ((id (*)(id, SEL))objc_msgSend)(mgrCls, sharedSel);
    if (!mgr || ![mgr respondsToSelector:regSel]) return NO;
    ((void (*)(id, SEL, NSString *, NSString *, NSString *))objc_msgSend)(mgr, regSel, @"Rounded Corners", @"1.0", @"RCSettingsController");
    registered = YES;
    return YES;
}

static void RCInjectSettingsFallbackCellIfNeeded(UIViewController *vc) {
    if (!vc || !RCKindOf(vc, @"NewSettingViewController")) return;
    BOOL pluginsReady = RCRegisterInWCPluginsMgr();
    if ([objc_getAssociatedObject(vc, &kRCEntryInjectedKey) boolValue]) return;
    objc_setAssociatedObject(vc, &kRCEntryInjectedKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (pluginsReady) return; // Already cleanly listed in WeChat Plugins page

    id mgr = RCIvarObj(vc, "m_tableViewMgr");
    if (!mgr) return;
    Class secCls = RCClass(@"WCTableViewSectionManager");
    Class cellMgrCls = RCClass(@"WCTableViewNormalCellManager");
    if (!secCls || !cellMgrCls) return;

    SEL defSecSel = NSSelectorFromString(@"defaultSection");
    SEL cellSel = NSSelectorFromString(@"normalCellForSel:target:title:rightValue:accessoryType:");
    SEL addCellSel = NSSelectorFromString(@"addCell:");
    SEL insertSecSel = NSSelectorFromString(@"insertSection:At:");
    SEL reloadSel = NSSelectorFromString(@"reloadTableView");
    if (![secCls respondsToSelector:defSecSel] || ![cellMgrCls respondsToSelector:cellSel] ||
        ![mgr respondsToSelector:insertSecSel]) return;

    id section = ((id (*)(id, SEL))objc_msgSend)(secCls, defSecSel);
    if (!section || ![section respondsToSelector:addCellSel]) return;

    // Attach open action handler safely on the VC
    SEL openSel = NSSelectorFromString(@"rc_openRoundedCornersSettings");
    if (![vc respondsToSelector:openSel]) {
        IMP imp = imp_implementationWithBlock(^(UIViewController *selfVC) {
            RCSettingsController *ctrl = [[RCSettingsController alloc] init];
            [selfVC.navigationController pushViewController:ctrl animated:YES];
        });
        class_addMethod(vc.class, openSel, imp, "v@:");
    }
    id cellInfo = ((id (*)(id, SEL, SEL, id, NSString *, NSString *, NSInteger))objc_msgSend)(
        cellMgrCls, cellSel, openSel, vc, @"Rounded Corners", @"1.0", 1);
    if (!cellInfo) return;
    ((void (*)(id, SEL, id))objc_msgSend)(section, addCellSel, cellInfo);
    ((void (*)(id, SEL, id, NSUInteger))objc_msgSend)(mgr, insertSecSel, section, 0);
    if ([mgr respondsToSelector:reloadSel]) {
        ((void (*)(id, SEL))objc_msgSend)(mgr, reloadSel);
    }
    objc_setAssociatedObject(vc, &kRCFallbackCtrlKey, section, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

void RCInstallSettingsEntry(void) {
    RCRegisterInWCPluginsMgr();
    Class cls = RCClass(@"NewSettingViewController");
    if (cls) {
        RCSwizzleVoid1Bool(cls, @selector(viewWillAppear:), ^(id selfObj, __unused BOOL animated) {
            RCInjectSettingsFallbackCellIfNeeded((UIViewController *)selfObj);
        });
        SEL reloadSel = NSSelectorFromString(@"reloadTableData");
        if (reloadSel) {
            RCSwizzleVoid0(cls, reloadSel, ^(id selfObj) {
                objc_setAssociatedObject(selfObj, &kRCEntryInjectedKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                RCInjectSettingsFallbackCellIfNeeded((UIViewController *)selfObj);
            });
        }
    }
    Class pluginsVC = RCClass(@"WCPluginsViewController");
    if (pluginsVC) {
        RCSwizzleVoid1Bool(pluginsVC, @selector(viewWillAppear:), ^(__unused id selfObj, __unused BOOL animated) {
            RCRegisterInWCPluginsMgr();
        });
    }
}
