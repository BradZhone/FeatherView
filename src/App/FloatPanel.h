#import <Cocoa/Cocoa.h>
#import "FileTree.h"
#import "FileWatcher.h"
#import "FileKind.h"
@class QuickPicker;

// A floating workspace: a small always-on-top panel with its own file tree, on its own folder,
// independent of the main window's workspace. Shown and hidden with one shortcut, for glancing at
// notes while working in another app.
//
// The panel is a utility window at NSFloatingWindowLevel. It never ends the app: closing it only
// hides it, and it is taken down before the main window's own close goes through, so the app is
// never left running with nothing but this panel.
@interface FloatPanel : NSObject <NSWindowDelegate, NSSplitViewDelegate, NSMenuDelegate>

// The name its position and size are kept under. One panel per name: AppKit writes the setting
// whenever a window carrying it moves, so two panels sharing one overwrite each other's frame.
- (instancetype)initWithFrameName:(NSString *)frameName;
@property (nonatomic, readonly) NSPanel *panel;
@property (nonatomic, readonly) FileTree *tree;
@property (nonatomic, readonly) BOOL visible;

// The folder shown. Persisted; the tree and its watcher follow it. Setting one that isn't in the
// list adds it.
@property (nonatomic, copy) NSString *folder;

// The folders the header's pop-up offers, most recently used first. Persisted.
@property (nonatomic, readonly) NSArray<NSString *> *folders;
- (void)addFolder:(NSString *)path;        // adds and switches to it
- (void)removeFolder:(NSString *)path;     // switches away if it was the current one
- (void)chooseFolder:(id)sender;           // "Add Folder…": an open panel on the panel itself
// Answers the folder picker without a sheet; nil uses the real NSOpenPanel. For tests.
@property (nonatomic, copy) NSString *(^folderChooser)(void);
// Answers the new-file / rename name prompt without a sheet; nil uses the real one. For tests.
@property (nonatomic, copy) NSString *(^namePrompt)(NSString *title, NSString *initial);
// Stands in for moving a file to the Trash, so a test need not touch the real one. For tests.
@property (nonatomic, copy) NSString *(^trashHandler)(NSString *path);
// Answers "save this draft where?" without a panel; nil uses the real NSSavePanel. For tests.
@property (nonatomic, copy) NSString *(^savePathChooser)(NSString *suggestedName);
// A new empty draft tab, like the main window's ⌘N: saved to a real path only on ⌘S.
- (void)newUntitled;

// Files the panel can't show itself (images, PDFs, binaries) go to the main window, as does a file
// the main window already has unsaved edits in — its copy is the current one, not the disk's.
@property (nonatomic, copy) void (^onOpenElsewhere)(NSString *path);
// Asked before showing a file: YES when the main window is holding unsaved edits for it.
@property (nonatomic, copy) BOOL (^hasUnsavedEditsElsewhere)(NSString *path);
// After the panel saves: the main window re-checks the file, so its own copy isn't left stale.
@property (nonatomic, copy) void (^onSaved)(NSString *path);

// The file in the active tab, nil when there is none.
@property (nonatomic, readonly) NSString *openPath;
- (void)openFile:(NSString *)path;         // in a tab that stays; falls back to onOpenElsewhere
// preview YES: a single click in the tree, which opens a preview tab replaced by the next one, as in
// the main window (and following its "Single Click Opens a Preview Tab" setting).
- (void)openFile:(NSString *)path preview:(BOOL)preview;
// focus NO leaves the keyboard where it is (the tree's arrow keys keep moving through files).
- (void)openFile:(NSString *)path preview:(BOOL)preview focus:(BOOL)focus;
- (void)pinTab:(NSInteger)index;           // keep a preview tab open
@property (nonatomic, readonly) NSInteger previewTabIndex;   // -1 when there is none
// Can the panel show this file itself (text, markup, an image or a PDF)? The main window asks before
// offering "Move to Floating Workspace", since anything else would only bounce back to it.
- (BOOL)canShow:(NSString *)path;
// A file or folder was renamed or moved elsewhere (the main window's tree): tabs under `from` follow.
- (void)retargetDocsFrom:(NSString *)from to:(NSString *)to;
// Files dragged or pasted into a folder of the panel's tree (moved, or copied with ⌥ / from Finder).
- (BOOL)dropPaths:(NSArray<NSString *> *)paths into:(NSString *)folder copy:(BOOL)copy;
// Something was moved from the panel's tree: the main window's tabs under `from` follow it.
@property (nonatomic, copy) void (^onMoved)(NSString *from, NSString *to);
// Reopens the tabs that were open when the app last quit, skipping any file no longer there. Called
// once at launch; opens straight from disk and never hands a file to the main window.
- (void)restoreTabs;
@property (nonatomic, readonly) BOOL dirty;              // any tab has unsaved work
- (BOOL)save;                              // ⌘S on the active tab
- (BOOL)saveAll;                           // ⌥⌘S

// Tabs, one per open file, each with its own editor, undo history and link trail.
@property (nonatomic, readonly) NSUInteger tabCount;
@property (nonatomic, readonly) NSArray<NSString *> *openPaths;   // in strip order
- (void)selectTabAtIndex:(NSInteger)index;
- (void)closeTabAtIndex:(NSInteger)index;  // ⌘W; asks if that tab alone is unsaved
- (void)selectNextTab;                     // ⌃⇥ / ⇧⌘]
- (void)selectPreviousTab;

// Auto-save, following the same setting as the main window (off / after a pause / on focus change).
// A file changed on disk behind the panel's back is never overwritten silently.
- (void)flushAutoSave;                     // focus change: write out what is due
@property (nonatomic) NSTimeInterval autoSaveDelay;      // tests; default 1 s
// Save / discard / cancel for an unsaved file in the panel. NO means the reader cancelled and
// whatever was about to happen (quitting, closing the main window) must not.
- (BOOL)confirmUnsavedBeforeClosing;      // real files only; drafts are kept for the next launch
@property (nonatomic, copy) NSModalResponse (^alertHandler)(NSAlert *alert);   // tests

// Source, rendered, or the two side by side. Side by side needs room: in a panel narrower than
// that it shows the rendered view, and goes back to both when widened. Persisted.
@property (nonatomic) MarkupLayout layout;
@property (nonatomic, readonly) MarkupLayout effectiveLayout;     // what the width allows of `layout`
@property (nonatomic, readonly) BOOL canSplit;
@property (nonatomic) BOOL showsPreview;                           // layout is not source-only
- (void)toggleFloatPreview:(id)sender;     // ⇧⌘V inside the panel

// Is this point (screen coordinates) over the main window? A tab let go there moves to it.
@property (nonatomic, copy) BOOL (^isOverMainWindow)(NSPoint screenPoint);
// "Open in Terminal": the main window opens a shell in this folder.
@property (nonatomic, copy) void (^onOpenTerminal)(NSString *directory);
// Copy Path / Copy Relative Path write here; nil is the general pasteboard. For tests.
@property (nonatomic, strong) NSPasteboard *pasteboard;
// The tabs' files against the disk: a clean tab reloads, an unsaved one is told its file changed,
// one renamed or moved by another app follows it. Also run on the panel's own folder watcher.
- (void)checkExternalChanges;

// Links in a rendered preview are followed in the panel, which is a trail to walk back along.
@property (nonatomic, readonly) BOOL canGoBack, canGoForward;
- (void)goBack;
- (void)goForward;

- (void)show;        // brings the panel up and gives it the keyboard
- (void)hide;
- (void)toggle;

// The sidebar can be collapsed to leave the content alone; persisted.
@property (nonatomic) BOOL sidebarVisible;
- (void)toggleFloatSidebar:(id)sender;   // never toggleSidebar:, which NSWindow and NSSplitView own

// The system-wide shortcut that shows and hides the panel, "⇧⌘E" style. It works while another app
// is in front, which a menu shortcut cannot. Persisted; empty leaves none registered.
@property (nonatomic, copy) NSString *shortcut;
@property (nonatomic, readonly) BOOL shortcutRegistered;   // NO when another app already holds it
@property (nonatomic, readonly) NSString *shortcutProblem; // why, for the settings window
+ (NSString *)defaultShortcut;
// Gives the combination back to the system and stops following the setting. For a panel being
// taken out of use: the setting itself is left alone, so another panel can still take it up.
- (void)relinquishShortcut;

// Hide as soon as the panel stops being the key window (off by default: this is a workspace to leave
// open, not a launcher). Persisted.
@property (nonatomic) BOOL hidesWhenInactive;
// A mouse press in another app or another window of this one, as the panel's monitors report it.
// Hides the panel when the setting above is on, whether or not the panel ever got the keyboard.
- (void)clickedElsewhere;

@end

// The menu bar's commands act on the panel while it is the key window: find and replace, go to
// line, zoom, rotation, PDF pages, tabs, the tree's file commands.
@interface FloatPanel (Commands)
@property (nonatomic, readonly) BOOL findBarVisible;
- (void)showFind:(id)sender;
- (void)hideFindBar;
- (void)findNext:(BOOL)backward;
- (void)goToLine:(NSUInteger)line;         // a page in a PDF
- (void)zoomBy:(NSInteger)direction;       // +1, -1, 0 = reset
- (BOOL)reopenClosed;                      // ⇧⌘T; NO when there is nothing to reopen
- (NSMenu *)menuForTabAtIndex:(NSInteger)index;
- (void)quickOpen:(id)sender;              // ⌘P over the panel's folder
- (void)openByPath:(id)sender;             // File → Open by Path…
- (QuickPicker *)quickPicker;             // the picker on show, if any
// A tab handed to the main window: saved if it has to be, opened there, closed here.
- (BOOL)moveTabToMainWindow:(NSInteger)index;
- (BOOL)dragTabOut:(NSInteger)index at:(NSPoint)screenPoint;
@end
