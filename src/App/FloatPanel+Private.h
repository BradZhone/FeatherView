#import "FloatPanel.h"
#import "FileTree.h"

// Shared between FloatPanel.m (the panel, its tabs and files) and FloatPanel+Commands.m (the menu
// bar's commands while the panel is the key window).

@class TextEditorView, MarkupContainer, TabBarView, FindBarView, FTHotKey, FloatSplitView, QuickPicker;

// Esc and ⌘B have to work while the tree has the keyboard, so the panel takes them before the
// responder chain: an NSOutlineView swallows Esc, and nothing in the panel is in a menu yet.
@interface FloatPanelWindow : NSPanel
@property (nonatomic, copy) void (^onEscape)(void);
@property (nonatomic, copy) void (^onToggleSidebar)(void);
@property (nonatomic, copy) void (^onSave)(void);
@property (nonatomic, copy) void (^onTogglePreview)(void);
@property (nonatomic, copy) void (^onBack)(void);
@property (nonatomic, copy) void (^onForward)(void);
@property (nonatomic, copy) void (^onCloseTab)(void);
@property (nonatomic, copy) void (^onSaveAll)(void);
@property (nonatomic, copy) void (^onNextTab)(void);
@property (nonatomic, copy) void (^onPreviousTab)(void);
@property (nonatomic, copy) void (^onNewFile)(void);
@property (nonatomic, copy) void (^onNewFolder)(void);
@end


// One open file in the panel: its editor, the container rendering it, and the trail of links
// followed from it. Each tab keeps its own, so switching tabs doesn't reload or lose a position.
@interface FloatDoc : NSObject
@property (nonatomic, strong) TextEditorView *editor;
@property (nonatomic, strong) MarkupContainer *markup;
@property (nonatomic, copy) NSString *path;
@property (nonatomic, strong) NSMutableArray<NSString *> *back, *forward;
@property (nonatomic) NSTimeInterval lastEditAt;        // for the auto-save delay
@property (nonatomic) NSUInteger savedEditCount;        // what was last written out
@property (nonatomic, strong) NSDate *diskStamp;        // the file's time when last read or written
@property (nonatomic) NSUInteger lastSeenEditCount;    // to tell a text change from a caret move
@property (nonatomic) BOOL renderStale;                // edited since the rendered view last drew
// An image, PDF or binary property list has no editor: it shows a read-only view instead.
@property (nonatomic, strong) NSView *mediaView;
@property (nonatomic, copy) NSString *mediaInfo;       // what the media view puts in the status bar
// A ⌘N draft: path is a backup file, title is "Untitled-N", and ⌘S asks where to put it for real.
@property (nonatomic) BOOL untitled;
@property (nonatomic, copy) NSString *title;
// The file by identity, so a rename or move by another app is followed rather than read as deleted.
@property (nonatomic, strong) NSURL *fileRef;
@property (nonatomic) BOOL changedOnDisk;              // changed behind an unsaved tab; said once
@property (nonatomic) NSUInteger restoreLine;          // caret line to put back when first shown (1-based)
// A tab opened by a single click: the next single click replaces it, as in the main window. It is
// kept (pinned) by a double click, by editing it, or by Keep Open.
@property (nonatomic) BOOL preview;
@end

BOOL FloatDocDirty(FloatDoc *d);

@interface FloatPanel () <NSSearchFieldDelegate> {
    FloatPanelWindow *_panel;
    FloatSplitView *_split;
    NSView *_sidebar, *_content;
    NSTextField *_placeholder;
    NSScrollView *_treeScroll;
    FileOutlineView *_outline;
    NSMenu *_treeMenu;
    NSButton *_sidebarButton;
    NSPopUpButton *_folderPopup;
    NSButton *_chooseButton;
    FileTree *_tree;
    FileWatcher *_watcher;
    CGFloat _treeWidth;
    NSRunningApplication *_cameFrom;         // whoever was in front when the panel was shown
    FTHotKey *_hotKey;
    NSTextField *_status;
    NSSegmentedControl *_modeSwitch, *_historyControl;
    FindBarView *_findBar;
    // The open files and which one is on show.
    NSMutableArray<FloatDoc *> *_docs;
    FloatDoc *_active;
    TabBarView *_tabBar;
    NSMutableArray<NSString *> *_closed;     // recently closed files, for ⇧⌘T
    NSTimer *_autoSaveTimer;
    BOOL _shortcutRelinquished;
    NSString *_frameName;
    BOOL _restoring;      // reopening last session's tabs: open from disk, never bounce elsewhere
    NSInteger _modalDepth; // a runModal alert / save panel of ours is up: don't let hide-on-blur take it down
    NSTimeInterval _shownAt;   // uptime of the last show, so the show's own focus moves don't count as blur
    QuickPicker *_picker;
    id _clickMonitor, _localClickMonitor;   // mouse presses elsewhere while the panel is up, for hide-on-blur
}
- (void)activateDoc:(FloatDoc *)d;
- (void)docChanged:(FloatDoc *)d;
- (void)reloadTabs;
- (void)applyMode;
- (void)layoutContent;
- (void)flash:(NSString *)message;           // a warning, back to the file's status after a while
- (void)note:(NSString *)message;            // the same, for news that isn't a problem
- (BOOL)canShowInPanel:(NSString *)path;
- (NSArray<NSString *> *)treeTargets:(id)sender;
- (NSString *)treeTarget:(id)sender;
- (BOOL)saveDoc:(FloatDoc *)d announce:(BOOL)announce;
- (BOOL)saveUntitledDoc:(FloatDoc *)d;
- (BOOL)confirmUnsavedDoc:(FloatDoc *)doc;
- (BOOL)closeDoc:(FloatDoc *)d ask:(BOOL)ask;
- (void)floatNewFile:(id)sender;
- (void)floatNewFolder:(id)sender;
- (void)floatRevealItem:(id)sender;
- (void)floatCopyItemPath:(id)sender;
- (NSArray<NSString *> *)trashableTreeTargets:(NSArray<NSString *> *)paths;
- (void)retargetDocsFrom:(NSString *)from to:(NSString *)to;
@end

@interface FloatPanel (CommandsPrivate)
- (NSInteger)validateCommand:(NSMenuItem *)mi;   // 1 / 0, or -1 when it isn't one of the commands
- (void)syncFindBar;
- (NSView *)focusViewOfActive;
- (void)closeTab:(id)sender;
- (void)zoomDefaultsChanged:(NSNotification *)n;
@end
