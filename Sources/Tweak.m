// SPDX-License-Identifier: MIT
// Pear — 去广告（创维智慧云 com.skyworthdigital.picamera）
#import <UIKit/UIKit.h>
#import <os/log.h>
#import <objc/runtime.h>
#import <stdarg.h>
#import <string.h>
#import <stdio.h>
#import <stdint.h>
#import <substrate.h>

static os_log_t TweakLog(void) {
    static os_log_t log; static dispatch_once_t once;
    dispatch_once(&once, ^{ log = os_log_create(APELIN_PACKAGE_ID, "tweak"); });
    return log;
}
static int gBanner, gSplash, gInter, gPopup;

@interface NSObject (PearAdHooks)
- (id)pear_loadBannerAd:(id)arg1;
- (id)pear_loadBannerAd:(id)a0 andSize:(id)a1 parameter:(id)a2;
- (id)pear_loadSplashAdWithSlotID:(id)a0 andParameter:(id)a1;
- (id)pear_loadSplashAd:(id)arg1;
- (id)pear_loadSplash:(id)arg1 andHandler:(id)arg2;
- (id)pear_loadInterstitialAd:(id)arg1;
- (id)pear_showAd:(id)arg1 toWindow:(id)arg2 bottomView:(id)arg3;
- (id)pear_showSplashAdInWindow:(id)arg1 parameter:(id)arg2;
- (void)pear_onSplashAdShow:(id)arg1 andAdData:(id)arg2;
- (id)pear_loadAd;
- (id)pear_loadAdWithToken:(id)arg1;
- (id)pear_showAdToWindow:(id)arg1 bottomView:(id)arg2;
- (id)pear_loadAdFromServerWithSplashAd:(id)arg1;
@end

@implementation NSObject (PearAdHooks)
- (id)pear_loadBannerAd:(id)a0 andSize:(id)a1 parameter:(id)a2 { if (gBanner) { os_log(TweakLog(), "BLOCK banner sdk in %{public}s", class_getName(self.class)); return nil; } return [self pear_loadBannerAd:a0 andSize:a1 parameter:a2]; }
- (id)pear_loadSplashAdWithSlotID:(id)a0 andParameter:(id)a1 { if (gSplash) { os_log(TweakLog(), "BLOCK splash sdk in %{public}s", class_getName(self.class)); return nil; } return [self pear_loadSplashAdWithSlotID:a0 andParameter:a1]; }
- (id)pear_loadSplashAd:(id)arg1 { if (gSplash) { os_log(TweakLog(), "BLOCK splash sdk2 in %{public}s", class_getName(self.class)); return nil; } return [self pear_loadSplashAd:arg1]; }
- (id)pear_loadBannerAd:(id)arg1 { if (gBanner) { os_log(TweakLog(), "BLOCK banner load in %{public}s", class_getName(self.class)); return nil; } return [self pear_loadBannerAd:arg1]; }
- (id)pear_loadSplash:(id)arg1 andHandler:(id)arg2 { if (gSplash) { os_log(TweakLog(), "BLOCK splash load in %{public}s", class_getName(self.class)); return nil; } return [self pear_loadSplash:arg1 andHandler:arg2]; }
- (id)pear_loadInterstitialAd:(id)arg1 { if (gInter) { os_log(TweakLog(), "BLOCK interstitial load in %{public}s", class_getName(self.class)); return nil; } return [self pear_loadInterstitialAd:arg1]; }
- (id)pear_showAd:(id)arg1 toWindow:(id)arg2 bottomView:(id)arg3 { if (gSplash) { os_log(TweakLog(), "BLOCK splash show in %{public}s", class_getName(self.class)); return nil; } return [self pear_showAd:arg1 toWindow:arg2 bottomView:arg3]; }
- (id)pear_showSplashAdInWindow:(id)arg1 parameter:(id)arg2 { if (gSplash) { os_log(TweakLog(), "BLOCK splash2 show in %{public}s", class_getName(self.class)); return nil; } return [self pear_showSplashAdInWindow:arg1 parameter:arg2]; }
- (void)pear_onSplashAdShow:(id)arg1 andAdData:(id)arg2 { os_log(TweakLog(), "BLOCK onSplashAdShow in %{public}s", class_getName(self.class)); }
- (id)pear_loadAd { if (gSplash) { os_log(TweakLog(), "BLOCK splash loadAd in %{public}s", class_getName(self.class)); return nil; } return [self pear_loadAd]; }
- (id)pear_loadAdWithToken:(id)arg1 { if (gSplash) { os_log(TweakLog(), "BLOCK splash loadAdWithToken in %{public}s", class_getName(self.class)); return nil; } return [self pear_loadAdWithToken:arg1]; }
- (id)pear_showAdToWindow:(id)arg1 bottomView:(id)arg2 { os_log(TweakLog(), "BLOCK showAdToWindow in %{public}s", class_getName(self.class)); return nil; }
- (id)pear_loadAdFromServerWithSplashAd:(id)arg1 { if (gSplash) { os_log(TweakLog(), "BLOCK loadAdFromServer in %{public}s", class_getName(self.class)); return nil; } return [self pear_loadAdFromServerWithSplashAd:arg1]; }
static BOOL gRemovingAd; // 防重入：removeFromSuperview 会再次触发 didMoveToWindow
static void (*gOrigDidMoveToWindow)(id, SEL);
- (void)pear_didMoveToWindow {
    UIView *v = (UIView *)self;
    if (gSplash && v.window && !gRemovingAd) {
        const char *nm = class_getName(self.class);
        if (strstr(nm, "SplashAd") || strstr(nm, "KSAd") || strstr(nm, "TK_VIEW")) {
            os_log(TweakLog(), "BLOCK ad view %{public}s removed", nm);
            gRemovingAd = YES;
            [v removeFromSuperview];
            gRemovingAd = NO;
            return;
        }
    }
    if (gOrigDidMoveToWindow) gOrigDidMoveToWindow(self, _cmd);
}
@end

@interface UIApplication (PearURLBlock)
- (void)pear_openURL:(NSURL*)url options:(NSDictionary*)opts completionHandler:(void (^)(BOOL))h;
- (BOOL)pear_openURL2:(NSURL*)url;
@end
@implementation UIApplication (PearURLBlock)
static BOOL PearShouldBlockURL(NSURL *url) {
    if (!url) return NO;
    NSString *s = url.absoluteString;
    if (!s || s.length == 0) return NO;
    // 只放行本 app 自身与系统安全 scheme，阻断广告落地页/电商跳转
    NSString *sch = url.scheme.lowercaseString;
    if ([sch hasPrefix:@"http"]) { // 落地页一律拦截（广告跳转）
        os_log(TweakLog(), "BLOCK openURL http %{public}s", s.UTF8String);
        return YES;
    }
    if ([s containsString:@"jdmobile"] || [s containsString:@"jd.com"] ||
        [s containsString:@"taobao"] || [s containsString:@"tmall"] ||
        [s containsString:@"pinduoduo"] || [s containsString:@"openapp"]) {
        os_log(TweakLog(), "BLOCK openURL commerce %{public}s", s.UTF8String);
        return YES;
    }
    return NO;
}
- (void)pear_openURL:(NSURL*)url options:(NSDictionary*)opts completionHandler:(void (^)(BOOL))h {
    if (PearShouldBlockURL(url)) { if (h) h(NO); return; }
    [self pear_openURL:url options:opts completionHandler:h];
}
- (BOOL)pear_openURL2:(NSURL*)url {
    if (PearShouldBlockURL(url)) return NO;
    return [self pear_openURL2:url];
}
@end

static void HookImp(Class cls, const char *sel, const char *pearSel) {
    if (!cls) { os_log(TweakLog(), "noclass for %{public}s", sel); return; }
    Method m = class_getInstanceMethod(cls, sel_registerName(sel));
    if (!m) {
        for (Class k = cls; k; k = class_getSuperclass(k)) {
            unsigned int n = 0; Method *list = class_copyMethodList(k, &n);
            for (unsigned int i = 0; i < n; i++) {
                const char *sn = sel_getName(method_getName(list[i]));
                if (strstr(sn, "plash") || strstr(sn, "anner") || strstr(sn, "nterstitial") || strstr(sn, "loadAd") || strstr(sn, "showAd"))
                    os_log(TweakLog(), "  %{public}s -> %{public}s", class_getName(k), sn);
            }
            free(list);
        }
        os_log(TweakLog(), "nomethod %{public}s on %{public}s", sel, class_getName(cls)); return; }
    Method m2 = class_getInstanceMethod(cls, sel_registerName(pearSel));
    if (!m2) { os_log(TweakLog(), "nopear %{public}s", pearSel); return; }
    MSHookMessageEx(cls, sel_registerName(sel), method_getImplementation(m2), NULL);
    os_log(TweakLog(), "hook %{public}s %{public}s", class_getName(cls), sel);
}


static void HookAllImp(Class cls, const char *sel, const char *pearSel) {
    unsigned int n = 0;
    Method *list = class_copyMethodList(cls, &n);
    for (unsigned int i = 0; i < n; i++) {
        if (strcmp(sel_getName(method_getName(list[i])), sel) == 0) {
            MSHookMessageEx(cls, sel_registerName(sel), method_getImplementation(class_getInstanceMethod(NSClassFromString(@"NSObject"), sel_registerName(pearSel))), NULL);
            break;
        }
    }
    free(list);
}

static void HookSelEverywhere(const char *sel, const char *pearSel) {
    int total = objc_getClassList(NULL, 0);
    if (total <= 0) return;
    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned long)total);
    total = objc_getClassList(classes, total);
    int hooked = 0;
    for (int i = 0; i < total && hooked < 200; i++) {
        Class cls = classes[i];
        Method m = class_getInstanceMethod(cls, sel_registerName(sel));
        if (!m) continue;
        IMP imp = method_getImplementation(m);
        if (!imp) continue;
        Method pm = class_getInstanceMethod(NSClassFromString(@"NSObject"), sel_registerName(pearSel));
        if (!pm) continue;
        MSHookMessageEx(cls, sel_registerName(sel), method_getImplementation(pm), NULL);
        os_log(TweakLog(), "hook %{public}s %{public}s", class_getName(cls), sel);
        hooked++;
    }
    free(classes);
    os_log(TweakLog(), "done %{public}s hooked=%d", sel, hooked);
}

__attribute__((constructor)) static void TweakInitialize(void) {
    os_log(TweakLog(), "ApelinLoaded %{public}s in %{public}s", APELIN_BUILD_ID, getprogname());
    const char *pn = getprogname();
    if (strcmp(pn, "创维智慧云") != 0 && strcmp(pn, "JAESCanu") != 0) return;
    gBanner = 1; gSplash = 1; gInter = 1; gPopup = 1;

    // 视图层兜底：hook UIView didMoveToWindow，运行时按类名移除广告视图
    // （KS/ABU 等 SDK 类懒加载，constructor 时类列表里没有，必须运行时判断）
    Method um = class_getInstanceMethod([UIView class], @selector(didMoveToWindow));
    Method pm = class_getInstanceMethod([UIView class], @selector(pear_didMoveToWindow));
    if (um && pm) {
        gOrigDidMoveToWindow = (void (*)(id, SEL))method_getImplementation(um);
        MSHookMessageEx([UIView class], @selector(didMoveToWindow), method_getImplementation(pm), NULL);
        os_log(TweakLog(), "hook UIView didMoveToWindow (runtime name check)");
    }

    HookSelEverywhere("loadBannerAdWithSlotID:andSize:parameter:", "pear_loadBannerAd:andSize:parameter:");
    HookSelEverywhere("loadSplashAdWithSlotID:andParameter:", "pear_loadSplashAdWithSlotID:andParameter:");
    HookSelEverywhere("loadSplashAd:", "pear_loadSplashAd:");
    HookSelEverywhere("showSplashAdInWindow:parameter:", "pear_showSplashAdInWindow:parameter:");
    HookSelEverywhere("loadBannerAd:", "pear_loadBannerAd:");
    HookSelEverywhere("loadSplash:andHandler:", "pear_loadSplash:andHandler:");
    HookSelEverywhere("loadInterstitialAd:", "pear_loadInterstitialAd:");

    // 拦截广告落地页/电商跳转
    HookImp([UIApplication class], "openURL:options:completionHandler:", "pear_openURL:options:completionHandler:");
    HookImp([UIApplication class], "openURL:", "pear_openURL2:");
    // 跳过开屏加载的 5 秒等待定时器：JANewLYADManager startSplashLoadTimer / lySplashLoadTimeout
    {
        Class ly = NSClassFromString(@"JANewLYADManager");
        if (ly) {
            Method m1 = class_getInstanceMethod(ly, sel_registerName("startSplashLoadTimer"));
            Method m2 = class_getInstanceMethod(ly, sel_registerName("lySplashLoadTimeout"));
            if (m1 && m2) {
                MSHookMessageEx(ly, sel_registerName("startSplashLoadTimer"),
                    imp_implementationWithBlock(^(id self) {
                        os_log(TweakLog(), "SKIP splash load timer -> immediate timeout");
                        [(id)self performSelector:sel_registerName("lySplashLoadTimeout")];
                    }), NULL);
                os_log(TweakLog(), "hook JANewLYADManager startSplashLoadTimer skipped");
            }
        }
    }
    os_log(TweakLog(), "hooks installed");
}
