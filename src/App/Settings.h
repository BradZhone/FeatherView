#import <Cocoa/Cocoa.h>

extern NSNotificationName const FTSettingsDidChange;

// Everything the settings window (⌘,) controls, stored in NSUserDefaults. Setters post FTSettingsDidChange.
@interface FTSettings : NSObject
+ (instancetype)shared;
@property (nonatomic) NSInteger appearance;                       // 0 跟随系统, 1 浅色, 2 深色
@property (nonatomic) BOOL showHidden;                            // dot files and Finder-hidden files (default YES)
@property (nonatomic, copy) NSArray<NSString *> *alwaysHidden;    // never shown: .git .DS_Store …
@property (nonatomic, copy) NSArray<NSString *> *searchSkipped;   // folders search / quick open skip: node_modules …
@property (nonatomic) BOOL respectGitignore;                      // content search skips .gitignore'd files (default YES)
@property (nonatomic) NSInteger autoSaveMode;                     // AutoSaveMode
@property (nonatomic) BOOL showsMinimap;
@property (nonatomic) BOOL wordWrap;                              // soft wrap in the editor (default YES)
@property (nonatomic) BOOL showIndentGuides;                      // default YES
@property (nonatomic) BOOL showWhitespace;                        // default NO
@property (nonatomic) BOOL autoCloseBrackets;                     // typing ( [ { and quotes adds the closing one (default YES)
@property (nonatomic) BOOL remoteImages;                          // Markdown preview loads https images (default YES)
// The floating workspace: the folders its header offers, its system-wide shortcut, and whether it
// goes away as soon as it loses the keyboard. The panel reads and writes the same keys.
@property (nonatomic, copy) NSArray<NSString *> *floatFolders;    // most recently used first
@property (nonatomic, copy) NSString *floatShortcut;              // "⇧⌘E"; empty = none registered
@property (nonatomic) BOOL floatHidesWhenInactive;                // default NO: it stays open
// The interface language: "" follows the system's language order, otherwise one of +languages.
// Kept as the app's own AppleLanguages, which macOS reads at launch, so a change shows from the
// next launch on (activeLanguage is what this one shows).
@property (nonatomic, copy) NSString *language;
@property (class, nonatomic, readonly) NSArray<NSString *> *languages;    // en, zh-Hans, zh-Hant, ja …
+ (NSString *)nameOfLanguage:(NSString *)code;                         // in that language: "日本語"
@property (nonatomic, readonly) NSString *systemLanguage;              // what "" picks
@property (nonatomic, readonly) BOOL languageChangedSinceLaunch;       // the window says "next launch"
- (void)resetFileLists;
- (void)apply;                    // pushes the lists to the file walker; call once at launch
+ (NSArray<NSString *> *)listFromString:(NSString *)s;            // "a, b  c" → [a, b, c]
@end
