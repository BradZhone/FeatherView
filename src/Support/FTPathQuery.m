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

NSArray<FTPathQuery *> *FTPathCompletions(NSString *text, NSUInteger limit) {
    NSString *s = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (s.length >= 2) {
        unichar a = [s characterAtIndex:0], b = [s characterAtIndex:s.length - 1];
        if (a == b && (a == '"' || a == '\'')) s = [s substringWithRange:NSMakeRange(1, s.length - 2)];
    }
    if (![s hasPrefix:@"/"] && ![s hasPrefix:@"~"]) return @[];
    BOOL endsWithSlash = [s hasSuffix:@"/"];      // read before expanding: ~/ loses its trailing slash
    s = [s stringByExpandingTildeInPath];
    if (![s isAbsolutePath]) return @[];
    BOOL dir = NO;
    NSString *folder, *prefix;
    if (endsWithSlash || [s isEqualToString:@"/"]) { folder = s.stringByStandardizingPath; prefix = @""; }
    else {
        folder = s.stringByDeletingLastPathComponent.stringByStandardizingPath;
        prefix = s.lastPathComponent;
    }
    if (![NSFileManager.defaultManager fileExistsAtPath:folder isDirectory:&dir] || !dir) return @[];
    BOOL hidden = [prefix hasPrefix:@"."];
    NSArray<NSString *> *names = [NSFileManager.defaultManager contentsOfDirectoryAtPath:folder error:nil] ?: @[];
    NSMutableArray<NSString *> *hits = [NSMutableArray array];
    for (NSString *n in names) {
        if (!hidden && [n hasPrefix:@"."]) continue;
        if (prefix.length && [n rangeOfString:prefix options:NSCaseInsensitiveSearch | NSAnchoredSearch].location == NSNotFound) continue;
        [hits addObject:n];
    }
    [hits sortUsingComparator:^NSComparisonResult(NSString *a, NSString *b) {
        return [a localizedStandardCompare:b];
    }];
    FTPathQuery *exact = [FTPathQuery queryWithText:text];
    NSMutableArray<FTPathQuery *> *out = [NSMutableArray array];
    for (NSString *n in hits) {
        NSString *p = [folder isEqualToString:@"/"] ? [@"/" stringByAppendingString:n] : [folder stringByAppendingPathComponent:n];
        if (exact && [exact.path isEqualToString:p]) continue;
        FTPathQuery *q = [FTPathQuery new];
        q.path = p;
        BOOL isDir = NO;
        [NSFileManager.defaultManager fileExistsAtPath:p isDirectory:&isDir];
        q.kind = isDir ? FTPathQueryFolder : FTPathQueryFile;
        [out addObject:q];
        if (out.count >= limit) break;
    }
    return out;
}
