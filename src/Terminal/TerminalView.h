#import <Cocoa/Cocoa.h>
#import "CanvasView.h"
#import "TSession.h"

// A terminal view: draws its session's screen, sends keys and mouse events to the PTY. Reuse the
// attachment across placements to retain selection and the user's scrollback position. Recognized
// control/function key equivalents precede text bindings; Command shortcuts remain menu actions.
@interface TerminalView : CanvasView

- (instancetype)initWithSession:(TSession *)session;

@property (nonatomic, readonly) TSession *session;
@property (nonatomic) CGFloat fontSize;                 // keeps to the default unless changed
+ (CGFloat)defaultFontSize;
+ (void)setDefaultFontSize:(CGFloat)size;

- (BOOL)hasSelection;
- (NSString *)selectedText;

@end

@interface TerminalView (Commands)
- (void)copy:(id)sender;                    // the selection, or an interrupt (^C) without one
- (void)paste:(id)sender;                   // bracketed paste when the app asked for it
- (void)selectAll:(id)sender;
- (void)clear:(id)sender;                   // ⌘K: screen and scrollback
@end

// Something ⌘-click can open in a line of terminal output: a web address, or a path that exists
// (relative ones against the shell's directory), with an optional ":line" / ":line:col" after it.
@interface FTTerminalLink : NSObject
@property (nonatomic) NSRange range;                    // UTF-16 range in the line's text
@property (nonatomic, nullable) NSURL *url;             // http(s), mailto … — opened by the system
@property (nonatomic, copy, nullable) NSString *path;   // an existing file or folder
@property (nonatomic) NSUInteger line, column;          // 1-based; 0 when not given
@end

@interface TerminalView (Links)
// The shell's current directory: what it reported (OSC 7), else where it started.
@property (nonatomic, readonly) NSString *workingDirectory;
// Links in `text`; paths are kept only when they exist under `directory` (or are absolute).
+ (NSArray<FTTerminalLink *> *)linksInText:(NSString *)text directory:(nullable NSString *)directory;
// ⌘-click on a path: the app opens it (in a tab, at the line). Without a handler it goes to the
// system like a web address.
@property (nonatomic, copy, nullable) void (^onOpenPath)(NSString *path, NSUInteger line, NSUInteger column);
@end

@interface TerminalView (Files)
+ (NSString *)shellQuoted:(NSString *)path;                     // one shell word
+ (nullable NSString *)quotedPathsOn:(NSPasteboard *)pb;        // file URLs → "a 'b c' "; nil without files
@end
