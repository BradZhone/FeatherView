#import "FindBarView.h"
#import "Localization.h"

@implementation FindBarView

+ (instancetype)barWithDelegate:(id<NSSearchFieldDelegate>)delegate target:(id)target
                     replaceOne:(SEL)replaceOne replaceAll:(SEL)replaceAll {
    FindBarView *bar = [[FindBarView alloc] initWithFrame:NSMakeRect(0, 0, 800, 32)];
    NSSearchField *search = [[NSSearchField alloc] initWithFrame:NSZeroRect];
    search.placeholderString = FTL(@"Find");
    search.delegate = delegate;
    search.sendsWholeSearchString = YES;
    NSTextField *replace = [[NSTextField alloc] initWithFrame:NSZeroRect];
    replace.placeholderString = FTL(@"Replace with");
    replace.delegate = delegate;
    NSButton *one = [NSButton buttonWithTitle:FTL(@"Replace") target:target action:replaceOne];
    NSButton *all = [NSButton buttonWithTitle:FTL(@"Replace All") target:target action:replaceAll];
    one.controlSize = all.controlSize = NSControlSizeSmall;
    one.font = all.font = [NSFont systemFontOfSize:NSFont.smallSystemFontSize];
    [one sizeToFit]; [all sizeToFit];
    NSTextField *info = [NSTextField labelWithString:@""];
    info.font = [NSFont systemFontOfSize:11];
    info.textColor = NSColor.secondaryLabelColor;
    bar.find = search; bar.replace = replace; bar.one = one; bar.all = all; bar.info = info;
    for (NSView *v in @[search, replace, one, all, info]) [bar addSubview:v];
    [bar resizeSubviewsWithOldSize:bar.bounds.size];
    bar.hidden = YES;
    return bar;
}

- (BOOL)isFlipped { return YES; }

- (void)setFindOnly:(BOOL)v {
    _findOnly = v;
    _replace.hidden = _one.hidden = _all.hidden = v;
    [self resizeSubviewsWithOldSize:self.bounds.size];
}

- (void)resizeSubviewsWithOldSize:(NSSize)old {
    if (_findOnly) {
        CGFloat w = self.bounds.size.width;
        _find.frame = NSMakeRect(8, 5, MIN(320, w - 120), 22);
        _info.frame = NSMakeRect(NSMaxX(_find.frame) + 8, 8, MAX(0, w - NSMaxX(_find.frame) - 16), 16);
        return;
    }
    CGFloat w = self.bounds.size.width, pad = 8;
    CGFloat btns = _one.frame.size.width + _all.frame.size.width + pad, infoW = 90;
    CGFloat fieldW = MAX(80, MIN(280, (w - btns - infoW - pad * 5) / 2));
    _find.frame = NSMakeRect(pad, 5, fieldW, 22);
    _replace.frame = NSMakeRect(NSMaxX(_find.frame) + pad, 5, fieldW, 22);
    CGFloat x = NSMaxX(_replace.frame) + pad;
    _one.frame = (NSRect){{x, 3}, _one.frame.size};
    _all.frame = (NSRect){{NSMaxX(_one.frame) + 4, 3}, _all.frame.size};
    _info.frame = NSMakeRect(NSMaxX(_all.frame) + pad, 8, MAX(0, w - NSMaxX(_all.frame) - 2 * pad), 16);
}

@end
