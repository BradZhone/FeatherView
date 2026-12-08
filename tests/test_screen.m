// Linked into every test program that opens windows. With FEATHER_TEST_SCREEN set to (part of) a
// display's name — `FEATHER_TEST_SCREEN=DELL make test` — a window that would appear on the built-in
// display is shown on that one instead, at the same place relative to the screen, so a test run
// does not cover the screen someone is working on. Windows placed elsewhere on purpose (off-screen
// fixtures, ones already on another display) are left where they are. Without the variable nothing
// changes.
#import <Cocoa/Cocoa.h>
#import <objc/runtime.h>

static NSScreen *gTarget, *gBuiltIn;

static NSScreen *screenNamed(const char *want) {
    for (NSScreen *s in NSScreen.screens)
        if ([s.localizedName.lowercaseString containsString:@(want).lowercaseString]) return s;
    return nil;
}

static NSRect moved(NSRect f) {
    if (!gTarget || !gBuiltIn || !NSIntersectsRect(f, gBuiltIn.frame)) return f;
    NSRect from = gBuiltIn.visibleFrame, to = gTarget.visibleFrame;
    f.origin.x = to.origin.x + (f.origin.x - from.origin.x);
    f.origin.y = NSMaxY(to) - (NSMaxY(from) - f.origin.y);           // keep the distance from the top
    f.size.width = MIN(f.size.width, to.size.width);
    f.size.height = MIN(f.size.height, to.size.height);
    f.origin.x = MIN(MAX(f.origin.x, to.origin.x), NSMaxX(to) - f.size.width);
    f.origin.y = MIN(MAX(f.origin.y, to.origin.y), NSMaxY(to) - f.size.height);
    return f;
}

static void (*origSetFrame)(id, SEL, NSRect, BOOL);
static void (*origOrder)(id, SEL, NSWindowOrderingMode, NSInteger);

static void ftSetFrame(NSWindow *w, SEL s, NSRect f, BOOL display) { origSetFrame(w, s, moved(f), display); }
static void ftOrder(NSWindow *w, SEL s, NSWindowOrderingMode m, NSInteger rel) {
    if (m != NSWindowOut) {
        NSRect f = moved(w.frame);
        if (!NSEqualRects(f, w.frame)) origSetFrame(w, @selector(setFrame:display:), f, NO);
    }
    origOrder(w, s, m, rel);
}

__attribute__((constructor)) static void placeTestWindows(void) {
    const char *want = getenv("FEATHER_TEST_SCREEN");
    if (!want || !*want) return;
    @autoreleasepool {
        for (NSScreen *s in NSScreen.screens) {
            CGDirectDisplayID d = [s.deviceDescription[@"NSScreenNumber"] unsignedIntValue];
            if (CGDisplayIsBuiltin(d)) gBuiltIn = s;
        }
        gTarget = screenNamed(want);
        if (!gTarget || gTarget == gBuiltIn) { fprintf(stderr, "FEATHER_TEST_SCREEN: no display matching \"%s\"\n", want); exit(2); }
        Method a = class_getInstanceMethod(NSWindow.class, @selector(setFrame:display:));
        origSetFrame = (void *)method_setImplementation(a, (IMP)ftSetFrame);
        Method b = class_getInstanceMethod(NSWindow.class, @selector(orderWindow:relativeTo:));
        origOrder = (void *)method_setImplementation(b, (IMP)ftOrder);
    }
}
