// The whole iOS shell: a window, a scene delegate and Blood's view controller.
#import <UIKit/UIKit.h>
#import "BloodViewController.h"
#import "BloodApp.h"

// The app takes its folder, date, appearance and safe area as one message when it opens.
static uint64_t openPocket(const uint8_t *snap, size_t len) {
    (void)snap; (void)len;
    UIWindow *window = nil;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if ([scene isKindOfClass:UIWindowScene.class]) window = ((UIWindowScene *)scene).windows.firstObject;
    }
    NSString *dir = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSDate *now = NSDate.date;
    long local = (long)now.timeIntervalSince1970 + (long)[NSTimeZone.localTimeZone secondsFromGMTForDate:now];
    BOOL dark = window.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark;
    UIEdgeInsets safe = window.safeAreaInsets;
    NSString *config = [NSString stringWithFormat:@"%@\n%ld\n%ld\n%d\n%ld\n%ld", dir, local / 86400,
                        local % 86400 / 60, dark ? 1 : 0, lround(safe.top), lround(safe.bottom)];
    NSData *data = [config dataUsingEncoding:NSUTF8StringEncoding];
    return blood_ios_open((void *)data.bytes, data.length);
}
static bool closePocket(uint64_t handle) { return blood_ios_close(handle); }
static uint32_t eventPocket(uint64_t handle, uint32_t kind, uint32_t mods, int32_t a, int32_t b,
                            uint64_t now, bool reduceMotion, const uint8_t *text, size_t len) {
    return blood_ios_event(handle, kind, mods, a, b, now, reduceMotion, (void *)text, len);
}
static int32_t trapCode(void) { return blood_last_trap_code(); }
static const char *trapMsg(void) { return (const char *)blood_last_trap_msg(); }

@interface PocketScene : UIResponder <UIWindowSceneDelegate>
@property(nonatomic) UIWindow *window;
@end
@implementation PocketScene
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)options {
    BloodIosCallbacks callbacks = {
        .open = openPocket, .close = closePocket, .event = eventPocket,
        .last_trap_code = trapCode, .last_trap_msg = trapMsg,
    };
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    UIViewController *root = [[BloodViewController alloc] initWithCallbacks:&callbacks];
    root.view.backgroundColor = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
        BOOL dark = traits.userInterfaceStyle == UIUserInterfaceStyleDark;
        CGFloat r = dark ? 0x10 : 0xF7, g = dark ? 0x10 : 0xF6, b = dark ? 0x12 : 0xF3;
        return [UIColor colorWithRed:r / 255 green:g / 255 blue:b / 255 alpha:1];
    }];
    self.window.rootViewController = root;
    [self.window makeKeyAndVisible];
}
@end

@interface PocketApp : UIResponder <UIApplicationDelegate>
@end
@implementation PocketApp
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(PocketApp.class));
    }
}
