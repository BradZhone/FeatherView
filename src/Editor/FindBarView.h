#import <Cocoa/Cocoa.h>

// [查找____] [替换____] [替换] [全部替换] info
// The main window has one per column, the floating workspace one of its own. The owner is the
// fields' delegate (Return / Esc arrive in control:textView:doCommandBySelector:) and the target of
// the two buttons.
@interface FindBarView : NSView
+ (instancetype)barWithDelegate:(id<NSSearchFieldDelegate>)delegate target:(id)target
                     replaceOne:(SEL)replaceOne replaceAll:(SEL)replaceAll;
@property (nonatomic) NSSearchField *find;
@property (nonatomic) NSTextField *replace, *info;
@property (nonatomic) NSButton *one, *all;
@property (nonatomic) BOOL findOnly;                 // PDF: no replace
@end
