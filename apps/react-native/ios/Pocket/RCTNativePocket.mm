#import "RCTNativePocket.h"

@implementation RCTNativePocket {
  dispatch_queue_t _io;
}

+ (NSString *)moduleName
{
  return @"NativePocket";
}

- (instancetype)init
{
  if (self = [super init]) {
    _io = dispatch_queue_create("pocket.io", DISPATCH_QUEUE_SERIAL);
  }
  return self;
}

- (NSURL *)file
{
  NSURL *dir = [NSFileManager.defaultManager URLsForDirectory:NSApplicationSupportDirectory
                                                    inDomains:NSUserDomainMask].firstObject;
  [NSFileManager.defaultManager createDirectoryAtURL:dir
                         withIntermediateDirectories:YES
                                          attributes:nil
                                               error:nil];
  return [dir URLByAppendingPathComponent:@"pocket.json"];
}

- (void)read:(RCTPromiseResolveBlock)resolve reject:(RCTPromiseRejectBlock)reject
{
  dispatch_async(_io, ^{
    NSString *text = [NSString stringWithContentsOfURL:[self file] encoding:NSUTF8StringEncoding error:nil];
    resolve(text ?: (id)kCFNull);
  });
}

- (void)write:(NSString *)text
{
  dispatch_async(_io, ^{
    NSError *error = nil;
    // atomically:YES writes a temporary file and renames it over the old one.
    if (![text writeToURL:[self file] atomically:YES encoding:NSUTF8StringEncoding error:&error]) {
      NSLog(@"Could not save: %@", error);
    }
  });
}

- (void)ready
{
  NSLog(@"POCKET_READY");
}

- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
    (const facebook::react::ObjCTurboModule::InitParams &)params
{
  return std::make_shared<facebook::react::NativePocketSpecJSI>(params);
}

@end
