#import "FloatPanel+Private.h"
#import "FindBarView.h"
#import "QuickPicker.h"
#import "Localization.h"
#import "FileIcons.h"
#import "FileKind.h"
#import "Settings.h"
#import "HotKey.h"
#import "TextEditorView.h"
#import "PieceTable.h"
#import "MarkupView.h"
#import "ImageViewer.h"
#import "TreePreview.h"
#import "JSONTree.h"
#import "PDFViewer.h"
#import "TabBarView.h"
#import "FileOps.h"
#import "ContentController.h"      // AutoSaveMode, shared with the main window

static const CGFloat kTreeW = 200;        // the sidebar's width inside the panel
static const CGFloat kHeaderH = 28;
static const CGFloat kTabH = 26;      // the panel's strip, a little tighter than the window's
static const CGFloat kFindH = 32;
// Source and preview side by side only when each half still has room for a line of text.
static const CGFloat kSplitMinWidth = 640;
static NSString *const kDefaultFrameName = @"FeatherFloat";
static const NSInteger kTreeMenuTag = 0x5107;    // a context-menu item stamped with its clicked paths

@implementation FloatPanelWindow
- (BOOL)canBecomeKeyWindow { return YES; }      // a utility panel would otherwise refuse the keyboard

- (void)keyDown:(NSEvent *)e {
    if (e.keyCode == 53) { if (_onEscape) _onEscape(); return; }         // 53 = Esc
    [super keyDown:e];
}

// The panel's own shortcuts. They are handled here rather than through the main menu because the
// menu's items act on the main window, and an outline view or text view would otherwise swallow
// some of these before the window saw them.
- (BOOL)performKeyEquivalent:(NSEvent *)e {
    NSEventModifierFlags f = e.modifierFlags & NSEventModifierFlagDeviceIndependentFlagsMask;
    NSString *k = e.charactersIgnoringModifiers.lowercaseString;
    if (f == NSEventModifierFlagCommand) {
        if ([k isEqualToString:@"b"]) { if (_onToggleSidebar) _onToggleSidebar(); return YES; }
        if ([k isEqualToString:@"s"]) { if (_onSave) _onSave(); return YES; }
        if ([k isEqualToString:@"w"]) { if (_onCloseTab) _onCloseTab(); return YES; }
        // In the source editor ⌘[ / ⌘] outdent and indent lines, as in the main window (the
        // Selection menu takes them); elsewhere — a rendered page, an image — they go back and forward.
        BOOL inEditor = [self.firstResponder isKindOfClass:TextEditorView.class];
        if ([k isEqualToString:@"["] && !inEditor) { if (_onBack) _onBack(); return YES; }
        if ([k isEqualToString:@"]"] && !inEditor) { if (_onForward) _onForward(); return YES; }
        if ([k isEqualToString:@"n"]) { if (_onNewFile) _onNewFile(); return YES; }     // a new file in the folder
    }
    if (f == (NSEventModifierFlagCommand | NSEventModifierFlagOption) && [k isEqualToString:@"s"]) {
        if (_onSaveAll) _onSaveAll();
        return YES;
    }
    if (f == (NSEventModifierFlagCommand | NSEventModifierFlagShift)) {
        if ([k isEqualToString:@"v"]) { if (_onTogglePreview) _onTogglePreview(); return YES; }
        if ([k isEqualToString:@"]"]) { if (_onNextTab) _onNextTab(); return YES; }
        if ([k isEqualToString:@"["]) { if (_onPreviousTab) _onPreviousTab(); return YES; }
        if ([k isEqualToString:@"n"]) { if (_onNewFolder) _onNewFolder(); return YES; }   // ⇧⌘N: a new folder
    }
    // ⌃⇥ between tabs, as the main window has.
    if (f == NSEventModifierFlagControl && e.keyCode == 48) { if (_onNextTab) _onNextTab(); return YES; }
    if (f == (NSEventModifierFlagControl | NSEventModifierFlagShift) && e.keyCode == 48) {
        if (_onPreviousTab) _onPreviousTab();
        return YES;
    }
    return [super performKeyEquivalent:e];
}
@end

// Flipped so subviews are laid out from the top, like the main window's sidebar.
@interface FloatBackdrop : NSView
@end
@implementation FloatBackdrop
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

// Draws the divider itself so it disappears with the sidebar. Deliberately paired with *not*
// implementing splitView:shouldHideDividerAtIndex: against live sidebar state: AppKit caches that
// answer and re-queries it inside its own drag loop, which left a black line at the stale edge.
@interface FloatSplitView : NSSplitView
@end
@implementation FloatSplitView
- (void)drawDividerInRect:(NSRect)rect {
    [NSColor.windowBackgroundColor setFill];
    NSRectFill(rect);
    if (self.subviews.firstObject.hidden) return;
    [NSColor.separatorColor setFill];
    NSRectFill(NSMakeRect(NSMidX(rect), NSMinY(rect), 1, rect.size.height));
}
@end

@implementation FloatDoc
- (instancetype)init {
    if ((self = [super init])) { _back = [NSMutableArray array]; _forward = [NSMutableArray array]; }
    return self;
}
@end

// Unsaved for the tab dot and close prompt: a draft counts the moment it has any text (its backup is
// current, but it has never been saved anywhere the reader chose), a real file when the editor is.
BOOL FloatDocDirty(FloatDoc *d) {
    if (d.untitled) return d.editor.contentLength > 0;
    return d.editor.isDirty;
}

@implementation FloatPanel

@synthesize autoSaveDelay = _autoSaveDelay;
@dynamic sidebarVisible, hidesWhenInactive;    // read from and written to NSUserDefaults / the views

- (NSPanel *)panel { return _panel; }
- (FileTree *)tree { return _tree; }
- (BOOL)visible { return _panel.isVisible; }

static NSUserDefaults *ud(void) { return NSUserDefaults.standardUserDefaults; }

- (instancetype)init { return [self initWithFrameName:kDefaultFrameName]; }

- (instancetype)initWithFrameName:(NSString *)frameName {
    if (!(self = [super init])) return nil;
    _frameName = [frameName.length ? frameName : kDefaultFrameName copy];
    _treeWidth = [ud() doubleForKey:@"floatTreeWidth"] > 0 ? [ud() doubleForKey:@"floatTreeWidth"] : kTreeW;
    [self build];
    _folder = [[ud() stringForKey:@"floatFolder"] copy];
    if (!_folder.length) _folder = [self.folders.firstObject copy];     // first run after adding one
    [self applyFolder];
    self.sidebarVisible = [ud() objectForKey:@"floatSidebarVisible"] ? [ud() boolForKey:@"floatSidebarVisible"] : YES;
    [self applyShortcut];
    NSNotificationCenter *nc = NSNotificationCenter.defaultCenter;
    [nc addObserver:self selector:@selector(settingsChanged:) name:FTSettingsDidChange object:nil];
    [nc addObserver:self selector:@selector(zoomDefaultsChanged:) name:FTZoomDefaultsDidChange object:nil];
    // Hide-on-blur: any other window of the app taking the keyboard (the main window on another
    // display), the app losing focus, or the reader switching desktop.
    [nc addObserver:self selector:@selector(otherWindowBecameKey:) name:NSWindowDidBecomeKeyNotification object:nil];
    [nc addObserver:self selector:@selector(appResignedActive:) name:NSApplicationDidResignActiveNotification object:nil];
    // Coming back from another app is when a file is most likely to have changed under a tab.
    [nc addObserver:self selector:@selector(appBecameActive:) name:NSApplicationDidBecomeActiveNotification object:nil];
    [NSWorkspace.sharedWorkspace.notificationCenter addObserver:self selector:@selector(activeSpaceChanged:)
                                                           name:NSWorkspaceActiveSpaceDidChangeNotification object:nil];
    return self;
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
    [NSWorkspace.sharedWorkspace.notificationCenter removeObserver:self];
    [self stopWatchingClicks];
    [_watcher stop];
}

- (void)build {
    NSRect initial = NSMakeRect(0, 0, 520, 560);
    _panel = [[FloatPanelWindow alloc] initWithContentRect:initial
        styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable | NSWindowStyleMaskUtilityWindow
          backing:NSBackingStoreBuffered defer:NO];
    _panel.title = FTL(@"Floating Workspace");
    _panel.level = NSFloatingWindowLevel;
    _panel.minSize = NSMakeSize(260, 200);
    _panel.releasedWhenClosed = NO;             // hidden and shown again, never rebuilt
    _panel.hidesOnDeactivate = NO;              // stays up over other apps; see hidesWhenInactive
    // Gone the instant the shortcut is pressed. A utility panel's own behaviour fades it out, which
    // is a wait when the whole point is a glance.
    _panel.animationBehavior = NSWindowAnimationBehaviorNone;
    _panel.delegate = self;
    _panel.collectionBehavior = NSWindowCollectionBehaviorCanJoinAllSpaces | NSWindowCollectionBehaviorFullScreenAuxiliary;
    __weak FloatPanel *weakSelf = self;
    // Esc puts the find bar away first, then the panel.
    _panel.onEscape = ^{ FloatPanel *me = weakSelf; if (me.findBarVisible) [me hideFindBar]; else [me hide]; };
    _panel.onToggleSidebar = ^{ [weakSelf toggleFloatSidebar:nil]; };
    _panel.onSave = ^{ [weakSelf save]; };
    _panel.onTogglePreview = ^{ [weakSelf toggleFloatPreview:nil]; };
    _panel.onBack = ^{ [weakSelf goBack]; };
    _panel.onForward = ^{ [weakSelf goForward]; };
    _panel.onCloseTab = ^{ [weakSelf closeTab:nil]; };
    _panel.onSaveAll = ^{ [weakSelf saveAll]; };
    _panel.onNextTab = ^{ [weakSelf selectNextTab]; };
    _panel.onPreviousTab = ^{ [weakSelf selectPreviousTab]; };
    _panel.onNewFile = ^{ [weakSelf newUntitled]; };          // ⌘N: a draft, like the main window
    _panel.onNewFolder = ^{ [weakSelf floatNewFolder:nil]; };
    // Its own frame across launches, which is all the position and size persistence needed.
    if (![_panel setFrameUsingName:_frameName]) [_panel center];
    _panel.frameAutosaveName = _frameName;

    FloatBackdrop *root = [[FloatBackdrop alloc] initWithFrame:_panel.contentView.bounds];
    root.autoresizesSubviews = YES;
    _panel.contentView = root;
    NSRect b = root.bounds;

    _split = [[FloatSplitView alloc] initWithFrame:b];
    _split.vertical = YES;
    _split.dividerStyle = NSSplitViewDividerStyleThin;
    _split.delegate = self;
    _split.wantsLayer = YES;
    _split.layer.backgroundColor = NSColor.windowBackgroundColor.CGColor;
    _split.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [root addSubview:_split];

    _sidebar = [[FloatBackdrop alloc] initWithFrame:NSMakeRect(0, 0, _treeWidth, b.size.height)];
    _sidebar.autoresizesSubviews = YES;

    // A pull-down, like the main window's workspace header: the current folder is the title, and
    // opening it offers the others, plus adding one.
    _folderPopup = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(4, 3, _treeWidth - 8, 22) pullsDown:YES];
    _folderPopup.bordered = NO;
    _folderPopup.font = [NSFont systemFontOfSize:12 weight:NSFontWeightSemibold];
    _folderPopup.autoresizingMask = NSViewWidthSizable;
    [_folderPopup.cell setArrowPosition:NSPopUpArrowAtBottom];
    [_folderPopup.cell setLineBreakMode:NSLineBreakByTruncatingMiddle];
    _folderPopup.menu.delegate = self;
    _folderPopup.accessibilityLabel = FTL(@"Floating Workspace Folder");
    [_sidebar addSubview:_folderPopup];

    _treeScroll = [[NSScrollView alloc] initWithFrame:NSMakeRect(0, kHeaderH, _treeWidth, b.size.height - kHeaderH)];
    _treeScroll.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    _treeScroll.hasVerticalScroller = YES;
    _treeScroll.autohidesScrollers = YES;
    _treeScroll.drawsBackground = NO;
    _outline = [[FileOutlineView alloc] initWithFrame:_treeScroll.bounds];
    NSTableColumn *col = [[NSTableColumn alloc] initWithIdentifier:@"name"];
    col.resizingMask = NSTableColumnAutoresizingMask;
    [_outline addTableColumn:col];
    _outline.outlineTableColumn = col;
    _outline.headerView = nil;
    _outline.style = NSTableViewStyleSourceList;
    _outline.columnAutoresizingStyle = NSTableViewUniformColumnAutoresizingStyle;
    _outline.rowHeight = 20;
    _treeScroll.documentView = _outline;
    [col setWidth:_treeScroll.contentSize.width];
    _outline.menu = [self buildTreeMenu];
    [_sidebar addSubview:_treeScroll];

    _content = [[FloatBackdrop alloc] initWithFrame:NSMakeRect(_treeWidth + 1, 0, b.size.width - _treeWidth - 1, b.size.height)];
    _content.autoresizesSubviews = YES;
    _placeholder = [NSTextField labelWithString:@""];
    _placeholder.textColor = NSColor.tertiaryLabelColor;
    _placeholder.alignment = NSTextAlignmentCenter;
    _placeholder.frame = NSMakeRect(0, 0, _content.bounds.size.width, _content.bounds.size.height);
    _placeholder.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [_content addSubview:_placeholder];
    // With no folder yet there is nothing to click in the tree, so the way to choose one is here
    // as well as in the header's pull-down.
    _chooseButton = [NSButton buttonWithTitle:FTL(@"Choose a Folder…") target:self action:@selector(chooseFolder:)];
    [_chooseButton sizeToFit];
    _chooseButton.autoresizingMask = NSViewMinXMargin | NSViewMaxXMargin | NSViewMinYMargin | NSViewMaxYMargin;
    [_content addSubview:_chooseButton];

    _docs = [NSMutableArray array];
    _closed = [NSMutableArray array];
    _tabBar = [[TabBarView alloc] initWithFrame:NSMakeRect(0, 0, _content.bounds.size.width, kTabH)];
    _tabBar.autoresizingMask = NSViewWidthSizable;
    __weak FloatPanel *weakTabs = self;
    _tabBar.onSelect = ^(NSInteger i) { [weakTabs selectTabAtIndex:i]; };
    _tabBar.onClose = ^(NSInteger i) { [weakTabs closeTabAtIndex:i]; };
    _tabBar.onMove = ^(NSInteger from, NSInteger to) { [weakTabs moveTabFrom:from to:to]; };
    _tabBar.menuForIndex = ^NSMenu *(NSInteger i) { return [weakTabs menuForTabAtIndex:i]; };
    _tabBar.onDoubleClick = ^(NSInteger i) { [weakTabs pinTab:i]; };     // keeps a preview tab
    // Dropped outside the panel, over the main window: the file moves there.
    _tabBar.onDragOut = ^BOOL(NSInteger i, NSPoint screenPoint) { return [weakTabs dragTabOut:i at:screenPoint]; };
    _tabBar.hidden = YES;
    [_content addSubview:_tabBar];

    // Under the tab strip, as in the main window's columns; one for the panel, following its tab.
    _findBar = [FindBarView barWithDelegate:self target:self replaceOne:@selector(replaceOne:) replaceAll:@selector(replaceAllAction:)];
    _findBar.frame = NSMakeRect(0, kTabH, _content.bounds.size.width, kFindH);
    [_content addSubview:_findBar];

    // One line along the bottom: the file's name, whether it is unsaved, and the caret position —
    // the same facts the main window's status bar carries, in the room a panel has.
    _status = [NSTextField labelWithString:@""];
    _status.font = [NSFont systemFontOfSize:10];
    _status.textColor = NSColor.secondaryLabelColor;
    _status.lineBreakMode = NSLineBreakByTruncatingMiddle;
    [_content addSubview:_status];

    [_split addSubview:_sidebar];
    [_split addSubview:_content];
    [_split adjustSubviews];

    _sidebarButton = [NSButton buttonWithImage:[NSImage imageWithSystemSymbolName:@"sidebar.left" accessibilityDescription:FTL(@"Hide Sidebar")]
                                        target:self action:@selector(toggleFloatSidebar:)];
    _sidebarButton.bordered = NO;
    _sidebarButton.imagePosition = NSImageOnly;
    _sidebarButton.focusRingType = NSFocusRingTypeNone;
    NSView *accessory = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 30, 24)];
    accessory.autoresizesSubviews = YES;
    _sidebarButton.frame = accessory.bounds;
    _sidebarButton.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [accessory addSubview:_sidebarButton];
    NSTitlebarAccessoryViewController *ac = [NSTitlebarAccessoryViewController new];
    ac.view = accessory;
    ac.layoutAttribute = NSLayoutAttributeLeft;
    [_panel addTitlebarAccessoryViewController:ac];

    // Source / rendered and the trail through followed links live in a strip at the top of the
    // content area, not in the title bar: a utility window's is 19 points tall, which no segmented
    // control fits inside — they were drawn clipped against its edges.
    // The same three as the main window's switch; the middle one only when the panel is wide enough.
    _modeSwitch = [NSSegmentedControl segmentedControlWithImages:@[
        [NSImage imageWithSystemSymbolName:@"doc.plaintext" accessibilityDescription:FTL(@"Source")],
        [NSImage imageWithSystemSymbolName:@"rectangle.split.2x1" accessibilityDescription:FTL(@"Side by Side (⌥⌘V)")],
        [NSImage imageWithSystemSymbolName:@"eye" accessibilityDescription:FTL(@"Preview")]]
        trackingMode:NSSegmentSwitchTrackingSelectOne target:self action:@selector(modeSwitchChanged:)];
    _modeSwitch.controlSize = NSControlSizeSmall;
    [_modeSwitch setToolTip:FTL(@"Source") forSegment:0];
    [_modeSwitch setToolTip:FTL(@"Side by Side (⌥⌘V)") forSegment:1];
    [_modeSwitch setToolTip:FTL(@"Preview (⇧⌘V)") forSegment:2];
    [_modeSwitch sizeToFit];
    _modeSwitch.hidden = YES;
    [_content addSubview:_modeSwitch];

    _historyControl = [NSSegmentedControl segmentedControlWithImages:@[
        [NSImage imageWithSystemSymbolName:@"chevron.left" accessibilityDescription:FTL(@"Back")],
        [NSImage imageWithSystemSymbolName:@"chevron.right" accessibilityDescription:FTL(@"Forward")]]
        trackingMode:NSSegmentSwitchTrackingMomentary target:self action:@selector(historyClicked:)];
    _historyControl.controlSize = NSControlSizeSmall;
    [_historyControl setToolTip:FTL(@"Back") forSegment:0];
    [_historyControl setToolTip:FTL(@"Forward") forSegment:1];
    [_historyControl sizeToFit];
    _historyControl.hidden = YES;
    [_content addSubview:_historyControl];

    _tree = [[FileTree alloc] initWithOutlineView:_outline];
    _tree.showHidden = FTSettings.shared.showHidden;
    __weak FloatPanel *weak = self;
    // Shown in the panel. A double click is the same thing here: there are no tabs to pin, and
    // sending it to the main window on a double click would undo the point of the panel.
    // A single click (or an arrow key) opens a preview tab and a double click one that stays, as in
    // the main window.
    _tree.onOpen = ^(NSString *path, BOOL pinned) {
        BOOL viaKeyboard = NSApp.currentEvent.type == NSEventTypeKeyDown;
        [weak openFile:path preview:!pinned focus:pinned && !viaKeyboard];
    };
    _tree.onDrop = ^BOOL(NSArray<NSString *> *paths, NSString *folder, BOOL copy) { return [weak dropPaths:paths into:folder copy:copy]; };
    [self layoutContent];
}

- (void)settingsChanged:(NSNotification *)n {
    _tree.showHidden = FTSettings.shared.showHidden;
    [_tree reload];
    // Word wrap, indent guides and whitespace are the editor's, here as in the main window.
    for (FloatDoc *d in _docs) {
        d.editor.wordWrap = FTSettings.shared.wordWrap;
        [d.editor setNeedsDisplay:YES];
    }
    // The shortcut and the folder list can be changed in the settings window; the panel follows.
    if (![_hotKey.shortcut isEqualToString:self.shortcut]) [self applyShortcut];
    if (_folder.length && ![self.folders containsObject:_folder] && self.folders.count)
        self.folder = self.folders.firstObject;      // the current folder was removed there
    [self updateFolderTitle];
}

#pragma mark Folders

- (NSArray<NSString *> *)folders { return FTSettings.shared.floatFolders; }
- (void)setFolders:(NSArray<NSString *> *)folders { FTSettings.shared.floatFolders = folders; }

- (void)addFolder:(NSString *)path {
    NSString *p = path.stringByStandardizingPath;
    if (!p.length) return;
    NSMutableArray *list = [self.folders mutableCopy];
    [list removeObject:p];
    [list insertObject:p atIndex:0];            // most recently chosen first
    while (list.count > 10) [list removeLastObject];
    [self setFolders:list];
    self.folder = p;
}

- (void)removeFolder:(NSString *)path {
    NSString *p = path.stringByStandardizingPath;
    NSMutableArray *list = [self.folders mutableCopy];
    [list removeObject:p];
    [self setFolders:list];
    if ([p isEqualToString:_folder]) self.folder = list.firstObject;
    [self updateFolderTitle];
}

// An open panel on the panel itself, so it appears over the floating window rather than behind it.
- (void)chooseFolder:(id)sender {
    if (_folderChooser) {
        NSString *p = _folderChooser();
        if (p.length) [self addFolder:p];
        return;
    }
    NSOpenPanel *p = [NSOpenPanel openPanel];
    p.canChooseDirectories = YES;
    p.canChooseFiles = NO;
    p.prompt = FTL(@"Choose");
    p.message = FTL(@"The folder the floating workspace shows");
    p.directoryURL = [NSURL fileURLWithPath:_folder ?: NSHomeDirectory()];
    // Hide-on-blur leaves the panel alone while this sheet is attached (see ownDialogIsUp), so no
    // counter is kept here: one bumped across this async hop could be left behind and switch
    // hide-on-blur off for good.
    __weak FloatPanel *weak = self;
    // "Add Folder…" comes from the header pull-down, whose action fires while AppKit is still
    // tearing the menu's tracking down. A sheet begun inside that unwind never appears — so it waits
    // for the menu to finish (the next main-loop turn).
    dispatch_async(dispatch_get_main_queue(), ^{
        FloatPanel *me = weak;
        if (!me) return;
        [p beginSheetModalForWindow:me->_panel completionHandler:^(NSModalResponse r) {
            if (r == NSModalResponseOK) [me addFolder:p.URL.path];
        }];
    });
}

- (void)folderPicked:(NSMenuItem *)item {
    NSString *p = item.representedObject;
    if (p.length) self.folder = p;
}

- (void)folderRemoved:(NSMenuItem *)item {
    NSString *p = item.representedObject;
    if (p.length) [self removeFolder:p];
}

// Item 0 is the pull-down's title; everything below is rebuilt each time it opens.
- (void)menuNeedsUpdate:(NSMenu *)menu {
    if (menu == _treeMenu) {
        // Stamp every item with the right-clicked paths (the root when the click missed a row), the
        // way the main window's tree menu does.
        NSArray<NSString *> *targets = _tree.clickedPaths;
        if (!targets.count && _tree.rootPath) targets = @[_tree.rootPath];
        for (NSMenuItem *i in menu.itemArray) i.representedObject = targets;
        return;
    }
    if (menu != _folderPopup.menu) return;
    while (menu.numberOfItems > 0) [menu removeItemAtIndex:0];
    NSMenuItem *title = [[NSMenuItem alloc] initWithTitle:self.folderTitle action:NULL keyEquivalent:@""];
    title.image = [NSImage imageWithSystemSymbolName:@"folder" accessibilityDescription:nil];
    [menu addItem:title];
    for (NSString *f in self.folders) {
        NSMenuItem *i = [[NSMenuItem alloc] initWithTitle:f.lastPathComponent action:@selector(folderPicked:) keyEquivalent:@""];
        NSMutableAttributedString *t = [[NSMutableAttributedString alloc] initWithString:f.lastPathComponent
            attributes:@{NSFontAttributeName: [NSFont menuFontOfSize:0]}];
        [t appendAttributedString:[[NSAttributedString alloc]
            initWithString:[@"   " stringByAppendingString:f.stringByDeletingLastPathComponent.stringByAbbreviatingWithTildeInPath]
            attributes:@{NSFontAttributeName: [NSFont menuFontOfSize:11], NSForegroundColorAttributeName: NSColor.secondaryLabelColor}]];
        i.attributedTitle = t;
        i.target = self;
        i.representedObject = f;
        i.state = [f isEqualToString:_folder] ? NSControlStateValueOn : NSControlStateValueOff;
        [menu addItem:i];
        // ⌥ on a folder that isn't the current one removes it from the list, as in the main window.
        if (![f isEqualToString:_folder]) {
            NSMenuItem *alt = [[NSMenuItem alloc] initWithTitle:[FTL(@"Remove from List: ") stringByAppendingString:f.lastPathComponent]
                                                         action:@selector(folderRemoved:) keyEquivalent:@""];
            alt.target = self;
            alt.representedObject = f;
            alt.alternate = YES;
            alt.keyEquivalentModifierMask = NSEventModifierFlagOption;
            [menu addItem:alt];
        }
    }
    if (self.folders.count) [menu addItem:NSMenuItem.separatorItem];
    NSMenuItem *add = [[NSMenuItem alloc] initWithTitle:FTL(@"Add Folder…") action:@selector(chooseFolder:) keyEquivalent:@""];
    add.target = self;
    [menu addItem:add];
    if (_folder.length) {
        NSMenuItem *reveal = [[NSMenuItem alloc] initWithTitle:FTL(@"Show in Finder") action:@selector(revealFolder:) keyEquivalent:@""];
        reveal.target = self;
        [menu addItem:reveal];
    }
}

- (void)revealFolder:(id)sender {
    if (_folder.length) [NSWorkspace.sharedWorkspace activateFileViewerSelectingURLs:@[[NSURL fileURLWithPath:_folder]]];
}

#pragma mark Tree file operations

// The same actions the main window's tree offers, so the panel's tree is not a read-only list:
// create, rename, duplicate, trash, and the ones that point elsewhere.
- (NSMenu *)buildTreeMenu {
    _treeMenu = [[NSMenu alloc] initWithTitle:@""];
    _treeMenu.delegate = self;
    struct { NSString *title; SEL action; } items[] = {
        {FTL(@"New File…"), @selector(floatNewFile:)},
        {FTL(@"New Folder…"), @selector(floatNewFolder:)},
        {nil, NULL},
        {FTL(@"Rename…"), @selector(renameItem:)},
        {FTL(@"Duplicate"), @selector(duplicateItem:)},
        {FTL(@"Move to Trash"), @selector(trashItem:)},
        {nil, NULL},
        {FTL(@"Show in Finder"), @selector(floatRevealItem:)},
        {FTL(@"Open with Default App"), @selector(openItemsInDefaultApp:)},
        {FTL(@"Open in Terminal"), @selector(openTerminalHere:)},
        {FTL(@"Open in Main Window"), @selector(openInMainWindow:)},
        {nil, NULL},
        {FTL(@"Copy Path"), @selector(floatCopyItemPath:)},
        {FTL(@"Copy Relative Path"), @selector(copyItemRelativePath:)},
    };
    for (size_t i = 0; i < sizeof items / sizeof *items; i++) {
        if (!items[i].title) { [_treeMenu addItem:NSMenuItem.separatorItem]; continue; }
        NSMenuItem *mi = [[NSMenuItem alloc] initWithTitle:items[i].title action:items[i].action keyEquivalent:@""];
        mi.target = self;
        mi.tag = kTreeMenuTag;
        [_treeMenu addItem:mi];
    }
    return _treeMenu;
}

// A context-menu item carries its clicked paths; the keyboard (Return, ⌘⌫) and the menu bar carry
// none, so those fall back to the tree's selection, and then to the file on show.
- (NSArray<NSString *> *)treeTargets:(id)sender {
    if ([sender isKindOfClass:NSMenuItem.class] && [sender tag] == kTreeMenuTag)
        return [sender representedObject] ?: @[];
    NSArray *sel = _tree.selectedPaths;
    if (sel.count) return sel;
    return _active.path && !_active.untitled ? @[_active.path] : @[];
}
- (NSString *)treeTarget:(id)sender { return [self treeTargets:sender].firstObject; }

// The folder new items go into: the target when it is a folder, else its parent; clamped to the root.
- (NSString *)directoryForNewItem:(id)sender {
    NSString *t = [self treeTarget:sender] ?: _tree.rootPath;
    if (!_tree.rootPath || !FOPathIsWithin(t, _tree.rootPath)) t = _tree.rootPath;
    if (!t) return nil;
    BOOL dir = NO;
    [NSFileManager.defaultManager fileExistsAtPath:t isDirectory:&dir];
    return dir ? t : t.stringByDeletingLastPathComponent;
}

- (BOOL)validateMenuItem:(NSMenuItem *)mi {
    NSInteger command = [self validateCommand:mi];
    if (command >= 0) return command == 1;
    SEL a = mi.action;
    NSArray<NSString *> *targets = [self treeTargets:mi];
    NSString *first = targets.firstObject;
    if (a == @selector(floatNewFile:) || a == @selector(floatNewFolder:)) return _tree.rootPath != nil;
    if (a == @selector(renameItem:)) return first.length && ![first isEqualToString:_tree.rootPath];
    if (a == @selector(trashItem:)) {
        NSUInteger n = [self trashableTreeTargets:targets].count;
        mi.title = n > 1 ? [NSString stringWithFormat:FTL(@"Move %lu Items to Trash"), (unsigned long)n] : FTL(@"Move to Trash");
        return n > 0;
    }
    if (a == @selector(floatRevealItem:) || a == @selector(floatCopyItemPath:)) return targets.count > 0;
    return YES;
}

// A sheet on the panel with a text field, the base name preselected. Modal-guarded so hide-on-blur
// does not pull the panel out from under its own sheet.
- (void)promptName:(NSString *)title initial:(NSString *)initial button:(NSString *)button
              done:(void (^)(NSString *name))done {
    if (_namePrompt) {
        NSString *name = _namePrompt(title, initial);
        if (!name.length) return;
        NSString *err = FOValidateName(name);
        if (err) { [self flash:err]; return; }
        done(name);
        return;
    }
    NSAlert *a = [NSAlert new];
    a.messageText = title;
    [a addButtonWithTitle:button];
    [a addButtonWithTitle:FTL(@"Cancel")];
    NSTextField *tf = [[NSTextField alloc] initWithFrame:NSMakeRect(0, 0, 280, 24)];
    tf.stringValue = initial;
    a.accessoryView = tf;
    a.window.initialFirstResponder = tf;
    __weak FloatPanel *weak = self;          // an attached sheet holds off hide-on-blur by itself
    [a beginSheetModalForWindow:_panel completionHandler:^(NSModalResponse r) {
        FloatPanel *me = weak;
        if (r != NSAlertFirstButtonReturn) return;
        NSString *name = [tf.stringValue stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
        NSString *err = FOValidateName(name);
        if (err) { [me flash:err]; return; }
        done(name);
    }];
    dispatch_async(dispatch_get_main_queue(), ^{
        NSText *ed = tf.currentEditor;
        NSString *ext = initial.pathExtension;
        NSUInteger len = ext.length && initial.length > ext.length + 1 ? initial.length - ext.length - 1 : initial.length;
        ed.selectedRange = NSMakeRange(0, len);
    });
}

- (void)floatNewFile:(id)sender { [self createTreeItem:sender directory:NO]; }
- (void)floatNewFolder:(id)sender { [self createTreeItem:sender directory:YES]; }

- (void)createTreeItem:(id)sender directory:(BOOL)isDir {
    NSString *dir = [self directoryForNewItem:sender];
    if (!dir) return;
    NSString *title = [NSString stringWithFormat:FTL(@"New %2$@ in “%1$@”"), dir.lastPathComponent, isDir ? FTL(@"Folder") : FTL(@"File")];
    __weak FloatPanel *weak = self;
    [self promptName:title initial:isDir ? FTL(@"New Folder") : FTL(@"Untitled.txt") button:FTL(@"Create") done:^(NSString *name) {
        FloatPanel *me = weak;
        NSString *p = [dir stringByAppendingPathComponent:name];
        NSString *err = FOCreate(p, isDir);
        if (err) { [me flash:err]; return; }
        [me->_tree reloadAndReveal:p];
        if (!isDir && [me canShowInPanel:p]) [me openFile:p];      // a new note opens for editing
    }];
}

// Return in the tree, or "Rename…". Any open tab under the old path follows to the new one rather
// than being left pointing at a file that no longer exists.
- (void)renameItem:(id)sender {
    NSString *from = [self treeTarget:sender];
    if (!from.length || [from isEqualToString:_tree.rootPath]) return;
    __weak FloatPanel *weak = self;
    [self promptName:FTL(@"Rename") initial:from.lastPathComponent button:FTL(@"Rename") done:^(NSString *name) {
        FloatPanel *me = weak;
        NSString *to = [from.stringByDeletingLastPathComponent stringByAppendingPathComponent:name];
        NSString *err = FORename(from, to);
        if (err) { [me flash:err]; return; }
        [me retargetDocsFrom:from to:to];
        [me->_tree reloadAndReveal:to];
    }];
}

// Dragged or pasted into a folder of the panel's tree, as in the main window: a move takes open
// tabs along (here, and through onMoved in the main window); nothing is overwritten; copying into
// the item's own folder makes "name copy".
- (BOOL)dropPaths:(NSArray<NSString *> *)paths into:(NSString *)folder copy:(BOOL)copy {
    if (!folder.length) return NO;
    NSString *root = _tree.rootPath, *last = nil;
    NSMutableArray *errors = [NSMutableArray array];
    for (NSString *p in paths) {
        if ([p isEqualToString:root]) continue;
        BOOL inside = NO;
        for (NSString *q in paths) if (![q isEqualToString:p] && FOPathIsWithin(p, q)) { inside = YES; break; }
        if (inside) continue;                                   // its folder takes it along
        NSString *to = [folder stringByAppendingPathComponent:p.lastPathComponent];
        if ([to isEqualToString:p]) {
            if (!copy) continue;
            to = FODuplicateName(p);
        }
        NSString *err = copy ? FOCopy(p, to) : FORename(p, to);
        if (err) { [errors addObject:[NSString stringWithFormat:FTL(@"%@: %@"), p.lastPathComponent, err]]; continue; }
        if (!copy) { [self retargetDocsFrom:p to:to]; if (_onMoved) _onMoved(p, to); }
        last = to;
    }
    if (last) [_tree reloadAndReveal:last];
    if (errors.count) [self flash:[errors componentsJoinedByString:@"\n"]];
    return last != nil;
}

// After a rename or move: point every tab that was under `from` at its place under `to`.
- (void)retargetDocsFrom:(NSString *)from to:(NSString *)to {
    for (FloatDoc *d in _docs) {
        if (!d.path) continue;
        NSString *np = nil;
        if ([d.path isEqualToString:from]) np = to;
        else if (FOPathIsWithin(d.path, from))
            np = [to stringByAppendingString:[d.path substringFromIndex:from.length]];
        if (!np) continue;
        d.path = np;
        [d.editor setDocumentPath:np];
        d.markup.path = np;
    }
    [self reloadTabs];
    [self docChanged:_active];
}

// Without the root, and without items already inside another selected folder (it takes them along).
- (NSArray<NSString *> *)trashableTreeTargets:(NSArray<NSString *> *)paths {
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *p in paths) {
        if ([p isEqualToString:_tree.rootPath] || [out containsObject:p]) continue;
        BOOL covered = NO;
        for (NSString *q in paths)
            if (![q isEqualToString:p] && ![q isEqualToString:_tree.rootPath] && FOPathIsWithin(p, q)) { covered = YES; break; }
        if (!covered) [out addObject:p];
    }
    return out;
}

// ⌘⌫ in the tree, or "Move to Trash". Tabs under a trashed path are closed first (asking about
// unsaved work); cancelling there trashes nothing, as in the main window.
- (void)trashItem:(id)sender {
    NSArray<NSString *> *paths = [self trashableTreeTargets:[self treeTargets:sender]];
    if (!paths.count) return;
    for (NSString *p in paths) if (![self closeTabsWithin:p]) return;
    NSMutableArray *errors = [NSMutableArray array];
    for (NSString *p in paths) {
        NSString *err = _trashHandler ? _trashHandler(p) : FOTrash(p);
        if (err) [errors addObject:paths.count > 1 ? [NSString stringWithFormat:@"%@: %@", p.lastPathComponent, err] : err];
    }
    [_tree reloadAndReveal:_active.path ?: paths.firstObject.stringByDeletingLastPathComponent];
    if (errors.count) [self flash:[errors componentsJoinedByString:@"  "]];
}

// Close every tab at or under `path`, asking about unsaved work. NO if the reader cancelled.
- (BOOL)closeTabsWithin:(NSString *)path {
    for (FloatDoc *d in _docs.copy) {
        if (!d.path || !(([d.path isEqualToString:path]) || FOPathIsWithin(d.path, path))) continue;
        if (d.editor.isDirty && ![self confirmUnsavedDoc:d]) return NO;
        [self closeDoc:d ask:NO];     // already asked
        [_closed removeObject:d.path];  // going to the Trash: nothing to reopen
    }
    return YES;
}

- (void)floatRevealItem:(id)sender {
    NSMutableArray<NSURL *> *urls = [NSMutableArray array];
    for (NSString *p in [self treeTargets:sender]) [urls addObject:[NSURL fileURLWithPath:p]];
    if (urls.count) [NSWorkspace.sharedWorkspace activateFileViewerSelectingURLs:urls];
}

- (void)floatCopyItemPath:(id)sender {
    NSArray<NSString *> *paths = [self treeTargets:sender];
    if (!paths.count) return;
    [NSPasteboard.generalPasteboard clearContents];
    [NSPasteboard.generalPasteboard setString:[paths componentsJoinedByString:@"\n"] forType:NSPasteboardTypeString];
}

#pragma mark Showing a file in the panel

- (NSString *)openPath { return _active.untitled ? nil : _active.path; }
- (BOOL)dirty { for (FloatDoc *d in _docs) if (FloatDocDirty(d)) return YES; return NO; }
- (NSUInteger)tabCount { return _docs.count; }
- (NSArray<NSString *> *)openPaths {
    NSMutableArray *out = [NSMutableArray array];
    for (FloatDoc *d in _docs) if (d.path && !d.untitled) [out addObject:d.path];
    return out;
}

// For dedup when opening a user file; a draft's path is a private backup, never matched here.
- (FloatDoc *)docForPath:(NSString *)path {
    NSString *p = path.stringByStandardizingPath;
    for (FloatDoc *d in _docs) if (!d.untitled && [d.path.stringByStandardizingPath isEqualToString:p]) return d;
    return nil;
}

// Text, the markup kinds, and read-only images, PDFs and binary property lists are shown here.
// Anything else — a video, a spreadsheet, an archive, a database — needs a viewer the panel doesn't
// carry (and the memory it costs) and goes to the main window.
- (BOOL)canShowInPanel:(NSString *)path {
    if (FKMarkupKind(path) != MarkupNone) return YES;
    ViewerKind k = FKGuessKind(path);
    return k == ViewerText || k == ViewerImage || k == ViewerPDF || k == ViewerTree;
}

- (BOOL)canShow:(NSString *)path { return path.length && [self canShowInPanel:path]; }

// A file the panel can't show goes to the main window — unless this is the launch-time restore,
// which opens only what the panel shows itself and quietly skips the rest.
- (void)bounceElsewhere:(NSString *)path {
    if (_restoring) return;
    if (self.onOpenElsewhere) self.onOpenElsewhere(path);
}

- (void)openFile:(NSString *)path { [self openFile:path preview:NO focus:YES]; }
- (void)openFile:(NSString *)path preview:(BOOL)preview { [self openFile:path preview:preview focus:!preview]; }

// The main window's setting, read each time: it is changed from its menu while this panel is up.
- (BOOL)previewTabsEnabled { return ![ud() boolForKey:@"disablePreviewTabs"]; }

- (NSInteger)previewTabIndex {
    for (NSUInteger i = 0; i < _docs.count; i++) if (_docs[i].preview) return (NSInteger)i;
    return -1;
}

- (void)pinTab:(NSInteger)i {
    if (i < 0 || i >= (NSInteger)_docs.count || !_docs[(NSUInteger)i].preview) return;
    _docs[(NSUInteger)i].preview = NO;
    [self reloadTabs];
}

- (void)openFile:(NSString *)path preview:(BOOL)preview focus:(BOOL)focus {
    if (!path.length) return;
    if (!self.previewTabsEnabled) preview = NO;
    // The main window's unsaved copy is the current one; showing the file from disk here would
    // present older text as if it were the file, and saving over it would lose their edits. On the
    // launch-time restore there is nothing open in the main window yet, so this is skipped.
    if (!_restoring && self.hasUnsavedEditsElsewhere && self.hasUnsavedEditsElsewhere(path)) {
        [self flash:FTL(@"Open with unsaved changes in the main window; opened there instead")];
        [self bounceElsewhere:path];
        return;
    }
    if (![self canShowInPanel:path]) {
        [self bounceElsewhere:path];
        return;
    }
    // Already open: show that tab rather than a second copy of the same file.
    FloatDoc *existing = [self docForPath:path];
    if (existing) {
        if (!preview && existing.preview) existing.preview = NO;   // a double click keeps it
        [self activateDoc:existing focus:focus];
        return;
    }
    FloatDoc *d = [self buildDocFor:path];
    if (!d) {
        // It passed canShowInPanel: but couldn't be built — an image or PDF that won't decode, or a
        // locked PDF. The text path already handed those to the main window; this covers the media
        // ones, so the click isn't silently dropped.
        ViewerKind k = FKGuessKind(path);
        if (k == ViewerImage || k == ViewerPDF || k == ViewerTree)
            [self bounceElsewhere:path];
        return;
    }
    d.preview = preview;
    // The preview tab is reused in place, so clicking through files leaves one tab, not one each.
    // Never one with unsaved work (editing pins it anyway) or a draft.
    NSInteger reuse = preview ? self.previewTabIndex : -1;
    FloatDoc *old = reuse >= 0 ? _docs[(NSUInteger)reuse] : nil;
    if (old && !FloatDocDirty(old) && !old.untitled) {
        [old.markup removeFromSuperview];
        [old.mediaView removeFromSuperview];
        if (_active == old) _active = nil;
        _docs[(NSUInteger)reuse] = d;
    } else {
        if (old) old.preview = NO;
        [_docs addObject:d];
    }
    [self activateDoc:d focus:focus];
    [self reloadTabs];
}

// A new tab's editor and rendered view. nil when the file turns out not to be text after all.
- (FloatDoc *)buildDocFor:(NSString *)path {
    // Images and PDFs are read-only, so they skip the editor and get a plain viewer.
    // A binary property list has a .plist name like a text one: its header decides.
    ViewerKind k = FKMarkupKind(path) == MarkupNone || FKGuessKind(path) == ViewerTree ? FKGuessKind(path) : ViewerText;
    if (k == ViewerImage || k == ViewerPDF || k == ViewerTree) return [self buildMediaDocFor:path kind:k];

    NSStringEncoding enc = NSUTF8StringEncoding;
    NSString *err = nil;
    NSData *data = FKLoadTextAllowingNUL(path, &enc, NO, &err);
    if (!data) {
        [self bounceElsewhere:path];
        return nil;
    }
    FloatDoc *d = [FloatDoc new];
    d.path = path;
    d.editor = [[TextEditorView alloc] initWithFrame:_content.bounds
                                              buffer:[[PieceTable alloc] initWithData:data]
                                                path:path encoding:enc];
    d.editor.wordWrap = FTSettings.shared.wordWrap;
    d.editor.showsMinimap = NO;                 // no room for one in a panel this size
    d.savedEditCount = d.editor.editCount;
    d.lastSeenEditCount = d.editor.editCount;
    d.diskStamp = [NSFileManager.defaultManager attributesOfItemAtPath:path error:nil][NSFileModificationDate];
    d.fileRef = [NSURL fileURLWithPath:path].fileReferenceURL;
    __weak FloatPanel *weak = self;
    __weak FloatDoc *weakDoc = d;
    d.editor.onChange = ^{ [weak docChanged:weakDoc]; };
    d.markup = [[MarkupContainer alloc] initWithEditor:d.editor kind:FKMarkupKind(path) path:path root:_folder];
    d.markup.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    d.markup.onOpenFile = ^(NSString *p, NSString *anchor) { [weak followLink:p anchor:anchor]; };
    d.markup.onMessage = ^(NSString *m) { [weak flash:m]; };
    return d;
}

// A read-only media tab: an image or PDF viewer, the same ones the main window uses, with no
// editor and no preview switch. nil if the file can't be decoded, so the main window still gets it.
- (FloatDoc *)buildMediaDocFor:(NSString *)path kind:(ViewerKind)kind {
    NSView *view = nil;
    NSString *info = nil;
    if (kind == ViewerImage) {
        ImagePreviewView *iv = [[ImagePreviewView alloc] initWithFrame:_content.bounds path:path];
        __block BOOL failed = NO;
        iv.onFailure = ^{ failed = YES; };
        iv.onChange = ^{};
        // onFailure fires synchronously from init when the bytes aren't a decodable image.
        if (failed) return nil;
        view = iv;
        info = iv.info;
    } else if (kind == ViewerPDF) {
        PDFPreview *pv = [[PDFPreview alloc] initWithFrame:_content.bounds path:path];
        if (!pv || pv.isLocked) return nil;    // unreadable, or password-protected: the main window has the prompt
        view = pv;
        info = pv.info;
    } else {
        // A binary property list: the same read-only tree as the main window's.
        NSData *data = [NSData dataWithContentsOfFile:path options:NSDataReadingMappedIfSafe error:nil];
        id obj = data ? [NSPropertyListSerialization propertyListWithData:data options:NSPropertyListImmutable format:NULL error:nil] : nil;
        if (!obj) return nil;
        TreePreview *t = [[TreePreview alloc] initWithFrame:_content.bounds];
        [t setRoot:JSONFromPropertyList(obj)];
        view = t;
        info = FTL(@"Binary property list (read-only)");
    }
    FloatDoc *d = [FloatDoc new];
    d.path = path;
    d.mediaView = view;
    d.mediaView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    d.mediaInfo = info;
    d.diskStamp = [NSFileManager.defaultManager attributesOfItemAtPath:path error:nil][NSFileModificationDate];
    d.fileRef = [NSURL fileURLWithPath:path].fileReferenceURL;
    __weak FloatPanel *weak = self;
    __weak FloatDoc *weakDoc = d;
    if ([view isKindOfClass:ImagePreviewView.class]) {
        __weak ImagePreviewView *weakIv = (ImagePreviewView *)view;
        ((ImagePreviewView *)view).onChange = ^{
            FloatPanel *me = weak;
            if (!me) return;
            weakDoc.mediaInfo = weakIv.info;
            if (weakDoc == me->_active) [me docChanged:weakDoc];
        };
    } else if ([view isKindOfClass:PDFPreview.class]) {
        __weak PDFPreview *weakPv = (PDFPreview *)view;      // the page and zoom in the status line
        ((PDFPreview *)view).onChange = ^{
            FloatPanel *me = weak;
            if (!me) return;
            weakDoc.mediaInfo = weakPv.info;
            if (weakDoc == me->_active) [me docChanged:weakDoc];
        };
    }
    return d;
}

- (void)activateDoc:(FloatDoc *)d { [self activateDoc:d focus:YES]; }

// focus NO: the keyboard stays where it is — in the tree, for a single click or an arrow key there,
// so the next arrow key moves on to the next file, as in the main window.
- (void)activateDoc:(FloatDoc *)d focus:(BOOL)focus {
    if (!d) return;
    // Leaving a tab is a focus change, which both auto-save modes write out on.
    if (_active != d && _active.editor.isDirty && self.autoSaveMode != AutoSaveOff) [self autoSaveDoc:_active];
    if (_active != d && _active.untitled && _active.editor.isDirty) [_active.editor save:NULL];   // stage the draft we leave
    if (_active != d) {
        [_active.markup removeFromSuperview];
        [_active.mediaView removeFromSuperview];
        // A tab that is no longer on show gives up its rendered view, as the main window's do; its
        // editor and undo history stay, so switching back is where it left off.
        [_active.markup releasePreview];
    }
    _active = d;
    NSView *view = d.mediaView ?: d.markup;
    if (view.superview != _content) [_content addSubview:view];
    [d.markup ensurePreview];
    [self applyMode];
    [self layoutContent];
    if (d.restoreLine && d.editor) { [d.editor gotoLine:d.restoreLine]; [d.markup editorScrolled]; }
    d.restoreLine = 0;
    [self docChanged:d];
    [self syncHistory];
    [self reloadTabs];
    if (_tree.rootPath && d.path) [_tree revealPath:d.path];
    if (_panel.isVisible && focus) [_panel makeFirstResponder:self.focusViewOfActive];
}

// Switching a tab's file in place, for a followed link: the same views are reused, so nothing
// flashes. NO when the file isn't text, or the kind differs and the container can't take it.
- (BOOL)swapDoc:(FloatDoc *)d toPath:(NSString *)path {
    if (!d.editor || FKMarkupKind(path) != d.markup.kind) return NO;   // media has no editor to reuse
    NSStringEncoding enc = NSUTF8StringEncoding;
    NSString *err = nil;
    NSData *data = FKLoadTextAllowingNUL(path, &enc, NO, &err);
    if (!data) return NO;
    if (![d.editor loadData:data path:path encoding:enc]) return NO;      // refuses while dirty
    d.path = path;
    d.savedEditCount = d.editor.editCount;
    d.lastSeenEditCount = d.editor.editCount;
    d.renderStale = NO;
    d.diskStamp = [NSFileManager.defaultManager attributesOfItemAtPath:path error:nil][NSFileModificationDate];
    d.markup.path = path;
    [d.markup refreshNow];
    [self applyMode];
    [self docChanged:d];
    [self reloadTabs];
    if (_tree.rootPath) [_tree revealPath:path];
    return YES;
}

#pragma mark Tabs

- (void)reloadTabs {
    NSMutableArray<TabItem *> *items = [NSMutableArray array];
    NSMutableArray *paths = [NSMutableArray array];
    for (FloatDoc *d in _docs) if (!d.untitled && d.path) [paths addObject:d.path];
    NSDictionary<NSString *, NSString *> *folders = FODistinguishingFolders(paths);
    for (FloatDoc *d in _docs) {
        TabItem *t = [TabItem new];
        t.title = d.untitled ? (d.title ?: @"") : (d.path.lastPathComponent ?: @"");
        if (!d.untitled && d.path) t.subtitle = folders[d.path];
        t.dirty = FloatDocDirty(d);
        t.toolTip = d.untitled ? FTL(@"New document (⌘S to choose where to save)") : d.path.stringByAbbreviatingWithTildeInPath;
        t.missing = !d.untitled && d.path.length && ![NSFileManager.defaultManager fileExistsAtPath:d.path];
        t.preview = d.preview;
        [items addObject:t];
    }
    _tabBar.items = items;
    _tabBar.selectedIndex = _active ? (NSInteger)[_docs indexOfObject:_active] : -1;
    [_tabBar reload];
    _tabBar.hidden = _docs.count == 0;
    [self layoutContent];
    [self persistTabs];
    // The title bar's file icon (⌘-click it for the path chain), as in the main window.
    _panel.representedURL = (_active && !_active.untitled && _active.path.length) ? [NSURL fileURLWithPath:_active.path] : nil;
}

// The open files and which one is on show, kept so closing the panel (or quitting) and coming back
// restores them rather than leaving the reader to pick each one out of the tree again. Not written
// while reopening them, so a half-restored list never overwrites the saved one.
- (void)persistTabs {
    if (_restoring) return;
    // Every tab, drafts included: a draft's backup path stands in for it and is recognised on the
    // way back. The active index is over this same all-tabs list.
    NSMutableArray<NSString *> *paths = [NSMutableArray array];
    NSMutableArray<NSNumber *> *lines = [NSMutableArray array];     // where each caret was, 1-based
    NSMutableArray<NSNumber *> *previews = [NSMutableArray array];  // which one is the preview tab
    for (FloatDoc *d in _docs) {
        if (!d.path) continue;
        [paths addObject:d.path];
        [lines addObject:@(d.restoreLine ?: d.editor ? d.editor.caretLine : 0)];
        [previews addObject:@(d.preview)];
    }
    [ud() setObject:paths forKey:@"floatOpenTabs"];
    [ud() setObject:lines forKey:@"floatTabLines"];
    [ud() setObject:previews forKey:@"floatTabPreviews"];
    [ud() setInteger:_active ? (NSInteger)[_docs indexOfObject:_active] : -1 forKey:@"floatActiveTab"];
}

- (BOOL)isUntitledBackup:(NSString *)path {
    return [path.stringByStandardizingPath hasPrefix:self.untitledDir.stringByStandardizingPath];
}

- (FloatDoc *)docByPath:(NSString *)path {
    NSString *p = path.stringByStandardizingPath;
    for (FloatDoc *d in _docs) if ([d.path.stringByStandardizingPath isEqualToString:p]) return d;
    return nil;
}

- (void)restoreTabs {
    NSArray<NSString *> *paths = [ud() stringArrayForKey:@"floatOpenTabs"];
    [self pruneUntitledOrphans:paths];        // crash leftovers that no tab references
    if (!paths.count) return;
    NSInteger active = [ud() objectForKey:@"floatActiveTab"] ? [ud() integerForKey:@"floatActiveTab"] : -1;
    NSString *activePath = (active >= 0 && active < (NSInteger)paths.count) ? paths[(NSUInteger)active] : nil;
    NSArray *lines = [ud() arrayForKey:@"floatTabLines"];
    NSArray *previews = [ud() arrayForKey:@"floatTabPreviews"];
    _restoring = YES;
    for (NSUInteger i = 0; i < paths.count; i++) {
        NSString *p = paths[i];
        if (![NSFileManager.defaultManager fileExistsAtPath:p]) continue;
        if ([self isUntitledBackup:p]) [self restoreUntitledFrom:p];      // a draft, not a user file
        else [self openFile:p];
        // The caret goes back where it was, once the tab is first on show.
        FloatDoc *d = [self isUntitledBackup:p] ? _docs.lastObject : [self docForPath:p];
        if (d.editor && i < lines.count && [lines[i] isKindOfClass:NSNumber.class] && [lines[i] unsignedIntegerValue] > 1)
            d.restoreLine = [lines[i] unsignedIntegerValue];
        // Still a preview tab, as in the main window's session; restored as a kept tab otherwise.
        if (!d.untitled && i < previews.count && [previews[i] isKindOfClass:NSNumber.class])
            d.preview = [previews[i] boolValue] && self.previewTabsEnabled && self.previewTabIndex < 0;
    }
    _restoring = NO;
    FloatDoc *d = activePath ? [self docByPath:activePath] : nil;
    if (d) [self activateDoc:d];      // reloadTabs within writes the pruned list back out
    else [self persistTabs];          // some files were gone: save what actually opened
}

// Reopen a draft from its backup file, with a fresh title. Its text and backup path carry over, so
// ⌘S still asks where to save and the box stays "unsaved" until it does.
- (void)restoreUntitledFrom:(NSString *)backup {
    FloatDoc *d = [self buildDocFor:backup];
    if (!d) return;
    d.untitled = YES;
    d.title = self.nextUntitledTitle;
    [_docs addObject:d];
}

// Delete any backup in the drafts folder that no restored tab points at.
- (void)pruneUntitledOrphans:(NSArray<NSString *> *)keep {
    NSString *dir = self.untitledDir;
    NSArray *files = [NSFileManager.defaultManager contentsOfDirectoryAtPath:dir error:nil];
    if (!files.count) return;
    NSMutableSet *kept = [NSMutableSet set];
    for (NSString *p in keep) [kept addObject:p.stringByStandardizingPath];
    for (NSString *f in files) {
        NSString *full = [dir stringByAppendingPathComponent:f].stringByStandardizingPath;
        if (![kept containsObject:full]) [NSFileManager.defaultManager removeItemAtPath:full error:nil];
    }
}

- (void)selectTabAtIndex:(NSInteger)i {
    if (i >= 0 && i < (NSInteger)_docs.count) [self activateDoc:_docs[(NSUInteger)i]];
}

// Closing asks only about this tab's own unsaved work, and only when auto-save is off: with it on
// the file is already written out.
- (void)closeTabAtIndex:(NSInteger)i {
    if (i < 0 || i >= (NSInteger)_docs.count) return;
    [self closeDoc:_docs[(NSUInteger)i] ask:YES];
}

// NO when the reader kept it (cancelled the unsaved-changes question).
- (BOOL)closeDoc:(FloatDoc *)d ask:(BOOL)ask {
    NSUInteger i = [_docs indexOfObject:d];
    if (i == NSNotFound) return YES;
    if (ask && FloatDocDirty(d) && ![self confirmUnsavedDoc:d]) return NO;
    [d.markup removeFromSuperview];
    [d.mediaView removeFromSuperview];
    if (d.untitled && d.path.length) [NSFileManager.defaultManager removeItemAtPath:d.path error:nil];   // drop its backup
    else if (d.path.length) {                       // ⇧⌘T brings it back
        [_closed removeObject:d.path];
        [_closed addObject:d.path];
        if (_closed.count > 30) [_closed removeObjectAtIndex:0];
    }
    [_docs removeObjectAtIndex:i];
    if (_active == d) {
        _active = nil;
        FloatDoc *next = _docs.count ? _docs[MIN((NSUInteger)i, _docs.count - 1)] : nil;
        if (next) [self activateDoc:next];
        else { [self applyMode]; [self docChanged:nil]; [self syncHistory]; }
    }
    [self reloadTabs];
    return YES;
}

- (void)selectNextTab {
    if (_docs.count < 2) return;
    NSUInteger i = [_docs indexOfObject:_active];
    [self activateDoc:_docs[(i + 1) % _docs.count]];
}

- (void)selectPreviousTab {
    if (_docs.count < 2) return;
    NSUInteger i = [_docs indexOfObject:_active];
    [self activateDoc:_docs[(i + _docs.count - 1) % _docs.count]];
}

- (void)moveTabFrom:(NSInteger)from to:(NSInteger)to {
    if (from < 0 || from >= (NSInteger)_docs.count) return;
    FloatDoc *d = _docs[(NSUInteger)from];
    [_docs removeObjectAtIndex:(NSUInteger)from];
    [_docs insertObject:d atIndex:MIN((NSUInteger)to, _docs.count)];
    [self reloadTabs];
}

// Source, rendered, or both. A kind with no source worth editing (a table, a notebook) still gets
// all three, as in the main window; side by side only while the panel has the width for it.
- (void)applyMode {
    MarkupLayout l = self.effectiveLayout;
    _modeSwitch.selectedSegment = l == MarkupSource ? 0 : l == MarkupSplit ? 1 : 2;
    [_modeSwitch setEnabled:self.canSplit forSegment:1];
    // No switch for an image, a PDF or a tree, or for a kind with nothing to render.
    _modeSwitch.hidden = _active == nil || _active.mediaView != nil || _active.markup.kind == MarkupNone;
    if (!_active.markup) return;
    if (_active.markup.kind == MarkupNone) l = MarkupSource;
    if (_active.markup.markupLayout != l) _active.markup.markupLayout = l;
    // A preview that already exists is not re-rendered by the layout switch — only a freshly built
    // one is. Edits made in the source view would otherwise appear only after leaving the file and
    // coming back, which is when the container is rebuilt.
    if (l != MarkupSource && _active.renderStale) {
        [_active.markup refreshNow];
        _active.renderStale = NO;
    }
    [self syncFindBar];
    [self layoutContent];
}

- (MarkupLayout)layout {
    NSNumber *l = [ud() objectForKey:@"floatLayout"];
    if (l && l.integerValue >= MarkupSource && l.integerValue <= MarkupPreview) return (MarkupLayout)l.integerValue;
    NSNumber *v = [ud() objectForKey:@"floatShowsPreview"];     // before side by side existed
    return (v ? v.boolValue : YES) ? MarkupPreview : MarkupSource;   // reading is what the panel is for
}

- (void)setLayout:(MarkupLayout)l {
    [ud() setInteger:l forKey:@"floatLayout"];
    [self applyMode];
}

- (BOOL)canSplit { return _content.bounds.size.width >= kSplitMinWidth; }
- (MarkupLayout)effectiveLayout {
    MarkupLayout l = self.layout;
    return l == MarkupSplit && !self.canSplit ? MarkupPreview : l;
}

// The panel was resized or the sidebar moved: side by side may have become possible, or not.
- (void)followWidth {
    MarkupLayout want = _active.markup.kind == MarkupNone ? MarkupSource : self.effectiveLayout;
    if ((_active.markup && _active.markup.markupLayout != want) || [_modeSwitch isEnabledForSegment:1] != self.canSplit) [self applyMode];
}

- (BOOL)showsPreview { return self.layout != MarkupSource; }
- (void)setShowsPreview:(BOOL)on { self.layout = on ? MarkupPreview : MarkupSource; }

- (void)toggleFloatPreview:(id)sender { self.layout = self.effectiveLayout == MarkupPreview ? MarkupSource : MarkupPreview; }
- (void)modeSwitchChanged:(NSSegmentedControl *)c {
    self.layout = c.selectedSegment == 0 ? MarkupSource : c.selectedSegment == 1 ? MarkupSplit : MarkupPreview;
}

- (void)docChanged:(FloatDoc *)d {
    if (d && d == _active && d.mediaView) {
        _status.stringValue = [NSString stringWithFormat:@"%@   %@", d.path.lastPathComponent ?: @"", d.mediaInfo ?: @""];
    } else if (d && d == _active) {
        NSString *name = d.untitled ? (d.title ?: @"") : (d.path.lastPathComponent ?: @"");
        _status.stringValue = [NSString stringWithFormat:@"%@%@   %@", FloatDocDirty(d) ? @"● " : @"",
                               name, d.editor.statusText];
    } else if (!_active) {
        _status.stringValue = @"";
    }
    _panel.documentEdited = self.dirty;
    _placeholder.hidden = _active != nil;
    if (d && d.editor && d.editor.editCount != d.lastSeenEditCount) {
        d.lastSeenEditCount = d.editor.editCount;
        d.lastEditAt = NSProcessInfo.processInfo.systemUptime;        // the text changed, not the caret
        if (d.preview) { d.preview = NO; [self reloadTabs]; }          // editing keeps the tab, as in the main window
        d.renderStale = YES;
        // Without this the rendered view never hears about an edit, so turning the preview on
        // showed the text as it was when the file was opened.
        [d.markup textChanged];
        [self scheduleAutoSave];
        if (d.untitled) [self scheduleUntitledBackup];     // keep the draft's backup current
    }
    if (d && d.editor && d.editor.editCount != d.savedEditCount) [self scheduleAutoSave];
    // A tab's dirty dot lives in the strip, so the strip is redrawn on every change.
    if (d && d.editor) {
        NSUInteger i = [_docs indexOfObject:d];
        if (i != NSNotFound && i < _tabBar.items.count && _tabBar.items[i].dirty != FloatDocDirty(d)) [self reloadTabs];
    }
    [self updateFolderTitle];
}

// A temporary line; the file's own status comes back on the next change.
- (void)flash:(NSString *)message { [self showMessage:message warning:YES]; }
- (void)note:(NSString *)message { [self showMessage:message warning:NO]; }

- (void)showMessage:(NSString *)message warning:(BOOL)warning {
    if (!message.length) return;
    _status.stringValue = warning ? [@"⚠️ " stringByAppendingString:message] : message;
    NSString *shown = _status.stringValue;
    __weak FloatPanel *weak = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        FloatPanel *me = weak;
        if (me && [me->_status.stringValue isEqualToString:shown]) [me docChanged:me->_active];
    });
}

// Hiding the panel leaves its unsaved file alone — it is still there on the next ⇧⌘E, exactly as
// the main window keeps a dirty tab. Quitting is where the reader has to decide about a real file.
// A ⌘N draft is not asked about: like the main window's untitled tabs, its text is written to its
// backup and the tab comes back on the next launch, so quitting loses nothing. Closing a draft's
// tab still asks.
- (BOOL)confirmUnsavedBeforeClosing {
    [self backupUntitledDrafts];
    [self persistTabs];
    for (FloatDoc *d in _docs.copy) if (!d.untitled && FloatDocDirty(d) && ![self confirmUnsavedDoc:d]) return NO;
    return YES;
}

- (BOOL)confirmUnsavedDoc:(FloatDoc *)doc {
    if (!FloatDocDirty(doc)) return YES;
    NSAlert *a = [NSAlert new];
    a.messageText = doc.untitled
        ? [NSString stringWithFormat:FTL(@"Save “%@”?"), doc.title ?: @""]
        : [NSString stringWithFormat:FTL(@"Save “%@” in the floating workspace?"), doc.path.lastPathComponent ?: @""];
    a.informativeText = doc.untitled ? FTL(@"This document has never been saved. Its contents will be lost if you don’t save it.")
                                     : FTL(@"Its changes are lost if you don’t save them.");
    [a addButtonWithTitle:doc.untitled ? FTL(@"Save…") : FTL(@"Save")];
    [a addButtonWithTitle:FTL(@"Discard")];
    [a addButtonWithTitle:FTL(@"Cancel")];
    // The alert takes key from the panel; without this, hide-on-blur would close the panel out from
    // under the question the reader is still answering.
    _modalDepth++;
    NSModalResponse r = _alertHandler ? _alertHandler(a) : [a runModal];
    _modalDepth--;
    if (r == NSAlertFirstButtonReturn) return doc.untitled ? [self saveUntitledDoc:doc] : [self saveDoc:doc announce:YES];
    return r == NSAlertSecondButtonReturn;        // discard: let it go; cancel: stop
}

- (BOOL)save { return _active.untitled ? [self saveUntitledDoc:_active] : [self saveDoc:_active announce:YES]; }

- (BOOL)saveDoc:(FloatDoc *)d announce:(BOOL)announce {
    if (!d.editor.isDirty) return YES;
    NSString *err = nil;
    if (![d.editor save:&err]) {
        if (announce) [self flash:[NSString stringWithFormat:FTL(@"Couldn’t save: %@"), err ?: FTL(@"Unknown error")]];
        return NO;
    }
    d.savedEditCount = d.editor.editCount;
    d.diskStamp = [NSFileManager.defaultManager attributesOfItemAtPath:d.path error:nil][NSFileModificationDate];
    d.fileRef = [NSURL fileURLWithPath:d.path].fileReferenceURL;     // a save may have replaced the file
    d.changedOnDisk = NO;
    [self docChanged:d];
    [self reloadTabs];
    // The main window keeps the file's modification time to refuse overwriting a file changed
    // behind its back. Saving here is exactly that, so it is told to look again.
    if (self.onSaved) self.onSaved(d.path);
    return YES;
}

- (BOOL)saveAll {
    BOOL ok = YES;
    for (FloatDoc *d in _docs.copy) if (!d.untitled && ![self saveDoc:d announce:YES]) ok = NO;   // drafts: ⌘S each
    return ok;
}

#pragma mark Untitled drafts

// Per app identity, kept apart from the main window's own "Untitled" folder so neither adopts the
// other's backups. A draft's text lives here until the reader saves it somewhere real.
- (NSString *)untitledDir {
    NSString *support = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES).firstObject;
    NSString *bid = NSBundle.mainBundle.bundleIdentifier;
    NSString *folder = [bid isEqualToString:@"local.feather.editor"] ? @"Feather" : [@"Feather-" stringByAppendingString:bid ?: NSProcessInfo.processInfo.processName];
    return [[support stringByAppendingPathComponent:folder] stringByAppendingPathComponent:@"FloatUntitled"];
}

- (NSString *)nextUntitledTitle {
    NSMutableSet *used = [NSMutableSet set];
    for (FloatDoc *d in _docs) if (d.untitled && d.title) [used addObject:d.title];
    NSUInteger n = 1;
    while ([used containsObject:[NSString stringWithFormat:FTL(@"Untitled-%lu"), (unsigned long)n]]) n++;
    return [NSString stringWithFormat:FTL(@"Untitled-%lu"), (unsigned long)n];
}

// ⌘N: an empty editable tab whose text is staged in a backup file, written to a real location only
// on ⌘S. No folder is needed — a draft belongs to the panel, not to whatever folder it is showing.
- (void)newUntitled {
    NSString *dir = self.untitledDir;
    [NSFileManager.defaultManager createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    NSString *path = [dir stringByAppendingPathComponent:[NSString stringWithFormat:@"%@.txt", NSUUID.UUID.UUIDString]];
    if (![NSData.data writeToFile:path atomically:NO]) { NSBeep(); return; }
    FloatDoc *d = [self buildDocFor:path];
    if (!d) { [NSFileManager.defaultManager removeItemAtPath:path error:nil]; return; }
    d.untitled = YES;
    d.title = self.nextUntitledTitle;
    [_docs addObject:d];
    [self activateDoc:d];
    [self reloadTabs];
    if (_panel.isVisible) [_panel makeFirstResponder:d.markup.focusView];   // ready to type
}

// Save As: pick a real path, write the text there, and the tab becomes that file (losing its draft
// backup). A dedicated file kind gains its preview.
- (BOOL)saveUntitledDoc:(FloatDoc *)d {
    if (!d.editor) return NO;
    NSString *suggested = [self suggestedNameFor:d];
    NSString *dest = [self askSavePath:suggested].stringByStandardizingPath;
    if (!dest.length) return NO;
    NSString *backup = d.path;
    BOOL existed = [NSFileManager.defaultManager fileExistsAtPath:dest];
    if (!existed) [NSFileManager.defaultManager createFileAtPath:dest contents:nil attributes:@{NSFilePosixPermissions: @0644}];
    [d.editor setDocumentPath:dest];
    NSString *err = nil;
    if (![d.editor save:&err]) {
        [d.editor setDocumentPath:backup];
        if (!existed) [NSFileManager.defaultManager removeItemAtPath:dest error:nil];
        [self flash:[NSString stringWithFormat:FTL(@"Couldn’t save: %@"), err ?: FTL(@"Unknown error")]];
        return NO;
    }
    if (backup.length) [NSFileManager.defaultManager removeItemAtPath:backup error:nil];
    d.path = dest;
    d.untitled = NO;
    d.title = nil;
    d.savedEditCount = d.editor.editCount;
    d.diskStamp = [NSFileManager.defaultManager attributesOfItemAtPath:dest error:nil][NSFileModificationDate];
    d.fileRef = [NSURL fileURLWithPath:dest].fileReferenceURL;
    // A markup file only gets its container built for the right kind at open time; a draft was plain
    // text. Rebuild the tab against its real path so ".md" gains a preview.
    if (FKMarkupKind(dest) != FKMarkupKind(backup ?: @"")) [self rebuildDoc:d];
    else { d.markup.path = dest; [self docChanged:d]; [self reloadTabs]; }
    if (_tree.rootPath) [_tree revealPath:dest];
    if (self.onSaved) self.onSaved(dest);
    return YES;
}

// The first non-blank line, cleaned for a file name — the same courtesy the main window offers.
- (NSString *)suggestedNameFor:(FloatDoc *)d {
    NSData *data = d.editor.contentData;
    NSString *text = [[NSString alloc] initWithBytes:data.bytes length:MIN(data.length, (NSUInteger)400) encoding:NSUTF8StringEncoding] ?: @"";
    NSString *first = @"";
    for (NSString *l in [text componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet]) {
        NSString *t = [l stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@" \t#>*-/"]];
        if (t.length) { first = t; break; }
    }
    for (NSString *bad in @[@"/", @":", @"\\"]) first = [first stringByReplacingOccurrencesOfString:bad withString:@" "];
    if (first.length > 40) first = [first substringToIndex:[first rangeOfComposedCharacterSequenceAtIndex:40].location];
    first = [first stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    return [(first.length ? first : (d.title ?: @"Untitled")) stringByAppendingPathExtension:@"txt"];
}

- (NSString *)askSavePath:(NSString *)name {
    NSString *dir = _tree.rootPath ?: NSHomeDirectory();
    if (_savePathChooser) return _savePathChooser(name);
    NSSavePanel *p = [NSSavePanel savePanel];
    p.directoryURL = [NSURL fileURLWithPath:dir];
    p.nameFieldStringValue = name;
    p.canCreateDirectories = YES;
    p.allowsOtherFileTypes = YES;
    p.extensionHidden = NO;
    p.message = FTL(@"Choose where to save. The extension sets the syntax highlighting, for example .md, .py or .json.");
    _modalDepth++;
    NSModalResponse r = [p runModal];
    _modalDepth--;
    return r == NSModalResponseOK ? p.URL.path : nil;
}

// Rebuild a tab's editor/markup against its current path (after a draft is saved to a typed name, so
// the kind, highlighting and preview match the new extension). Keeps the tab in place.
- (void)rebuildDoc:(FloatDoc *)d {
    BOOL wasActive = (d == _active);
    NSUInteger idx = [_docs indexOfObject:d];
    if (idx == NSNotFound) return;
    FloatDoc *fresh = [self buildDocFor:d.path];
    if (!fresh) { d.markup.path = d.path; [self docChanged:d]; [self reloadTabs]; return; }
    fresh.preview = d.preview;
    [d.markup removeFromSuperview];
    [d.mediaView removeFromSuperview];
    _docs[idx] = fresh;
    if (wasActive) { _active = nil; [self activateDoc:fresh]; }
    [self reloadTabs];
}

// Keep a draft's backup current, debounced, independent of the auto-save setting (a draft must never
// be lost even with auto-save off).
- (void)scheduleUntitledBackup {
    __weak FloatPanel *weak = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [weak backupUntitledDrafts];
    });
}

- (void)backupUntitledDrafts {
    for (FloatDoc *d in _docs.copy) {
        if (!d.untitled || !d.editor.isDirty || !d.path.length) continue;
        [d.editor save:NULL];     // writes to the backup path; leaves it "has text" = unsaved to the reader
    }
}

#pragma mark Auto-save

// The same three modes as the main window, and the same setting: off, a pause in typing, or on
// losing focus. A file the panel never wrote to is left alone, as is one changed on disk behind
// the panel's back — overwriting that silently is what nobody wants.
- (AutoSaveMode)autoSaveMode { return (AutoSaveMode)FTSettings.shared.autoSaveMode; }

- (void)scheduleAutoSave {
    if (self.autoSaveMode != AutoSaveAfterDelay) return;
    [_autoSaveTimer invalidate];
    NSTimeInterval delay = MAX(0.2, _autoSaveDelay > 0 ? _autoSaveDelay : 1.0);
    __weak FloatPanel *weak = self;
    _autoSaveTimer = [NSTimer scheduledTimerWithTimeInterval:delay repeats:NO block:^(NSTimer *t) {
        [weak autoSaveIdleDocs];
    }];
}

- (void)autoSaveIdleDocs {
    if (self.autoSaveMode != AutoSaveAfterDelay) return;
    NSTimeInterval now = NSProcessInfo.processInfo.systemUptime;
    NSTimeInterval delay = MAX(0.2, _autoSaveDelay > 0 ? _autoSaveDelay : 1.0);
    BOOL more = NO;
    for (FloatDoc *d in _docs.copy) {
        if (d.untitled || !d.editor.isDirty) continue;     // drafts back up on their own, never auto-save to a user file
        if (now - d.lastEditAt < delay - 0.01) { more = YES; continue; }   // still typing
        [self autoSaveDoc:d];
    }
    if (more) [self scheduleAutoSave];
}

// Silent: a problem goes to the status line and the file stays unsaved, as in the main window.
// Never prompts, so nothing blocks while the reader is typing in another app. Drafts are excluded:
// their only destination is the backup until the reader runs ⌘S.
- (void)autoSaveDoc:(FloatDoc *)d {
    if (d.untitled || !d.editor.isDirty || !d.path.length) return;
    if (![NSFileManager.defaultManager fileExistsAtPath:d.path]) {
        [self flash:FTL(@"The file was deleted; not auto-saved (⌘S recreates it)")];
        return;
    }
    if ([self diskChangedFor:d]) {
        [self flash:FTL(@"The file changed on disk; not auto-saved (⌘S to decide whether to overwrite)")];
        return;
    }
    [self saveDoc:d announce:NO];
}

// The file on disk is no longer what this tab last read or wrote.
- (BOOL)diskChangedFor:(FloatDoc *)d {
    NSDictionary *attrs = [NSFileManager.defaultManager attributesOfItemAtPath:d.path error:nil];
    if (!attrs) return NO;
    NSDate *mt = attrs[NSFileModificationDate];
    if (!d.diskStamp) { d.diskStamp = mt; return NO; }
    return mt && [mt compare:d.diskStamp] == NSOrderedDescending;
}

// Switching tabs, windows or apps is a focus change: both auto-save modes write out then. Drafts are
// backed up regardless, so hiding the panel never loses one.
- (void)flushAutoSave {
    [self backupUntitledDrafts];
    if (self.autoSaveMode == AutoSaveOff) return;
    [_autoSaveTimer invalidate];
    _autoSaveTimer = nil;
    for (FloatDoc *d in _docs.copy) [self autoSaveDoc:d];
}

#pragma mark Changes made elsewhere

- (void)appBecameActive:(NSNotification *)n { if (_docs.count) [self checkExternalChanges]; }

- (void)checkExternalChanges {
    BOOL changed = NO;
    NSFileManager *fm = NSFileManager.defaultManager;
    for (FloatDoc *d in _docs.copy) {
        if (d.untitled || !d.path.length) continue;
        NSDictionary *attrs = [fm attributesOfItemAtPath:d.path error:nil];
        if (!attrs) {
            NSString *now = [self movedPathOf:d];
            if (now) { [self retargetDocsFrom:d.path to:now]; changed = YES; }
            else changed = YES;            // gone: the strip marks the tab as missing
            continue;
        }
        NSDate *mt = attrs[NSFileModificationDate];
        if (!mt || !d.diskStamp || [mt isEqualToDate:d.diskStamp]) continue;
        if (FloatDocDirty(d)) {
            // Unsaved work is never replaced; the reader is told once, and ⌘S decides.
            if (!d.changedOnDisk) {
                d.changedOnDisk = YES;
                [self flash:[NSString stringWithFormat:FTL(@"“%@” changed on disk; your unsaved edits are kept"), d.path.lastPathComponent]];
            }
            continue;
        }
        [self reloadFromDisk:d modified:mt];
        changed = YES;
    }
    if (changed) [self reloadTabs];
}

// Where a tab's file went when another app, a shell or Finder renamed or moved it: the same file
// (by its id) under a new path. Not when it went to the Trash — that reads as deleted.
- (NSString *)movedPathOf:(FloatDoc *)d {
    NSString *now = d.fileRef.filePathURL.path.stringByStandardizingPath;
    if (!now.length || [now isEqualToString:d.path.stringByStandardizingPath]) return nil;
    if (![NSFileManager.defaultManager fileExistsAtPath:now]) return nil;
    NSURLRelationship rel = NSURLRelationshipOther;
    if ([NSFileManager.defaultManager getRelationship:&rel ofDirectory:NSTrashDirectory inDomain:0
                                          toItemAtURL:[NSURL fileURLWithPath:now] error:nil] && rel == NSURLRelationshipContains) return nil;
    if ([now rangeOfString:@"/.Trash/"].location != NSNotFound || [now rangeOfString:@"/.Trashes/"].location != NSNotFound) return nil;
    return now;
}

// A clean tab takes the new contents, keeping its caret line; an image, PDF or tree is rebuilt.
- (void)reloadFromDisk:(FloatDoc *)d modified:(NSDate *)mt {
    if (!d.editor) { [self rebuildDoc:d]; return; }
    NSStringEncoding enc = NSUTF8StringEncoding;
    NSString *err = nil;
    NSData *data = FKLoadTextAllowingNUL(d.path, &enc, NO, &err);
    if (!data) return;
    NSUInteger line = d.editor.caretLine;
    if (![d.editor loadData:data path:d.path encoding:enc]) return;
    if (line > 1) [d.editor gotoLine:line];
    d.savedEditCount = d.editor.editCount;
    d.lastSeenEditCount = d.editor.editCount;
    d.diskStamp = mt;
    d.changedOnDisk = NO;
    if (d == _active) { [d.markup refreshNow]; d.renderStale = NO; }
    else d.renderStale = YES;
    [self docChanged:d];
}

#pragma mark Links and the trail through them

// A link is followed inside the tab it was clicked in, so a chain of links leaves one tab behind
// rather than one per hop. A tab holding unsaved work keeps it: the link gets its own tab, since
// loading over a dirty editor is refused.
- (void)followLink:(NSString *)path anchor:(NSString *)anchor {
    if (!path.length) return;
    if (![self canShowInPanel:path]) {
        [self bounceElsewhere:path];
        return;
    }
    if ([self docForPath:path]) { [self openFile:path]; return; }      // already open: go there
    FloatDoc *d = _active;
    NSString *from = d.path;
    if (!d || d.editor.isDirty || ![self swapDoc:d toPath:path]) {
        // Into a tab of its own: the page it came from is kept, as the main window keeps it.
        if (d.preview) { d.preview = NO; [self reloadTabs]; }
        [self openFile:path];
        return;
    }
    if (from.length) {
        [d.back addObject:from];
        if (d.back.count > 50) [d.back removeObjectAtIndex:0];
    }
    [d.forward removeAllObjects];
    if (anchor.length) [d.markup.markdownView scrollToAnchor:anchor];
    [self syncHistory];
}

- (BOOL)canGoBack { return _active.back.count > 0; }
- (BOOL)canGoForward { return _active.forward.count > 0; }

- (void)goBack {
    FloatDoc *d = _active;
    if (!d.back.count) return;
    NSString *to = d.back.lastObject, *from = d.path;
    [d.back removeLastObject];
    if (![self swapDoc:d toPath:to]) { [d.back addObject:to]; return; }
    if (from.length) [d.forward addObject:from];
    [self syncHistory];
}

- (void)goForward {
    FloatDoc *d = _active;
    if (!d.forward.count) return;
    NSString *to = d.forward.lastObject, *from = d.path;
    [d.forward removeLastObject];
    if (![self swapDoc:d toPath:to]) { [d.forward addObject:to]; return; }
    if (from.length) [d.back addObject:from];
    [self syncHistory];
}

- (void)historyClicked:(NSSegmentedControl *)c {
    if (c.selectedSegment == 0) [self goBack]; else [self goForward];
}

- (void)syncHistory {
    BOOL any = self.canGoBack || self.canGoForward;
    _historyControl.hidden = !any;
    [_historyControl setEnabled:self.canGoBack forSegment:0];
    [_historyControl setEnabled:self.canGoForward forSegment:1];
    [self layoutContent];
}

- (NSString *)folderTitle {
    if (!_folder.length) return FTL(@"Choose a Folder");
    BOOL dir = NO;
    if (![NSFileManager.defaultManager fileExistsAtPath:_folder isDirectory:&dir] || !dir)
        return [NSString stringWithFormat:FTL(@"%@ (missing)"), _folder.lastPathComponent];
    return _folder.lastPathComponent;
}

- (void)updateFolderTitle {
    NSMenu *m = _folderPopup.menu;
    if (!m.numberOfItems) [self menuNeedsUpdate:m];
    else m.itemArray.firstObject.title = self.folderTitle;
    _folderPopup.toolTip = _folder.stringByAbbreviatingWithTildeInPath;
    [_folderPopup setNeedsDisplay:YES];

    // What the right-hand side says depends on whether there is a folder at all.
    BOOL haveFolder = _tree.rootPath != nil;
    _chooseButton.hidden = haveFolder;
    _placeholder.stringValue = haveFolder ? FTL(@"Choose a file in the list")
                             : _folder.length ? FTL(@"That folder is no longer there") : @"";
    if (!haveFolder) {
        NSRect c = _content.bounds;
        _chooseButton.frame = NSMakeRect(floor((c.size.width - _chooseButton.frame.size.width) / 2),
                                         floor(c.size.height / 2) - 14,
                                         _chooseButton.frame.size.width, _chooseButton.frame.size.height);
    }
}

- (void)setFolder:(NSString *)folder {
    NSString *p = folder.length ? folder.stringByStandardizingPath : nil;
    if ((!p && !_folder) || (p && [p isEqualToString:_folder])) return;
    _folder = [p copy];
    if (p) [ud() setObject:p forKey:@"floatFolder"]; else [ud() removeObjectForKey:@"floatFolder"];
    [self applyFolder];
}

- (void)applyFolder {
    [_watcher stop];
    _watcher = nil;
    BOOL dir = NO;
    BOOL ok = _folder.length && [NSFileManager.defaultManager fileExistsAtPath:_folder isDirectory:&dir] && dir;
    _tree.rootPath = ok ? _folder : nil;
    [self updateFolderTitle];
    if (!ok) return;
    // Its own watcher on its own root: the main window's covers a different folder, and the two
    // never see each other's changes.
    __weak FloatPanel *weak = self;
    _watcher = [[FileWatcher alloc] initWithRoot:_folder onChange:^{
        FloatPanel *me = weak;
        [me->_tree refreshInBackground];
        [me checkExternalChanges];
    }];
}

#pragma mark Showing

- (void)show {
    // Who to give the keyboard back to. Taken before activating: from then on the frontmost app is
    // this one, and hiding the panel would otherwise leave the reader in FeatherView, not in the
    // app they came from.
    NSRunningApplication *front = NSWorkspace.sharedWorkspace.frontmostApplication;
    if (front && ![front isEqual:NSRunningApplication.currentApplication]) _cameFrom = front;

    [_panel setFrameUsingName:_frameName];
    _shownAt = NSProcessInfo.processInfo.systemUptime;
    // Order the panel onto the space the reader is looking at *before* activating. The panel joins
    // every space, so ordered in first it lands on the current one; activating only then keeps the
    // app here rather than switching to the space FeatherView's main window is on — which is what
    // made the panel seem to drift between desktops. The panel can only take real key presses while
    // the app is active, so activation still has to happen.
    [_panel orderFrontRegardless];
    [NSApp activateIgnoringOtherApps:YES];
    [_panel makeKeyAndOrderFront:nil];
    [self watchClicksElsewhere];
    if (_tree.rootPath) [_tree refreshInBackground];
    [self checkExternalChanges];
    if (self.sidebarVisible) [_panel makeFirstResponder:_outline];
}

- (void)hide {
    [self flushAutoSave];               // going away counts as a focus change
    [_picker dismiss];
    [self persistTabs];                 // with the carets as they are now
    [_panel saveFrameUsingName:_frameName];
    [_panel orderOut:nil];
    [self stopWatchingClicks];
    // Back to the app the reader came from. Without this, hiding the panel leaves FeatherView
    // active and its main window in front — they asked for a glance, not a switch.
    NSRunningApplication *back = _cameFrom;
    _cameFrom = nil;
    if (back && !back.terminated) [back activateWithOptions:0];
}

- (void)toggle { if (_panel.isVisible) [self hide]; else [self show]; }

// Closing is hiding: the panel is kept so its tree, folder and expansion survive.
- (BOOL)windowShouldClose:(NSWindow *)w {
    [self hide];
    return NO;
}

- (void)windowDidResignKey:(NSNotification *)n {
    [self flushAutoSave];               // switching away from the panel, as in the main window
    if ([self reclaimKeyAfterShow]) return;
    [self hideForBlur];
}

// Activating the app hands the keyboard back to the window that last had it — usually the main
// window — a moment after -show made the panel key. That is AppKit finishing the show, not the
// reader leaving: with hide-on-blur on it hid the panel the instant it appeared, so the shortcut
// seemed to work once and then never again. Within the show's grace period the panel takes the
// keyboard back instead.
- (BOOL)reclaimKeyAfterShow {
    if (!self.justShown || !_panel.isVisible || self.ownDialogIsUp) return NO;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self->_panel.isVisible && !self->_panel.isKeyWindow && !self.ownDialogIsUp) [self->_panel makeKeyAndOrderFront:nil];
    });
    return YES;
}

// A sheet or alert of the panel's own (the folder picker, a name or save prompt) takes the key
// window from it; hiding then would pull that dialog's host out from under it. An attached sheet is
// checked directly rather than counted, so nothing can be left behind to switch hide-on-blur off;
// the counter only covers the synchronous runModal paths, where it is paired on the stack.
- (BOOL)ownDialogIsUp { return _modalDepth > 0 || _panel.attachedSheet != nil || _picker != nil; }

// The reader went somewhere else on purpose: another window, another app, another desktop. The
// panel goes, and nobody else is activated — handing focus back to the app it came from would pull
// the reader away from where they just clicked.
- (void)hideForBlur {
    if (!self.hidesWhenInactive || !_panel.isVisible || self.ownDialogIsUp) return;
    _cameFrom = nil;
    [self hide];
}

// Resign-key on the panel alone misses too much: across displays and desktops the panel can stop
// being where the reader is without that firing in time, so these are watched as well.
- (BOOL)justShown { return NSProcessInfo.processInfo.systemUptime - _shownAt < 0.6; }

- (void)otherWindowBecameKey:(NSNotification *)n {
    NSWindow *w = n.object;
    if (w == _panel || w.sheetParent == _panel || w.parentWindow == _panel) return;   // ⌘P's picker is the panel's
    if ([self reclaimKeyAfterShow]) return;
    [self hideForBlur];
}

// Not within the show's grace period either: activation is settled by the system a moment later,
// and a deactivation it reports then belongs to the show, not to the reader leaving.
- (void)appResignedActive:(NSNotification *)n { if (!self.justShown) [self hideForBlur]; }

// Showing can itself move the reader to another desktop; that one is not a reason to hide.
- (void)activeSpaceChanged:(NSNotification *)n { if (!self.justShown) [self hideForBlur]; }

// Everything above needs the panel to have had the keyboard first. The show's activation can be
// taken back straight away (the app in front reclaiming it inside the grace period), leaving the
// panel up over another app without being key: nothing ever resigns, and a click elsewhere left it
// there. Mouse presses can't be missed that way. A global monitor sees those in other apps (mouse
// events need no Accessibility permission); a local one sees those in this app's other windows,
// where a first click that only activates the app can hand the keyboard back to the panel. A
// press is the reader's own doing, so no grace period applies.
- (void)watchClicksElsewhere {
    NSEventMask presses = NSEventMaskLeftMouseDown | NSEventMaskRightMouseDown | NSEventMaskOtherMouseDown;
    __weak FloatPanel *weak = self;
    if (!_clickMonitor)
        _clickMonitor = [NSEvent addGlobalMonitorForEventsMatchingMask:presses handler:^(NSEvent *e) { [weak clickedElsewhere]; }];
    if (!_localClickMonitor)
        _localClickMonitor = [NSEvent addLocalMonitorForEventsMatchingMask:presses handler:^NSEvent *(NSEvent *e) {
            FloatPanel *me = weak;
            if (me && [me isElsewhere:e.window]) [me clickedElsewhere];
            return e;
        }];
}

- (void)stopWatchingClicks {
    if (_clickMonitor) [NSEvent removeMonitor:_clickMonitor];
    if (_localClickMonitor) [NSEvent removeMonitor:_localClickMonitor];
    _clickMonitor = _localClickMonitor = nil;
}

// Another window of this app the reader can work in (the main window, Settings), not the panel,
// its sheets or ⌘P's picker, and not a menu, popover or tooltip (none has a title bar).
- (BOOL)isElsewhere:(NSWindow *)w {
    return w && w != _panel && w.sheetParent != _panel && w.parentWindow != _panel
        && (w.styleMask & NSWindowStyleMaskTitled);
}

- (void)clickedElsewhere { [self hideForBlur]; }

- (void)windowDidResize:(NSNotification *)n {
    if (!_sidebar.hidden) _treeWidth = _sidebar.frame.size.width;
    [self layoutContent];
    [self followWidth];
}

// Top to bottom on the right: the tab strip with the mode and history controls at its right end,
// the file's view, and one status line. The controls sit here rather than in the title bar, which
// is 19 points tall in a utility window and clipped them.
- (void)layoutContent {
    NSRect c = _content.bounds;
    CGFloat statusH = 16;
    CGFloat tabH = _tabBar.hidden ? 0 : kTabH;

    CGFloat right = c.size.width - 6;
    if (!_modeSwitch.hidden) {
        NSSize s = _modeSwitch.frame.size;
        _modeSwitch.frame = NSMakeRect(right - s.width, floor((tabH - s.height) / 2), s.width, s.height);
        right = NSMinX(_modeSwitch.frame) - 6;
    }
    if (!_historyControl.hidden) {
        NSSize s = _historyControl.frame.size;
        _historyControl.frame = NSMakeRect(right - s.width, floor((tabH - s.height) / 2), s.width, s.height);
        right = NSMinX(_historyControl.frame) - 6;
    }
    // The strip gets what the controls leave; a very narrow panel gives the controls up rather
    // than squeezing the tabs to nothing.
    CGFloat stripW = MAX(0, right);
    if (stripW < 80 && !_modeSwitch.hidden) { _modeSwitch.hidden = YES; _historyControl.hidden = YES; stripW = c.size.width; }
    _tabBar.frame = NSMakeRect(0, 0, stripW, tabH);

    _status.frame = NSMakeRect(8, c.size.height - statusH, MAX(0, c.size.width - 16), statusH - 2);
    _status.autoresizingMask = NSViewWidthSizable | NSViewMinYMargin;
    CGFloat findH = _findBar.hidden ? 0 : kFindH;
    _findBar.frame = NSMakeRect(0, tabH, c.size.width, kFindH);
    NSRect body = NSMakeRect(0, tabH + findH, c.size.width, MAX(0, c.size.height - tabH - findH - statusH));
    _active.markup.frame = body;
    _active.mediaView.frame = body;
    _placeholder.frame = body;
    if (!_chooseButton.hidden)
        _chooseButton.frame = NSMakeRect(floor((c.size.width - _chooseButton.frame.size.width) / 2),
                                         floor(NSMidY(body)) - 14,
                                         _chooseButton.frame.size.width, _chooseButton.frame.size.height);
}

#pragma mark Sidebar

- (void)setSidebarVisible:(BOOL)visible {
    if (visible && _sidebar.hidden) {
        _sidebar.hidden = NO;
        [_split setPosition:_treeWidth ofDividerAtIndex:0];
    } else if (!visible && !_sidebar.hidden) {
        _treeWidth = MAX(120, _sidebar.frame.size.width);
        // Collapsing, not just hiding: this sets hidden and isSubviewCollapsed: and gives the
        // content the whole width. The sidebar's own frame keeps its old width, which is how AppKit
        // represents a collapsed subview — nothing is drawn from it.
        [_split setPosition:0 ofDividerAtIndex:0];
    }
    [_split adjustSubviews];
    [_split setNeedsDisplay:YES];
    _sidebarButton.image = [NSImage imageWithSystemSymbolName:@"sidebar.left"
                                     accessibilityDescription:visible ? FTL(@"Hide Sidebar") : FTL(@"Show Sidebar")];
    [ud() setBool:visible forKey:@"floatSidebarVisible"];
    if (!visible && _panel.firstResponder == _outline) [_panel makeFirstResponder:_panel.contentView];
}

- (BOOL)sidebarVisible { return !_sidebar.hidden; }

- (void)toggleFloatSidebar:(id)sender { self.sidebarVisible = _sidebar.hidden; }

#pragma mark Hiding when inactive

- (BOOL)hidesWhenInactive { return FTSettings.shared.floatHidesWhenInactive; }
- (void)setHidesWhenInactive:(BOOL)v { FTSettings.shared.floatHidesWhenInactive = v; }

#pragma mark The global shortcut

// ⇧⌘E. Not ⌘-only: those are the app's own menu shortcuts, and a global one is taken from every
// other app as well, so it needs to be something nothing common uses.
+ (NSString *)defaultShortcut { return @"⇧⌘E"; }

- (NSString *)shortcut { return FTSettings.shared.floatShortcut; }

- (void)setShortcut:(NSString *)shortcut {
    FTSettings.shared.floatShortcut = shortcut;
    [self applyShortcut];
}

- (void)relinquishShortcut {
    _shortcutRelinquished = YES;
    _hotKey.shortcut = @"";
    _hotKey = nil;
}

- (void)applyShortcut {
    if (_shortcutRelinquished) return;
    if (!_hotKey) {
        __weak FloatPanel *weak = self;
        _hotKey = [[FTHotKey alloc] initWithHandler:^{ [weak toggle]; }];
    }
    _hotKey.shortcut = self.shortcut;
}

- (BOOL)shortcutRegistered { return _hotKey.registered; }
- (NSString *)shortcutProblem { return _hotKey.problem; }

#pragma mark Split view

- (BOOL)splitView:(NSSplitView *)sv canCollapseSubview:(NSView *)v { return v == _sidebar; }
// Resizing the panel widens the content, not the tree, as in the main window.
- (BOOL)splitView:(NSSplitView *)sv shouldAdjustSizeOfSubview:(NSView *)v { return v != sv.subviews.firstObject; }
- (CGFloat)splitView:(NSSplitView *)sv constrainMinCoordinate:(CGFloat)p ofSubviewAt:(NSInteger)i { return 120; }
- (CGFloat)splitView:(NSSplitView *)sv constrainMaxCoordinate:(CGFloat)p ofSubviewAt:(NSInteger)i {
    return MAX(120, sv.bounds.size.width - 140);
}

- (void)splitViewDidResizeSubviews:(NSNotification *)n {
    [self followWidth];
    if (_sidebar.hidden) return;
    CGFloat w = _sidebar.frame.size.width;
    if (w > 0) { _treeWidth = w; [ud() setDouble:w forKey:@"floatTreeWidth"]; }
}

@end
