#ifndef RCSettingsController_H
#define RCSettingsController_H

#import <UIKit/UIKit.h>
#import "RCPreferences.h"
#import "RCFeatureModel.h"

@interface RCSettingsController : UITableViewController <UIDocumentPickerDelegate, UIColorPickerViewControllerDelegate>
@property (nonatomic, assign) RCPageIndex pageIndex;
@property (nonatomic, copy) NSArray<RCSettingFeature *> *features;
@property (nonatomic, copy) NSString *colorFeatureID;
@property (nonatomic, assign) BOOL editingDarkAvatarColor;
@property (nonatomic, strong) NSURL *exportDirectory;
@end

#ifdef __cplusplus
extern "C" {
#endif

void RCInstallSettingsEntry(void);

#ifdef __cplusplus
}
#endif

#endif
