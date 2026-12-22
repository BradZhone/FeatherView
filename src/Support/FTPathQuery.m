#import "FTPathQuery.h"

@implementation FTPathQuery

+ (instancetype)queryWithText:(NSString *)text {
    NSString *s = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (s.length >= 2) {
        unichar a = [s characterAtIndex:0], b = [s characterAtIndex:s.length - 1];
        if (a == b && (a == '"' || a == '\'')) s = [s substringWithRange:NSMakeRange(1, s.length - 2)];
    }
    if (![s hasPrefix:@"/"] && ![s hasPrefix:@"~"]) return nil;
    s = [s stringByExpandingTildeInPath];
    if (![s isAbsolutePath]) return nil;
    s = s.stringByStandardizingPath;

    FTPathQuery *q = [FTPathQuery new];
    q.path = s;
    BOOL dir = NO;
    if ([NSFileManager.defaultManager fileExistsAtPath:s isDirectory:&dir]) {
        q.kind = dir ? FTPathQueryFolder : FTPathQueryFile;
        return q;
    }
    // ":12" or ":12:5" after a path that does exist.
    NSRange r = [s rangeOfString:@":" options:NSBackwardsSearch];
    while (r.location != NSNotFound && r.location > 0) {
        NSString *tail = [s substringFromIndex:r.location + 1];
        NSArray<NSString *> *parts = [tail componentsSeparatedByString:@":"];
        BOOL numeric = parts.count >= 1 && parts.count <= 2;
        for (NSString *p in parts) numeric = numeric && p.length && [p rangeOfCharacterFromSet:NSCharacterSet.decimalDigitCharacterSet.invertedSet].location == NSNotFound;
        NSString *base = [s substringToIndex:r.location];
        if (numeric && [NSFileManager.defaultManager fileExistsAtPath:base isDirectory:&dir] && !dir) {
            q.path = base;
            q.line = (NSUInteger)parts[0].integerValue;
            q.column = parts.count > 1 ? (NSUInteger)parts[1].integerValue : 0;
            if (q.line > 0) { q.kind = FTPathQueryFile; return q; }
        }
        r = [base rangeOfString:@":" options:NSBackwardsSearch];
    }
    q.kind = FTPathQueryMissing;
    return q;
}

- (NSString *)displayPath { return self.path.stringByAbbreviatingWithTildeInPath; }

@end
