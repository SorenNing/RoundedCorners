#ifndef RCCardEngine_H
#define RCCardEngine_H

#import <UIKit/UIKit.h>
#import "RCPreferences.h"

typedef struct {
    BOOL active;
    RCAreaID area;
    double radius;
    double margin;
    double cardSpacing;
    BOOL depthShadow;
    BOOL skipDarkShadow;
    BOOL forceTransparentBg;
    BOOL preserveExistingBg;
} RCSectionCardStyle;

#ifdef __cplusplus
extern "C" {
#endif

void RCInstallCardEngine(void);
void RCRefreshAllVisibleWindows(void);
RCSectionCardStyle RCResolveSectionStyle(UITableView *tableView, NSInteger section);
void RCStyleSearchBar(UIView *searchBar, double radius, double margin, BOOL activeEntered);

#ifdef __cplusplus
}
#endif

#endif
