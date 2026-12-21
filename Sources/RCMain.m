#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "RCPreferences.h"
#import "RCSettingsController.h"
#import "RCCardEngine.h"
#import "RCChatEngine.h"
#import "RCMomentsAndModulesEngine.h"

__attribute__((constructor))
static void RCPluginInit(void) {
    @autoreleasepool {
        RCLoadPreferences();
        RCInstallSettingsEntry();
        RCInstallCardEngine();
        RCInstallChatEngine();
        RCInstallMomentsAndModulesEngine();

        [[NSNotificationCenter defaultCenter] addObserverForName:RCPreferencesChangedNotification
                                                          object:nil
                                                           queue:[NSOperationQueue mainQueue]
                                                      usingBlock:^(__unused NSNotification *note) {
            RCRefreshAllVisibleWindows();
        }];
    }
}