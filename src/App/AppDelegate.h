#import <Cocoa/Cocoa.h>
#import "FileTree.h"
#import "ContentController.h"
#import "SearchPanel.h"
#import "QuickPicker.h"
#import "WelcomeView.h"
#import "FileWatcher.h"
#import "FloatPanel.h"
#import "HotKey.h"

@interface AppDelegate : NSObject <NSApplicationDelegate, NSWindowDelegate, NSSplitViewDelegate, NSMenuDelegate, NSMenuItemValidation> {
@public
    NSWindow *_win;
    NSSplitView *_split;
    NSView *_sidebar, *_treeHeader;
    NSButton *_sidebarButton;
    CGFloat _sidebarWidth;
    BOOL _sidebarWasVisibleBeforeFullScreen;
    NSPopUpButton *_rootPopup;          // sidebar header: current workspace, click to switch
    NSSegmentedControl *_tabs;
    NSScrollView *_treeScroll;
    FileOutlineView *_outline;
    FileTree *_tree;
    SearchPanel *_search;
    ContentController *_content;
    WelcomeView *_welcome;
    QuickPicker *_picker;
    NSMenu *_recentMenu;
    BOOL _sessionSaved, _launched;
    NSMutableArray<NSString *> *_pendingFiles;          // opened from Finder before launch finished
    id _defaultAppsPanel;
    NSString *(^_trashHandler)(NSString *path);         // tests: instead of the real Trash; returns an error
    NSPasteboard *_pasteboard;                          // tests: instead of the general pasteboard
    FileWatcher *_watcher;                              // the workspace folder
    __weak NSWindow *_keyWindowOverride;                // tests: stands in for NSApp.keyWindow
    FloatPanel *_float;                                 // the floating workspace, built on first use
    BOOL _relaunchOnQuit;                               // Settings → Language → Reopen Now
    FTHotKey *_floatHotKey;                             // its shortcut until then (see -armFloatShortcut)
}
// The floating workspace panel; built the first time it is asked for.
- (FloatPanel *)floatPanel;
// Registers the panel's system-wide shortcut without building the panel (a window, a file tree and
// any restored tabs). Called at launch; pressing the shortcut builds the panel and hands it over.
- (void)armFloatShortcut;
// The shortcut's state for the menu and Settings, from the panel once it exists.
@property (nonatomic, readonly) BOOL floatShortcutRegistered;
@property (nonatomic, readonly) NSString *floatShortcutProblem;
- (void)toggleFloatPanel:(id)sender;
- (void)openRoot:(NSString *)root;
- (BOOL)switchToRoot:(NSString *)root;     // asks about unsaved tabs first
- (void)openFile:(NSString *)path;         // pinned tab + reveal in tree
- (void)updateTitle;
- (void)refreshWorkspaceUI;                // header popup + welcome page
- (void)saveSession;
- (void)mainWindowWillReappear;
- (BOOL)openDroppedURLs:(NSArray<NSURL *> *)urls;       // files and folders dragged onto the window
- (void)fileSystemChanged;                 // the workspace watcher fired           // after the window was closed: its session comes back, ⌘Q asks again
- (void)showSidebarTab:(NSInteger)tab;     // 0 files, 1 search; also reveals a hidden sidebar
- (void)revealInFileTree:(NSString *)path; // Files tab, select the path, focus the tree
- (void)setSidebarVisible:(BOOL)visible;
- (void)toggleFileSidebar:(id)sender;     // not toggleSidebar:, which AppKit already owns
@end

// The Selection menu: its shortcuts (⌥↑, ⌘D, ⌘[ …) only apply while a text editor has the focus, so a
// disabled item doesn't swallow them in other views (tables, text fields, the spreadsheet grid).
@interface FTEditorMenu : NSMenu
@property (class, nonatomic, weak) NSResponder *focusOverride;     // tests: stands in for the key window's first responder
@end

@interface AppDelegate (Menu)
- (void)buildMenu;
- (void)togglePreviewFullScreen:(id)sender;            // ⌃⌘F: immersive rendered preview
- (void)goBackAction:(id)sender;                       // ⌃⌘← / ⌃⌘→ through in-place link jumps
- (void)goForwardAction:(id)sender;
+ (void)applyAppearance:(NSInteger)mode;   // 0 system, 1 light, 2 dark
- (NSMenu *)treeContextMenu;
- (NSString *)targetPathFrom:(id)sender;               // first of targetPathsFrom:
- (NSArray<NSString *> *)targetPathsFrom:(id)sender;   // context-menu paths, else the tree selection, else the open file
- (void)copyItemPath:(id)sender;
- (void)copyItemRelativePath:(id)sender;
- (NSArray<NSString *> *)relativePaths:(NSArray<NSString *> *)paths;   // to the workspace root; others dropped
- (void)rebuildRootPopupMenu:(NSMenu *)menu;
- (NSWindow *)windowForClose;                          // the key window when it isn't the main one
// YES when this command belongs to the main window and the floating panel is the one in front, so
// it must not be carried out somewhere the reader isn't looking.
- (BOOL)floatPanelHasNoAnswerFor:(SEL)action;
- (BOOL)commandIsMainWindowOnly:(SEL)action;           // the policy, without the frontmost gate
@end

@interface AppDelegate (Workspace)
- (NSArray<NSString *> *)recentRoots;
- (void)noteRecentRoot:(NSString *)root;
- (void)removeRecentRoot:(NSString *)root;    // one entry; its saved session stays
- (NSArray<NSString *> *)trashablePaths:(NSArray<NSString *> *)paths;
- (void)trashItem:(id)sender;              // every target; one sheet for all errors
- (void)duplicateItem:(id)sender;          // "name copy" beside each target
- (BOOL)dropPaths:(NSArray<NSString *> *)paths into:(NSString *)folder copy:(BOOL)copy;   // tree drag / ⌘V
@end
