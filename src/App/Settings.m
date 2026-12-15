#import "Settings.h"
#import "FileWalker.h"

NSNotificationName const FTSettingsDidChange = @"FTSettingsDidChange";

@implementation FTSettings {
    NSString *_launchLanguage;          // what AppKit loaded this launch's text from
}

+ (instancetype)shared {
    static FTSettings *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        s = [FTSettings new];
        [NSUserDefaults.standardUserDefaults registerDefaults:@{
            @"showHidden": @YES, @"respectGitignore": @YES, @"autoSaveMode": @1, @"showMinimap": @YES, @"wordWrap": @YES, @"remoteImages": @YES, @"autoCloseBrackets": @YES, @"showIndentGuides": @YES,
            @"alwaysHidden": FWDefaultAlwaysHidden(), @"searchSkipped": FWDefaultSearchSkipped()}];
        s->_launchLanguage = s.language;
    });
    return s;
}

static NSUserDefaults *ud(void) { return NSUserDefaults.standardUserDefaults; }
- (void)changed { [self apply]; [NSNotificationCenter.defaultCenter postNotificationName:FTSettingsDidChange object:self]; }

- (NSInteger)appearance { return [ud() integerForKey:@"appearance"]; }
- (void)setAppearance:(NSInteger)v { [ud() setInteger:MIN(2, MAX(0, v)) forKey:@"appearance"]; [self changed]; }
- (BOOL)showHidden { return [ud() boolForKey:@"showHidden"]; }
- (void)setShowHidden:(BOOL)v { [ud() setBool:v forKey:@"showHidden"]; [self changed]; }
- (BOOL)respectGitignore { return [ud() boolForKey:@"respectGitignore"]; }
- (void)setRespectGitignore:(BOOL)v { [ud() setBool:v forKey:@"respectGitignore"]; [self changed]; }
- (NSInteger)autoSaveMode { return [ud() integerForKey:@"autoSaveMode"]; }
- (void)setAutoSaveMode:(NSInteger)v { [ud() setInteger:v forKey:@"autoSaveMode"]; [self changed]; }
- (BOOL)showsMinimap { return [ud() boolForKey:@"showMinimap"]; }
- (void)setShowsMinimap:(BOOL)v { [ud() setBool:v forKey:@"showMinimap"]; [self changed]; }
- (BOOL)wordWrap { return [ud() boolForKey:@"wordWrap"]; }
- (void)setWordWrap:(BOOL)v { [ud() setBool:v forKey:@"wordWrap"]; [self changed]; }
- (BOOL)showIndentGuides { return [ud() boolForKey:@"showIndentGuides"]; }
- (void)setShowIndentGuides:(BOOL)v { [ud() setBool:v forKey:@"showIndentGuides"]; [self changed]; }
- (BOOL)showWhitespace { return [ud() boolForKey:@"showWhitespace"]; }
- (void)setShowWhitespace:(BOOL)v { [ud() setBool:v forKey:@"showWhitespace"]; [self changed]; }
- (BOOL)autoCloseBrackets { return [ud() boolForKey:@"autoCloseBrackets"]; }
- (void)setAutoCloseBrackets:(BOOL)v { [ud() setBool:v forKey:@"autoCloseBrackets"]; [self changed]; }
- (BOOL)remoteImages { return [ud() boolForKey:@"remoteImages"]; }
- (void)setRemoteImages:(BOOL)v { [ud() setBool:v forKey:@"remoteImages"]; [self changed]; }

static NSArray *strings(id v) {
    NSMutableArray *out = [NSMutableArray array];
    if ([v isKindOfClass:NSArray.class]) for (id x in v) if ([x isKindOfClass:NSString.class] && [x length]) [out addObject:x];
    return out;
}
- (NSArray<NSString *> *)alwaysHidden { return strings([ud() objectForKey:@"alwaysHidden"]); }
- (void)setAlwaysHidden:(NSArray<NSString *> *)a { [ud() setObject:strings(a) forKey:@"alwaysHidden"]; [self changed]; }
- (NSArray<NSString *> *)searchSkipped { return strings([ud() objectForKey:@"searchSkipped"]); }
- (void)setSearchSkipped:(NSArray<NSString *> *)a { [ud() setObject:strings(a) forKey:@"searchSkipped"]; [self changed]; }

// The floating workspace's own keys, the same ones the panel reads and writes.
- (NSArray<NSString *> *)floatFolders { return strings([ud() objectForKey:@"floatFolders"]); }
- (void)setFloatFolders:(NSArray<NSString *> *)a { [ud() setObject:strings(a) forKey:@"floatFolders"]; [self changed]; }
- (NSString *)floatShortcut {
    NSString *s = [ud() objectForKey:@"floatShortcut"];
    return s ? s : @"⇧⌘E";        // "" is the reader turning it off, which is not the same as unset
}
- (void)setFloatShortcut:(NSString *)s { [ud() setObject:s ?: @"" forKey:@"floatShortcut"]; [self changed]; }
- (BOOL)floatHidesWhenInactive { return [ud() boolForKey:@"floatHidesWhenInactive"]; }
- (void)setFloatHidesWhenInactive:(BOOL)v { [ud() setBool:v forKey:@"floatHidesWhenInactive"]; [self changed]; }

+ (NSArray<NSString *> *)languages {
    return @[@"en", @"zh-Hans", @"zh-Hant", @"ja", @"ko", @"de", @"fr", @"es", @"pt-BR", @"ru", @"it"];
}

// Each in its own language, so whoever can't read the current one still finds theirs.
+ (NSString *)nameOfLanguage:(NSString *)code {
    NSDictionary *names = @{@"en": @"English", @"zh-Hans": @"简体中文", @"zh-Hant": @"繁體中文",   // l10n: data
                            @"ja": @"日本語", @"ko": @"한국어", @"de": @"Deutsch", @"fr": @"Français",   // l10n: data
                            @"es": @"Español", @"pt-BR": @"Português (Brasil)", @"ru": @"Русский", @"it": @"Italiano"};
    return names[code] ?: code;
}

// The app's own AppleLanguages when it has a bundle (System Settings → Language & Region →
// Applications writes the same value, so a choice made there is shown here too); the copy kept
// under interfaceLanguage otherwise, for the test programs, which have no domain of their own.
- (NSString *)language {
    NSString *bid = NSBundle.mainBundle.bundleIdentifier;
    id mine = bid ? [ud() persistentDomainForName:bid][@"AppleLanguages"] : nil;
    NSString *l = bid ? ([mine isKindOfClass:NSArray.class] ? [mine firstObject] : nil) : [ud() stringForKey:@"interfaceLanguage"];
    if (![l isKindOfClass:NSString.class]) return @"";
    return [NSBundle preferredLocalizationsFromArray:FTSettings.languages forPreferences:@[l]].firstObject ?: @"";
}

- (void)setLanguage:(NSString *)l {
    if ([FTSettings.languages containsObject:l]) {
        [ud() setObject:l forKey:@"interfaceLanguage"];
        [ud() setObject:@[l] forKey:@"AppleLanguages"];        // the app's own domain, not the system's
    } else {
        [ud() removeObjectForKey:@"interfaceLanguage"];
        [ud() removeObjectForKey:@"AppleLanguages"];
    }
    [self changed];
}

- (BOOL)languageChangedSinceLaunch { return ![self.language isEqualToString:_launchLanguage ?: @""]; }

// From the system's own language order: this app's AppleLanguages may already say otherwise.
- (NSString *)systemLanguage {
    NSArray *order = [ud() persistentDomainForName:NSGlobalDomain][@"AppleLanguages"];
    if (![order isKindOfClass:NSArray.class] || !order.count) order = NSLocale.preferredLanguages;
    return [NSBundle preferredLocalizationsFromArray:FTSettings.languages forPreferences:order].firstObject ?: @"en";
}

- (void)resetFileLists {
    [ud() removeObjectForKey:@"alwaysHidden"];
    [ud() removeObjectForKey:@"searchSkipped"];
    [ud() removeObjectForKey:@"showHidden"];
    [ud() removeObjectForKey:@"respectGitignore"];
    [self changed];
}

- (void)apply {
    FWSetAlwaysHidden(self.alwaysHidden);
    FWSetSearchSkipped(self.searchSkipped);
}

+ (NSArray<NSString *> *)listFromString:(NSString *)s {
    NSMutableOrderedSet *out = [NSMutableOrderedSet orderedSet];
    NSCharacterSet *sep = [NSCharacterSet characterSetWithCharactersInString:@", \t\n，、"];
    for (NSString *p in [s componentsSeparatedByCharactersInSet:sep]) {
        NSString *t = [p stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"/"]];
        if (t.length) [out addObject:t];
    }
    return out.array;
}

@end
