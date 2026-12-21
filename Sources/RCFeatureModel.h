#ifndef RCFeatureModel_H
#define RCFeatureModel_H

#import <Foundation/Foundation.h>
#import "RCPreferences.h"

typedef NS_ENUM(NSInteger, RCFeatureKind) {
    RCFeatureKindArea = 0,
    RCFeatureKindChat = 1,
    RCFeatureKindAvatar = 2,
    RCFeatureKindRoute = 3,
    RCFeatureKindDepthShadow = 4,
    RCFeatureKindMomentsMedia = 5,
    RCFeatureKindMomentsPost = 6,
    RCFeatureKindMomentsExtra = 7,
    RCFeatureKindMomentsInput = 8,
    RCFeatureKindMomentsDetail = 9,
    RCFeatureKindOwnAlbumMaster = 10,
    RCFeatureKindOwnAlbumPart = 11,
    RCFeatureKindFavorites = 12,
    RCFeatureKindService = 13,
    RCFeatureKindAddFriend = 14,
    RCFeatureKindPayment = 15,
    RCFeatureKindRedPacket = 16,
    RCFeatureKindRedKeyboard = 17,
    RCFeatureKindTransfer = 18,
    RCFeatureKindBoolToggle = 19,
    RCFeatureKindGlobalStyle = 20,
    RCFeatureKindThemeCompat = 21,
};

@interface RCSettingFeature : NSObject
@property (nonatomic, copy) NSString *identifier;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *explanation;
@property (nonatomic, assign) RCFeatureKind kind;
@property (nonatomic, assign) NSInteger target;
@property (nonatomic, copy) NSArray<NSString *> *fields;
@property (nonatomic, assign) BOOL restartRequired;
@property (nonatomic, assign) BOOL hasToggle;
@property (nonatomic, assign) BOOL enabled;
@property (nonatomic, assign) BOOL expanded;
@end

#ifdef __cplusplus
extern "C" {
#endif

NSArray<RCSettingFeature *> *RCFeaturesForPage(RCPageIndex page);
BOOL RCHasSpacingForPage(RCPageIndex page);
NSInteger RCSpacingSectionForPage(RCPageIndex page, NSUInteger featureCount);
NSInteger RCFeatureSectionForIndex(RCPageIndex page, NSUInteger index, NSUInteger featureCount);
NSArray<NSNumber *> *RCRootCategoryRoutes(void);

#ifdef __cplusplus
}
#endif

#endif
