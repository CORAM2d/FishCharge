#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/runtime.h>
#import <objc/message.h>
static double now(void) { return NSProcessInfo.processInfo.systemUptime; }
#define S(x) sel_registerName(x)
int main(int argc, char **argv) { @autoreleasepool {
    setbuf(stdout, NULL);
    printf("uid %d, dlopen %s\n", geteuid(), dlopen("/System/Library/PrivateFrameworks/PowerUI.framework/PowerUI", RTLD_NOW) ? "ok" : dlerror());
    Class cls = objc_getClass("PowerUISmartChargeClient");
    if (!cls) { puts("no class"); return 1; }
    if (argc > 1) { unsigned n; Method *m = class_copyMethodList(cls, &n); for (unsigned i = 0; i < n; i++) printf("  %s  %s\n", sel_getName(method_getName(m[i])), method_getTypeEncoding(m[i])); }
    double t = now();
    id c = ((id (*)(id, SEL, id))objc_msgSend)([cls alloc], S("initWithClientName:"), @"FishCharge");
    printf("client %s %.2f s\n", c ? "ok" : "nil", now() - t);
    t = now(); printf("isMCLSupported %d %.2f s\n", ((BOOL (*)(id, SEL))objc_msgSend)(c, S("isMCLSupported")), now() - t);
    void (^state)(const char *) = ^(const char *what) {
        NSError *e = nil, *f = nil; double t = now();
        unsigned char l = ((unsigned char (*)(id, SEL, NSError **))objc_msgSend)(c, S("getMCLLimitWithError:"), &e);
        unsigned long long on = ((unsigned long long (*)(id, SEL, NSError **))objc_msgSend)(c, S("isMCLCurrentlyEnabled:"), &f);
        printf("%s: limit %d (%s), enabled %llu (%s) %.2f s\n", what, l, e.description.UTF8String ?: "-", on, f.description.UTF8String ?: "-", now() - t);
    };
    state("start");
    NSError *e = nil; t = now(); NSArray *a = ((id (*)(id, SEL, NSError **))objc_msgSend)(c, S("availableChargeLimitsWithError:"), &e);
    printf("available %s (%s) %.2f s\n", [[a description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "].UTF8String ?: "nil", e.description.UTF8String ?: "-", now() - t);
    for (NSNumber *v in @[@80, @85, @83, @75, @100]) {
        e = nil; t = now(); BOOL ok = ((BOOL (*)(id, SEL, unsigned char, NSError **))objc_msgSend)(c, S("setMCLLimit:error:"), v.unsignedCharValue, &e);
        printf("set %d: %d (%s) %.2f s\n", v.intValue, ok, e.description.UTF8String ?: "-", now() - t); state("   then"); usleep(500000); state("   0.5 s later");
    }
    e = nil; BOOL ok = ((BOOL (*)(id, SEL, NSError **))objc_msgSend)(c, S("enableMCL:"), &e); printf("enable: %d (%s)\n", ok, e.description.UTF8String ?: "-"); state("   then");
    e = nil; ok = ((BOOL (*)(id, SEL, NSError **))objc_msgSend)(c, S("disableMCL:"), &e); printf("disable: %d (%s)\n", ok, e.description.UTF8String ?: "-"); state("   then");
} return 0; }
