#import <Cocoa/Cocoa.h>

@interface PickerItem : NSObject
@property (nonatomic, copy) NSString *title, *subtitle;
@property (nonatomic, strong) id payload;
+ (instancetype)title:(NSString *)t subtitle:(NSString *)s payload:(id)p;
@end

// Floating search-and-pick panel attached to a window.
// onQuery fires on every keystroke; the owner answers with -setItems: (any thread → main).
@interface QuickPicker : NSObject <NSTextFieldDelegate, NSTableViewDataSource, NSTableViewDelegate>
@property (nonatomic, copy) void (^onQuery)(NSString *query);
@property (nonatomic, copy) void (^onPick)(PickerItem *item);
@property (nonatomic, copy) void (^onDismiss)(void);
@property (nonatomic, copy) BOOL (^onDelete)(PickerItem *item);   // ⌘⌫ on the selected row; YES = drop it from the list
@property (nonatomic, copy) NSString *footnote;                    // hint shown in the status line when nothing else is
@property (nonatomic, copy) NSString *placeholder;
@property (nonatomic, readonly) NSString *query;
@property (nonatomic, readonly) NSArray<PickerItem *> *items;   // what is listed now
- (void)setQueryText:(NSString *)text;   // as if typed: fills the field and runs onQuery. For tests.
- (void)showInWindow:(NSWindow *)parent;
- (void)setItems:(NSArray<PickerItem *> *)items;
- (void)setStatus:(NSString *)status;
- (void)dismiss;
- (BOOL)deleteSelected;
@end
