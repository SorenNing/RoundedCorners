#ifndef RCHooks_H
#define RCHooks_H

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <math.h>

static inline Class RCClass(NSString *name) {
    return name.length ? objc_lookUpClass(name.UTF8String) : Nil;
}

static inline BOOL RCKindOf(id obj, NSString *className) {
    Class cls = RCClass(className);
    return cls && obj && [obj isKindOfClass:cls];
}

static inline id RCIvarObj(id obj, const char *ivarName) {
    if (!obj || !ivarName) return nil;
    Ivar iv = class_getInstanceVariable(object_getClass(obj), ivarName);
    if (!iv) return nil;
    const char *enc = ivar_getTypeEncoding(iv);
    if (!enc || enc[0] != '@') return nil;
    return object_getIvar(obj, iv);
}

static inline UIView *RCIvarView(id obj, const char *ivarName) {
    id val = RCIvarObj(obj, ivarName);
    return [val isKindOfClass:[UIView class]] ? (UIView *)val : nil;
}

static inline id RCPropObj(id obj, NSString *selName) {
    if (!obj || !selName.length) return nil;
    SEL sel = NSSelectorFromString(selName);
    Method m = class_getInstanceMethod(object_getClass(obj), sel);
    if (!m || method_getNumberOfArguments(m) != 2) return nil;
    char ret[8] = {0};
    method_getReturnType(m, ret, sizeof(ret));
    if (ret[0] != '@') return nil;
    return ((id (*)(id, SEL))objc_msgSend)(obj, sel);
}

static inline UIView *RCPropView(id obj, NSString *selName) {
    id val = RCPropObj(obj, selName);
    return [val isKindOfClass:[UIView class]] ? (UIView *)val : nil;
}

static inline BOOL RCIsProtectedWebOrMiniContainerName(NSString *clsName) {
    if (!clsName.length) return NO;
    static NSArray<NSString *> *prefixes = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        prefixes = @[@"WK", @"MMLiteApp", @"LiteApp", @"WAApp", @"WAGame", @"Wxa",
                     @"AppBrand", @"MiniProgram", @"MagicBrush", @"Skyline", @"Nirvana"];
    });
    for (NSString *prefix in prefixes) {
        if ([clsName containsString:prefix]) return YES;
    }
    return NO;
}

static inline BOOL RCIsInsideProtectedContainer(UIView *view) {
    NSInteger depth = 0;
    for (UIView *v = view; v && depth < 64; v = v.superview, depth++) {
        NSString *name = NSStringFromClass(v.class);
        if (RCIsProtectedWebOrMiniContainerName(name)) return YES;
        if ([v isKindOfClass:[UITextField class]] && ((UITextField *)v).secureTextEntry) return YES;
    }
    return NO;
}

static inline BOOL RCIsGlassLayerOrView(UIView *view) {
    if (!view) return NO;
    NSString *name = NSStringFromClass(view.class);
    if ([name hasPrefix:@"WGP"] || [name containsString:@"GlassPlatter"]) return YES;
    if ([view isKindOfClass:[UIVisualEffectView class]] && [name hasPrefix:@"WGP"]) return YES;
    return NO;
}

static inline BOOL RCViewHasGlassPlatter(UIView *view) {
    if (!view) return NO;
    if (RCIsGlassLayerOrView(view)) return YES;
    for (UIView *sub in view.subviews) {
        if (RCIsGlassLayerOrView(sub)) return YES;
    }
    return NO;
}

static inline UIView *RCViewGlassPlatter(UIView *view) {
    if (!view) return nil;
    for (UIView *sub in view.subviews) {
        if (RCIsGlassLayerOrView(sub)) return sub;
    }
    return nil;
}

static inline void RCApplyRadiusToLayer(CALayer *layer, CGFloat radius, CACornerMask corners, BOOL clip) {
    if (!layer) return;
    CGFloat r = MAX(0.0, radius);
    BOOL needCurve = (layer.cornerCurve != kCACornerCurveContinuous);
    BOOL needRadius = fabs(layer.cornerRadius - r) > 0.05;
    BOOL needCorners = (layer.maskedCorners != corners);
    BOOL needClip = clip ? !layer.masksToBounds : NO;
    if (!needCurve && !needRadius && !needCorners && !needClip) return;
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    if (needCurve) layer.cornerCurve = kCACornerCurveContinuous;
    if (needRadius) layer.cornerRadius = r;
    if (needCorners) layer.maskedCorners = corners;
    if (clip && !layer.masksToBounds) layer.masksToBounds = YES;
    [CATransaction commit];
}

static inline void RCApplyRadiusToView(UIView *view, CGFloat radius, CACornerMask corners, BOOL clip) {
    if (!view) return;
    CGRect b = view.bounds;
    CGFloat maxR = (b.size.width > 1.0 && b.size.height > 1.0) ? (MIN(b.size.width, b.size.height) * 0.5) : radius;
    CGFloat clamped = MIN(MAX(0.0, radius), MAX(0.0, maxR));
    RCApplyRadiusToLayer(view.layer, clamped, corners, clip);
}

static inline UIViewController *RCOwningViewController(UIView *view) {
    UIResponder *r = view;
    NSInteger hops = 0;
    while (r && hops < 48) {
        if ([r isKindOfClass:[UIViewController class]]) return (UIViewController *)r;
        r = r.nextResponder;
        hops++;
    }
    return nil;
}

static inline NSMutableSet<NSString *> *RCSwizzledTokens(void) {
    static NSMutableSet<NSString *> *set = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ set = [NSMutableSet set]; });
    return set;
}

static inline BOOL RCMarkSwizzled(Class cls, SEL sel) {
    if (!cls || !sel) return NO;
    NSMutableSet<NSString *> *set = RCSwizzledTokens();
    @synchronized (set) {
        NSString *key = [NSString stringWithFormat:@"%p:%s", (__bridge void *)cls, sel_getName(sel)];
        if ([set containsObject:key]) return NO;
        [set addObject:key];
        return YES;
    }
}

static inline void RCSwizzleBool0(Class cls, SEL sel, BOOL (^overrideBlock)(id selfObj, BOOL origVal)) {
    if (!cls || !sel || !overrideBlock) return;
    Method m = class_getInstanceMethod(cls, sel);
    if (!m || method_getNumberOfArguments(m) != 2) return;
    char ret[8] = {0};
    method_getReturnType(m, ret, sizeof(ret));
    if (ret[0] != 'B' && ret[0] != 'c') return;
    if (!RCMarkSwizzled(cls, sel)) return;
    IMP orig = method_getImplementation(m);
    IMP rep = imp_implementationWithBlock(^BOOL(id selfObj) {
        BOOL origVal = ((BOOL (*)(id, SEL))orig)(selfObj, sel);
        if (NSThread.isMainThread) return overrideBlock(selfObj, origVal);
        return origVal;
    });
    if (rep) class_replaceMethod(cls, sel, rep, method_getTypeEncoding(m));
}

static inline void RCSwizzleVoid0(Class cls, SEL sel, void (^postBlock)(id selfObj)) {
    if (!cls || !sel || !postBlock) return;
    Method m = class_getInstanceMethod(cls, sel);
    if (!m || method_getNumberOfArguments(m) != 2) return;
    char ret[8] = {0};
    method_getReturnType(m, ret, sizeof(ret));
    if (ret[0] != 'v') return;
    if (!RCMarkSwizzled(cls, sel)) return;
    IMP orig = method_getImplementation(m);
    IMP rep = imp_implementationWithBlock(^(id selfObj) {
        ((void (*)(id, SEL))orig)(selfObj, sel);
        if (NSThread.isMainThread) postBlock(selfObj);
    });
    if (rep) class_replaceMethod(cls, sel, rep, method_getTypeEncoding(m));
}

static inline void RCSwizzleVoid1Obj(Class cls, SEL sel, void (^postBlock)(id selfObj, id arg)) {
    if (!cls || !sel || !postBlock) return;
    Method m = class_getInstanceMethod(cls, sel);
    if (!m || method_getNumberOfArguments(m) != 3) return;
    char ret[8] = {0};
    method_getReturnType(m, ret, sizeof(ret));
    if (ret[0] != 'v') return;
    if (!RCMarkSwizzled(cls, sel)) return;
    IMP orig = method_getImplementation(m);
    IMP rep = imp_implementationWithBlock(^(id selfObj, id arg) {
        ((void (*)(id, SEL, id))orig)(selfObj, sel, arg);
        if (NSThread.isMainThread) postBlock(selfObj, arg);
    });
    if (rep) class_replaceMethod(cls, sel, rep, method_getTypeEncoding(m));
}

static inline void RCSwizzleVoid1Bool(Class cls, SEL sel, void (^postBlock)(id selfObj, BOOL flag)) {
    if (!cls || !sel || !postBlock) return;
    Method m = class_getInstanceMethod(cls, sel);
    if (!m || method_getNumberOfArguments(m) != 3) return;
    char ret[8] = {0};
    method_getReturnType(m, ret, sizeof(ret));
    if (ret[0] != 'v') return;
    if (!RCMarkSwizzled(cls, sel)) return;
    IMP orig = method_getImplementation(m);
    IMP rep = imp_implementationWithBlock(^(id selfObj, BOOL flag) {
        ((void (*)(id, SEL, BOOL))orig)(selfObj, sel, flag);
        if (NSThread.isMainThread) postBlock(selfObj, flag);
    });
    if (rep) class_replaceMethod(cls, sel, rep, method_getTypeEncoding(m));
}

static inline void RCSwizzleVoid1Rect(Class cls, SEL sel, void (^postBlock)(id selfObj, CGRect rect)) {
    if (!cls || !sel || !postBlock) return;
    Method m = class_getInstanceMethod(cls, sel);
    if (!m || method_getNumberOfArguments(m) != 3) return;
    char ret[8] = {0};
    method_getReturnType(m, ret, sizeof(ret));
    if (ret[0] != 'v') return;
    if (!RCMarkSwizzled(cls, sel)) return;
    IMP orig = method_getImplementation(m);
    IMP rep = imp_implementationWithBlock(^(id selfObj, CGRect rect) {
        ((void (*)(id, SEL, CGRect))orig)(selfObj, sel, rect);
        if (NSThread.isMainThread) postBlock(selfObj, rect);
    });
    if (rep) class_replaceMethod(cls, sel, rep, method_getTypeEncoding(m));
}

#endif
