#import "AppDelegate.h"
#import "Localization.h"
#import "TextEditorView.h"
#import "TSession.h"
#import "WorkspaceSearch.h"
#import "FileOps.h"
#import "MarkupView.h"
#import "MarkdownRender.h"
#import "Settings.h"
#import "DataPreviews.h"
#import "BinaryPreviews.h"
#import "OfficeViews.h"

static const CGFloat kSidebarW = 260;

@interface SidebarView : NSView
@end
@implementation SidebarView
- (instancetype)initWithFrame:(NSRect)f {
    if ((self = [super initWithFrame:f])) self.wantsLayer = YES;
    return self;
}
- (BOOL)isFlipped { return YES; }
// A plain fill, as the layer's colour rather than drawn: a view that draws keeps a bitmap of its
// whole size (several MB for a column on a Retina display); a layer colour costs nothing.
- (BOOL)wantsUpdateLayer { return YES; }
- (void)updateLayer { self.layer.backgroundColor = NSColor.windowBackgroundColor.CGColor; }
@end

@interface SidebarSplitView : NSSplitView
@end

@implementation SidebarSplitView
- (void)drawDividerInRect:(NSRect)rect {
    NSView *sidebar = self.subviews.firstObject;
    BOOL hidden = sidebar.hidden;
    [NSColor.windowBackgroundColor setFill];
    NSRectFill(rect);
    if (!hidden) {
        [NSColor.separatorColor setFill];
        NSRect line = NSMakeRect(NSMidX(rect), NSMinY(rect), 1, rect.size.height);
        NSRectFill(line);
    }
}
@end

@implementation AppDelegate

- (void)applicationWillFinishLaunching:(NSNotification *)n {
    _pendingFiles = _pendingFiles ?: [NSMutableArray array];
    [TSession sweepOrphanedShells];                  // shells left by an instance that exited earlier
    [FTSettings.shared apply];
    [AppDelegate applyAppearance:FTSettings.shared.appearance];          // before the window draws
    [self buildMenu];
    [self buildWindow];
}

// Backups no saved session refers to (a crash before the session was written, a session that was lost).
- (NSArray<NSString *> *)orphanUntitledBackups {
    NSString *dir = _content.untitledDirectory;
    NSSet *keep = [ContentController untitledBackupsInSessions:[NSUserDefaults.standardUserDefaults dictionaryForKey:@"sessions"]];
    NSSet *open = [NSSet setWithArray:_content.openPaths];
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *name in [[NSFileManager.defaultManager contentsOfDirectoryAtPath:dir error:nil] sortedArrayUsingSelector:@selector(compare:)]) {
        NSString *p = [dir stringByAppendingPathComponent:name];
        if (![keep containsObject:p] && ![open containsObject:p]) [out addObject:p];
    }
    return out;
}

- (void)applicationDidFinishLaunching:(NSNotification *)n {
    NSArray *args = NSProcessInfo.processInfo.arguments;
    NSString *root = nil;
    for (NSUInteger i = 1; i < args.count; i++) {      // FeatherView [folder] [--open file]...
        NSString *a = args[i];
        if ([a isEqualToString:@"--open"] && i + 1 < args.count) { [_pendingFiles addObject:[args[++i] stringByStandardizingPath]]; continue; }
        if ([a hasPrefix:@"-psn_"]) continue;
        if ([a hasPrefix:@"-"]) { i++; continue; }     // -NSFoo YES style defaults
        root = a;
    }
    _launched = YES;
    if (!_tree.rootPath) {                               // a folder dropped on the icon may already have set it
        BOOL isDir = NO;
        if (!root) root = [NSUserDefaults.standardUserDefaults stringForKey:@"lastRoot"];
        if (!root || ![NSFileManager.defaultManager fileExistsAtPath:root isDirectory:&isDir] || !isDir)
            root = _pendingFiles.count ? _pendingFiles.firstObject.stringByDeletingLastPathComponent : NSHomeDirectory();
        [self openRoot:root.stringByStandardizingPath];
    }
    [_content adoptUntitledBackups:self.orphanUntitledBackups];
    // The floating workspace's shortcut is system-wide and has to answer straight away, from
    // whatever app is in front — but the panel itself (its window, file tree, watcher and restored
    // tabs) is built only when it is first asked for, so a session that never opens it pays nothing.
    [self armFloatShortcut];
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{ [ArchivePreview removeStaleExtractions]; [DocumentPreview removeStaleRenderings]; });
    [self openPendingFiles];
    // FEATHERVIEW_BACKGROUND (scripts/bench.sh): the window is shown, composited and measured like
    // any other, but the app is not activated, so a benchmark never takes the keyboard from the user.
    NSDictionary *env = NSProcessInfo.processInfo.environment;
    if (env[@"FEATHERVIEW_BACKGROUND"]) {
        // FEATHERVIEW_WINDOW_FRAME="x y w h" picks the display; a saved frame isn't restored onto a
        // secondary display for an app that never activates.
        NSRect at = NSRectFromString(env[@"FEATHERVIEW_WINDOW_FRAME"] ?: @"");
        if (at.size.width > 0 && at.size.height > 0) [_win setFrame:at display:NO];
        [_win orderFrontRegardless];
        return;
    }
    [_win makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

// Finder (double-click, "Open With", drag onto the icon). Files open as tabs in the current workspace,
// like an editor's default handler should; the workspace only changes when a folder is opened.
// Before launch finishes they are queued, so the last session is restored first.
- (void)application:(NSApplication *)app openURLs:(NSArray<NSURL *> *)urls {
    if (!_pendingFiles) _pendingFiles = [NSMutableArray array];
    NSString *folder = nil;
    for (NSURL *u in urls) {
        NSString *p = u.path.stringByStandardizingPath;
        BOOL dir = NO;
        if (![NSFileManager.defaultManager fileExistsAtPath:p isDirectory:&dir]) continue;
        if (dir) folder = folder ?: p;
        else [_pendingFiles addObject:p];
    }
    if (folder) [self switchToRoot:folder];
    if (_launched) { [self mainWindowWillReappear]; [self openPendingFiles]; [_win makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; }
}

// The main window was closed while another window (Settings) kept the app running: the Dock icon brings it back.
- (BOOL)applicationShouldHandleReopen:(NSApplication *)app hasVisibleWindows:(BOOL)visible {
    if (!_win.isVisible) { [self mainWindowWillReappear]; [_win makeKeyAndOrderFront:nil]; }
    return NO;
}

- (void)openPendingFiles {
    NSArray *files = [_pendingFiles copy];
    [_pendingFiles removeAllObjects];
    for (NSString *p in files) [self openFile:p];
}

// Built on first use: someone who never opens it pays nothing, and no second file tree or watcher
// exists until then.
- (void)armFloatShortcut {
    if (_float) return;                            // the panel keeps its own from then on
    if (!_floatHotKey) {
        __weak typeof(self) weakSelf = self;
        _floatHotKey = [[FTHotKey alloc] initWithHandler:^{ [weakSelf toggleFloatPanel:nil]; }];
    }
    _floatHotKey.shortcut = FTSettings.shared.floatShortcut;
}

- (BOOL)floatShortcutRegistered { return _float ? _float.shortcutRegistered : _floatHotKey.registered; }
- (NSString *)floatShortcutProblem { return _float ? _float.shortcutProblem : _floatHotKey.problem; }

- (FloatPanel *)floatPanel {
    if (_float) return _float;
    // Give the combination back before the panel registers it: macOS holds one registration per
    // combination, and the panel's own then follows the setting.
    _floatHotKey.shortcut = @"";
    _floatHotKey = nil;
    _float = [FloatPanel new];
    __weak typeof(self) weakSelf = self;
    // What the panel can't show itself — an image, a PDF, a file the main window is already
    // holding unsaved edits in — goes to the main window, which has every viewer and that copy.
    _float.onOpenElsewhere = ^(NSString *path) {
        AppDelegate *me = weakSelf;
        if (!me) return;
        if (!me->_win.isVisible) { [me mainWindowWillReappear]; [me->_win makeKeyAndOrderFront:nil]; }
        [NSApp activateIgnoringOtherApps:YES];
        [me openFile:path];
    };
    _float.hasUnsavedEditsElsewhere = ^BOOL(NSString *path) {
        AppDelegate *me = weakSelf;
        return me ? [me->_content hasUnsavedEditsForPath:path] : NO;
    };
    // The main window keeps each file's modification time so it never overwrites a file changed
    // behind its back. A save in the panel is such a change, so it is told to look again.
    _float.onSaved = ^(NSString *path) {
        AppDelegate *me = weakSelf;
        [me->_content checkExternalChanges];
    };
    // The other way: a panel tab let go over the main window, and the panel's "Open in Terminal",
    // which opens a shell in the main window's terminal panel.
    _float.isOverMainWindow = ^BOOL(NSPoint screen) {
        AppDelegate *me = weakSelf;
        return me && me->_win.isVisible && NSPointInRect(screen, me->_win.frame);
    };
    _float.onOpenTerminal = ^(NSString *dir) {
        AppDelegate *me = weakSelf;
        if (!me) return;
        if (!me->_win.isVisible) { [me mainWindowWillReappear]; [me->_win makeKeyAndOrderFront:nil]; }
        [NSApp activateIgnoringOtherApps:YES];
        [me->_win makeKeyAndOrderFront:nil];
        [me->_content openTerminalAt:dir asTab:NO];
    };
    _float.onMoved = ^(NSString *from, NSString *to) {
        AppDelegate *me = weakSelf;
        if (!me) return;
        [me->_content pathMoved:from to:to];
        [me->_tree reload];
        [me->_search fileSystemChanged];
        [me updateTitle];
    };
    // Its tabs from the last session, now that its callbacks are in place. Done here rather than in
    // the panel's own init so a restored file the panel can't show still has somewhere to go.
    [_float restoreTabs];
    return _float;
}

- (void)toggleFloatPanel:(id)sender { [self.floatPanel toggle]; }

- (void)applicationDidBecomeActive:(NSNotification *)n {
    if (!_tree.rootPath) return;
    [_tree refreshInBackground];
    [_content checkExternalChanges];
}

- (void)fileSystemChanged {
    [_tree refreshInBackground];
    [_search fileSystemChanged];
    [_content checkExternalChanges];
}

// Dropping onto the window: a folder becomes the workspace, files open as tabs.
- (BOOL)openDroppedURLs:(NSArray<NSURL *> *)urls {
    NSString *folder = nil;
    NSMutableArray *files = [NSMutableArray array];
    for (NSURL *u in urls) {
        if (!u.isFileURL) continue;
        BOOL dir = NO;
        if (![NSFileManager.defaultManager fileExistsAtPath:u.path isDirectory:&dir]) continue;
        if (dir) folder = folder ?: u.path.stringByStandardizingPath;
        else [files addObject:u.path.stringByStandardizingPath];
    }
    if (!folder && !files.count) return NO;
    if (folder && ![self switchToRoot:folder]) return NO;
    for (NSString *f in files) [self openFile:f];
    return YES;
}

- (NSArray<NSURL *> *)draggedURLs:(id<NSDraggingInfo>)info {
    return [info.draggingPasteboard readObjectsForClasses:@[NSURL.class] options:@{NSPasteboardURLReadingFileURLsOnlyKey: @YES}] ?: @[];
}
- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)info { return [self draggedURLs:info].count ? NSDragOperationCopy : NSDragOperationNone; }
- (NSDragOperation)draggingUpdated:(id<NSDraggingInfo>)info { return [self draggingEntered:info]; }
- (BOOL)performDragOperation:(id<NSDraggingInfo>)info { return [self openDroppedURLs:[self draggedURLs:info]]; }
- (void)applicationWillResignActive:(NSNotification *)n {
    [_content flushAutoSave];          // switching to another app counts as a focus change
    [_float flushAutoSave];            // the panel's tabs are editors too
    [self saveSession];
    [self updateTitle];
}
- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)app { return YES; }

- (void)finishTerminalShutdown:(NSApplication *)app {
    if ([TSession shutdownAllSessionsWithTimeout:0.1]) {
        [app replyToApplicationShouldTerminate:YES];
        return;
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 100 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        [self finishTerminalShutdown:app];
    });
}

// Settings → Language → Reopen Now: an ordinary quit (unsaved files are asked about, and cancelling
// keeps the app open as before), then the same bundle is opened again once this process is gone.
- (void)relaunchApp:(id)sender {
    _relaunchOnQuit = YES;
    [NSApp terminate:sender];
}

- (void)applicationWillTerminate:(NSNotification *)n {
    if (!_relaunchOnQuit) return;
    NSTask *t = [NSTask new];
    t.executableURL = [NSURL fileURLWithPath:@"/bin/sh"];
    // The pid and path go in as arguments, never into the script text.
    t.arguments = @[@"-c", @"while kill -0 \"$1\" 2>/dev/null; do sleep 0.1; done; exec /usr/bin/open \"$2\"", @"relaunch",
                    @(NSProcessInfo.processInfo.processIdentifier).stringValue, NSBundle.mainBundle.bundlePath];
    [t launchAndReturnError:nil];
}

- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)app {
    // The panel's own file is asked about too: it is a separate editor, and ⌘Q would otherwise
    // drop its changes without a word. Only when it exists — nil answers NO and would cancel.
    if (_float && ![_float confirmUnsavedBeforeClosing]) { _relaunchOnQuit = NO; return NSTerminateCancel; }
    if (!_sessionSaved) {
        if (![_content confirmCloseAll]) { _relaunchOnQuit = NO; return NSTerminateCancel; }
        [self saveSession];
    }
    if ([TSession shutdownAllSessionsWithTimeout:3.0]) return NSTerminateNow;
    // Keep the application alive until its shells are reaped and pending output is drained.
    dispatch_async(dispatch_get_main_queue(), ^{ [self finishTerminalShutdown:app]; });
    return NSTerminateLater;
}

- (BOOL)windowShouldClose:(NSWindow *)w {
    if (w != _win) return YES;                 // the floating panel answers for itself
    // Asked only when the panel exists: a message to nil answers NO, which would have refused
    // every close in a session that never opened one.
    if (_float && ![_float confirmUnsavedBeforeClosing]) return NO;
    if (![_content confirmCloseAll]) return NO;
    [self saveSession];
    _sessionSaved = YES;
    [_content shutdownTerminals];
    [_content closeAllWithoutAsking];
    // The panel goes down with the window. Left up it would keep the app alive with nothing but a
    // floating workspace on screen, which has no menu bar of its own to get back from.
    [_float hide];
    return YES;
}

- (void)mainWindowWillReappear {
    if (!_sessionSaved) return;
    _sessionSaved = NO;                                  // from now on ⌘Q asks about unsaved changes again
    NSDictionary *s = _tree.rootPath ? [NSUserDefaults.standardUserDefaults dictionaryForKey:@"sessions"][_tree.rootPath] : nil;
    if (s && !_content.tabCount) [_content restoreSession:s];
    [self updateTitle];
}

- (void)saveSession {
    NSString *root = _tree.rootPath;
    if (!root || _sessionSaved) return;
    [_content backupUntitled];
    NSUserDefaults *ud = NSUserDefaults.standardUserDefaults;
    NSMutableDictionary *all = [[ud dictionaryForKey:@"sessions"] mutableCopy] ?: [NSMutableDictionary dictionary];
    all[root] = _content.sessionState;
    NSArray *keep = [ud stringArrayForKey:@"recentRoots"] ?: @[];      // as stored: an unmounted disk's folders count
    for (NSString *k in all.allKeys) {
        if ([keep containsObject:k] || [k isEqualToString:root]) continue;
        // a workspace taken off the recent list keeps its session while it holds untitled documents
        if ([ContentController untitledBackupsInSessions:@{k: all[k]}].count) continue;
        [all removeObjectForKey:k];
    }
    [ud setObject:all forKey:@"sessions"];
}

- (void)openRoot:(NSString *)root {
    [self saveSession];
    [_content closeAllWithoutAsking];
    _tree.rootPath = root;
    [_watcher stop];
    __weak AppDelegate *weakSelf = self;
    _watcher = [[FileWatcher alloc] initWithRoot:root onChange:^{ [weakSelf fileSystemChanged]; }];
    _search.root = root;
    _content.workspaceRoot = root;
    [NSUserDefaults.standardUserDefaults setObject:root forKey:@"lastRoot"];
    [self noteRecentRoot:root];
    NSDictionary *s = [NSUserDefaults.standardUserDefaults dictionaryForKey:@"sessions"][root];
    if (s) [_content restoreSession:s];
    [self refreshWorkspaceUI];
    [self updateTitle];
}

- (BOOL)switchToRoot:(NSString *)root {
    if ([root isEqualToString:_tree.rootPath]) return YES;
    BOOL dir = NO;
    if (![NSFileManager.defaultManager fileExistsAtPath:root isDirectory:&dir] || !dir) return NO;
    if (![_content confirmCloseAll]) return NO;
    [self openRoot:root];
    return YES;
}

- (void)openFile:(NSString *)path { [_content openPath:path preview:NO focus:YES]; }

- (void)updateTitle {
    NSString *cur = _content.currentPath;
    _win.title = _content.currentTitle ?: (_tree.rootPath.lastPathComponent ?: @"FeatherView");
    _win.subtitle = _tree.rootPath ? [_tree.rootPath stringByAbbreviatingWithTildeInPath] : @"";
    _win.representedURL = cur ? [NSURL fileURLWithPath:cur] : nil;
    _win.documentEdited = _content.dirtyCount > 0;
}

// Settings window / menu toggles → every part that depends on them.
- (void)applySettings:(NSNotification *)n {
    FTSettings *st = FTSettings.shared;
    // Before the panel exists its shortcut is ours to follow; the panel follows it itself after.
    if (_floatHotKey && ![_floatHotKey.shortcut isEqualToString:st.floatShortcut]) _floatHotKey.shortcut = st.floatShortcut;
    [AppDelegate applyAppearance:st.appearance];
    // Text colours in a cached render are dynamic and follow the appearance, but rasterized
    // images (an SVG drawn in currentColor) are baked, so those renders are dropped.
    [MarkdownPreview clearRenderCache];
    _content.autoSaveMode = (AutoSaveMode)st.autoSaveMode;
    _content.showsMinimap = st.showsMinimap;
    _content.wordWrap = st.wordWrap;
    TextEditorView.autoCloseBrackets = st.autoCloseBrackets;
    if (TextEditorView.showsIndentGuides != st.showIndentGuides || TextEditorView.showsWhitespace != st.showWhitespace) {
        TextEditorView.showsIndentGuides = st.showIndentGuides;
        TextEditorView.showsWhitespace = st.showWhitespace;
        [_content redrawEditors];
    }
    MarkdownRenderer.loadsRemoteImages = st.remoteImages;
    _search.includeHidden = st.showHidden;
    _search.respectGitignore = st.respectGitignore;
    [_search fileSystemChanged];
    if (_tree.showHidden != st.showHidden) _tree.showHidden = st.showHidden;    // reloads
    else if (n) [_tree reload];                                                 // the always-hidden list may have changed
}

- (void)refreshWorkspaceUI {
    NSString *root = _tree.rootPath;
    NSMenuItem *title = _rootPopup.menu.itemArray.firstObject;
    title.title = root.lastPathComponent ?: FTL(@"No Folder Open");
    _rootPopup.toolTip = root ? [NSString stringWithFormat:FTL(@"%@\nClick to switch workspaces"), root.stringByAbbreviatingWithTildeInPath] : nil;
    [_welcome reloadWithRoot:root recent:self.recentRoots];
}

// From a search hit or a tab: the Files tab comes up (even from Search), the file is selected and
// the tree takes the keyboard, so arrow keys continue from there.
- (void)revealInFileTree:(NSString *)path {
    [self showSidebarTab:0];
    [_tree revealPath:path];
    [_win makeFirstResponder:_outline];
}

- (void)showSidebarTab:(NSInteger)tab {
    _tabs.selectedSegment = tab;
    _treeScroll.hidden = tab != 0;
    _treeHeader.hidden = tab != 0;
    _search.view.hidden = tab != 1;
    [self setSidebarVisible:YES];
}

- (void)setSidebarVisible:(BOOL)visible {
    if (_sidebar.hidden != !visible) {
        if (!visible) {
            _sidebarWidth = _sidebar.frame.size.width;
            NSResponder *responder = _win.firstResponder;
            if ([responder isKindOfClass:NSView.class] && [(NSView *)responder isDescendantOf:_sidebar])
                [_win makeFirstResponder:_content.editor];
        }
        _sidebar.hidden = !visible;
        [_split adjustSubviews];
        if (visible) [_split setPosition:MIN(MAX(180, _sidebarWidth), _split.bounds.size.width - 280) ofDividerAtIndex:0];
    }
    NSString *title = visible ? FTL(@"Hide Sidebar") : FTL(@"Show Sidebar");
    _sidebarButton.toolTip = [title stringByAppendingString:@" (⌘B)"];
    _sidebarButton.accessibilityLabel = title;
}

// Deliberately not named toggleSidebar:. NSWindow and NSSplitView both implement that selector,
// and the window and its split contentView come before the delegate in the responder chain, so a
// nil-target menu item reached AppKit's own no-op instead of this method and ⌘B did nothing.
- (void)toggleFileSidebar:(id)sender { [self setSidebarVisible:_sidebar.hidden]; }

- (void)tabChanged:(NSSegmentedControl *)s { [self showSidebarTab:s.selectedSegment]; }

- (void)buildWindow {
    _win = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 1100, 720)
        styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable
        backing:NSBackingStoreBuffered defer:NO];
    _win.minSize = NSMakeSize(560, 320);
    _win.delegate = self;
    _win.releasedWhenClosed = NO;
    _sidebarButton = [NSButton buttonWithImage:[NSImage imageWithSystemSymbolName:@"sidebar.left" accessibilityDescription:FTL(@"Hide Sidebar")]
                                       target:self action:@selector(toggleFileSidebar:)];
    _sidebarButton.frame = NSMakeRect(0, 0, 30, 24);
    _sidebarButton.bordered = NO;
    _sidebarButton.imagePosition = NSImageOnly;
    _sidebarButton.focusRingType = NSFocusRingTypeNone;
    NSView *sidebarAccessory = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 30, 24)];
    sidebarAccessory.autoresizesSubviews = YES;
    _sidebarButton.frame = sidebarAccessory.bounds;
    _sidebarButton.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [sidebarAccessory addSubview:_sidebarButton];
    NSTitlebarAccessoryViewController *sidebarControl = [NSTitlebarAccessoryViewController new];
    sidebarControl.view = sidebarAccessory;
    sidebarControl.layoutAttribute = NSLayoutAttributeLeft;
    [_win addTitlebarAccessoryViewController:sidebarControl];
    [_win registerForDraggedTypes:@[NSPasteboardTypeFileURL]];          // the delegate (self) handles drops
    [_win center];
    _win.frameAutosaveName = @"FeatherMain";
    NSRect cb = _win.contentView.bounds;
    CGFloat h = cb.size.height, headerH = 30, tabH = 28, treeHeaderH = 28, top = headerH + tabH;
    _sidebarWidth = kSidebarW;

    _split = [[SidebarSplitView alloc] initWithFrame:cb];
    _split.vertical = YES;
    _split.dividerStyle = NSSplitViewDividerStyleThin;
    _split.wantsLayer = YES;
    _split.layer.backgroundColor = NSColor.windowBackgroundColor.CGColor;
    _split.delegate = self;
    _split.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;

    _sidebar = [[SidebarView alloc] initWithFrame:NSMakeRect(0, 0, kSidebarW, h)];
    _sidebar.autoresizesSubviews = YES;

    _rootPopup = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(6, 4, kSidebarW - 12, 24) pullsDown:YES];
    _rootPopup.bordered = NO;
    _rootPopup.font = [NSFont systemFontOfSize:13 weight:NSFontWeightSemibold];
    _rootPopup.autoresizingMask = NSViewWidthSizable;
    [_rootPopup.cell setArrowPosition:NSPopUpArrowAtBottom];
    [_rootPopup.cell setLineBreakMode:NSLineBreakByTruncatingMiddle];
    NSMenuItem *titleItem = [[NSMenuItem alloc] initWithTitle:FTL(@"No Folder Open") action:NULL keyEquivalent:@""];
    titleItem.image = [NSImage imageWithSystemSymbolName:@"folder" accessibilityDescription:nil];
    [_rootPopup.menu addItem:titleItem];
    _rootPopup.menu.delegate = self;
    _rootPopup.accessibilityLabel = FTL(@"Switch Workspace");
    [_sidebar addSubview:_rootPopup];

    _tabs = [NSSegmentedControl segmentedControlWithLabels:@[FTL(@"Files"), FTL(@"Search")] trackingMode:NSSegmentSwitchTrackingSelectOne
                                                    target:self action:@selector(tabChanged:)];
    _tabs.segmentDistribution = NSSegmentDistributionFillEqually;
    _tabs.controlSize = NSControlSizeSmall;
    _tabs.frame = NSMakeRect(8, headerH + 2, kSidebarW - 16, 22);
    _tabs.autoresizingMask = NSViewWidthSizable;
    [_sidebar addSubview:_tabs];

    _treeHeader = [[SidebarView alloc] initWithFrame:NSMakeRect(0, top, kSidebarW, treeHeaderH)];
    _treeHeader.autoresizingMask = NSViewWidthSizable;
    [_sidebar addSubview:_treeHeader];
    _treeScroll = [[NSScrollView alloc] initWithFrame:NSMakeRect(0, top + treeHeaderH, kSidebarW, h - top - treeHeaderH)];
    _treeScroll.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    _treeScroll.hasVerticalScroller = YES;
    _treeScroll.autohidesScrollers = YES;
    _outline = [[FileOutlineView alloc] initWithFrame:_treeScroll.bounds];
    NSTableColumn *col = [[NSTableColumn alloc] initWithIdentifier:@"name"];
    col.resizingMask = NSTableColumnAutoresizingMask;
    [_outline addTableColumn:col];
    _outline.outlineTableColumn = col;
    _outline.headerView = nil;
    _outline.style = NSTableViewStyleSourceList;
    _outline.columnAutoresizingStyle = NSTableViewUniformColumnAutoresizingStyle;
    _outline.rowHeight = 22;
    _outline.menu = [self treeContextMenu];
    _treeScroll.documentView = _outline;
    [col setWidth:_treeScroll.contentSize.width];
    [_sidebar addSubview:_treeScroll];

    _search = [SearchPanel new];
    _search.view.frame = NSMakeRect(0, top, kSidebarW, h - top);
    _search.view.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [_sidebar addSubview:_search.view];

    _content = [ContentController new];
    __weak typeof(self) weakApp = self;
    _content.terminalDirectoryProvider = ^NSString * {
        AppDelegate *me = weakApp;
        return me ? me->_tree.rootPath ?: NSHomeDirectory() : NSHomeDirectory();
    };
    NSUserDefaults *ud = NSUserDefaults.standardUserDefaults;
    [ud registerDefaults:@{@"autoSaveMode": @(AutoSaveAfterDelay), @"autoSaveDelay": @1.0, @"showMinimap": @YES}];
    _content.previewEnabled = ![ud boolForKey:@"disablePreviewTabs"];
    _content.followsLinksInPlace = ![ud boolForKey:@"linksOpenNewTab"];      // checked by default
    _content.autoSaveMode = (AutoSaveMode)[ud integerForKey:@"autoSaveMode"];
    _content.autoSaveDelay = [ud doubleForKey:@"autoSaveDelay"];
    _content.showsMinimap = [ud boolForKey:@"showMinimap"];
    if ([ud doubleForKey:@"editorFontSize"] > 0) TextEditorView.defaultFontSize = [ud doubleForKey:@"editorFontSize"];
    if ([ud doubleForKey:@"markdownScale"] > 0) MarkdownPreview.defaultScale = [ud doubleForKey:@"markdownScale"];
    if ([ud doubleForKey:@"htmlZoom"] > 0) HTMLPreview.defaultZoom = [ud doubleForKey:@"htmlZoom"];
    if ([ud doubleForKey:@"dataFontSize"] > 0) FTSetDataFontSize([ud doubleForKey:@"dataFontSize"]);
    _welcome = [[WelcomeView alloc] initWithFrame:NSZeroRect];
    _content.emptyView = _welcome;
    _tree = [[FileTree alloc] initWithOutlineView:_outline];
    NSButton *collapse = _tree.collapseButton;
    [collapse sizeToFit];
    collapse.frame = NSMakeRect(MAX(8, kSidebarW - collapse.frame.size.width - 8), 2, collapse.frame.size.width, 24);
    collapse.autoresizingMask = NSViewMinXMargin;
    [_treeHeader addSubview:collapse];
    [self applySettings:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applySettings:) name:FTSettingsDidChange object:nil];

    __weak AppDelegate *weakSelf = self;
    _welcome.onOpenRoot = ^(NSString *r) { [weakSelf switchToRoot:r]; };
    _welcome.onRemoveRecent = ^(NSString *r) { [weakSelf removeRecentRoot:r]; };
    _tree.onOpen = ^(NSString *p, BOOL pinned) {
        AppDelegate *me = weakSelf;
        BOOL viaKeyboard = NSApp.currentEvent.type == NSEventTypeKeyDown;
        [me->_content openPath:p preview:!pinned focus:pinned && !viaKeyboard];
    };
    _tree.onDrop = ^BOOL(NSArray<NSString *> *paths, NSString *folder, BOOL copy) {
        return [weakSelf dropPaths:paths into:folder copy:copy];
    };
    _content.onStateChange = ^{ [weakSelf updateTitle]; };
    // The sidebar lives outside the content view, so it has to be hidden from here; the state it
    // had is restored on the way out, including a sidebar that was already collapsed.
    _content.onPreviewFullScreenChange = ^(BOOL on) {
        AppDelegate *me = weakSelf;
        if (!me) return;
        if (on) {
            me->_sidebarWasVisibleBeforeFullScreen = !me->_sidebar.hidden;
            [me setSidebarVisible:NO];
        } else if (me->_sidebarWasVisibleBeforeFullScreen) {
            [me setSidebarVisible:YES];
        }
    };
    _content.onSaveAs = ^(NSString *p) {
        AppDelegate *me = weakSelf;
        if (!me) return;
        [me->_tree reloadAndReveal:p];
        [me->_search fileSystemChanged];
        [me updateTitle];
    };
    _content.onActivate = ^(NSString *p) {
        AppDelegate *me = weakSelf;
        if (p) [me->_tree revealPath:p];
        if (p && me->_launched && !me->_win.isVisible) { [me mainWindowWillReappear]; [me->_win makeKeyAndOrderFront:nil]; }
        [me updateTitle];
    };
    _content.canOpenInFloat = ^BOOL(NSString *p) {
        AppDelegate *me = weakSelf;
        return me ? [me.floatPanel canShow:p] : NO;
    };
    _content.openInFloat = ^(NSString *p) {
        AppDelegate *me = weakSelf;
        if (!me) return;
        [me.floatPanel openFile:p];
        [me.floatPanel show];
    };
    // A tab dragged out of the main window and let go over the floating workspace moves there. The
    // panel isn't built for the question: if it doesn't exist, it isn't on screen.
    _content.isOverFloat = ^BOOL(NSPoint screen) {
        AppDelegate *me = weakSelf;
        return me && me->_float.visible && NSPointInRect(screen, me->_float.panel.frame);
    };
    _content.onRevealInTree = ^(NSString *p) {
        AppDelegate *me = weakSelf;
        if (!me) return;
        [me revealInFileTree:p];
    };
    _content.onOpenEnclosingFolder = ^(NSString *p) {
        AppDelegate *me = weakSelf;
        if (!me || ![me switchToRoot:p.stringByDeletingLastPathComponent]) return;
        [me openFile:p];
        [me revealInFileTree:p];
    };
    _content.onFollowedMove = ^(NSString *p) { [weakSelf updateTitle]; };
    _content.relativePathFor = ^NSString *(NSString *p) {
        AppDelegate *me = weakSelf;
        return p ? [me relativePaths:@[p]].firstObject : nil;
    };
    _search.onOpen = ^(SearchHit *hit, BOOL focusEditor) {
        AppDelegate *me = weakSelf;
        if (!me) return;
        [me->_content openHit:hit.path line:hit.line column:hit.column length:hit.matchBytes];
        if (focusEditor && me->_content.editor) [me->_win makeFirstResponder:me->_content.editor];
    };
    _search.onOpenFile = ^(NSString *p, BOOL focusEditor) {
        AppDelegate *me = weakSelf;
        if (!me) return;
        [me->_content openPath:p preview:!focusEditor focus:focusEditor];
    };
    _search.onReveal = ^(NSString *p) { [weakSelf revealInFileTree:p]; };
    [self showSidebarTab:0];

    // Give both panes their final widths before the split view sees them; otherwise the
    // right pane keeps its initial frame and leaves an empty strip until the first resize.
    _content.view.frame = NSMakeRect(kSidebarW + 1, 0, cb.size.width - kSidebarW - 1, h);
    _content.view.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [_split addSubview:_sidebar];
    [_split addSubview:_content.view];
    _win.contentView = _split;
    [_split adjustSubviews];
    [_split setPosition:kSidebarW ofDividerAtIndex:0];
    [self refreshWorkspaceUI];
}

- (BOOL)splitView:(NSSplitView *)sv canCollapseSubview:(NSView *)v { return v == _sidebar; }
- (BOOL)splitView:(NSSplitView *)sv shouldHideDividerAtIndex:(NSInteger)i { return YES; }
- (BOOL)splitView:(NSSplitView *)sv shouldAdjustSizeOfSubview:(NSView *)v { return v != sv.subviews.firstObject; }
- (CGFloat)splitView:(NSSplitView *)sv constrainMinCoordinate:(CGFloat)p ofSubviewAt:(NSInteger)i { return 180; }
- (CGFloat)splitView:(NSSplitView *)sv constrainMaxCoordinate:(CGFloat)p ofSubviewAt:(NSInteger)i { return sv.bounds.size.width - 280; }

@end
