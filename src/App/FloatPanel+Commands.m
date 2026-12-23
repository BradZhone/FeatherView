#import "FloatPanel+Private.h"
#import "FindBarView.h"
#import "TextEditorView.h"
#import "MarkupView.h"
#import "ImageViewer.h"
#import "PDFViewer.h"
#import "TreePreview.h"
#import "DataPreviews.h"
#import "TabBarView.h"
#import "QuickPicker.h"
#import "FileWalker.h"
#import "FileOps.h"
#import "Localization.h"
#import "ContentController.h"
#import "PathPick.h"

// The menu bar's commands while the panel is the key window. The panel is its window's delegate,
// which sits in the responder chain ahead of the app delegate, so a nil-target menu item (and its
// shortcut) reaches these instead of acting on the main window behind the panel. A command the panel
// has no answer for falls through to the app delegate, which turns it off.

@interface FloatPickerGeneration : NSObject
@property (atomic) NSUInteger value;
@end
@implementation FloatPickerGeneration @end

@implementation FloatPanel (Commands)

#pragma mark What is on show

- (PDFPreview *)activePDF { return [_active.mediaView isKindOfClass:PDFPreview.class] ? (PDFPreview *)_active.mediaView : nil; }
- (ImagePreviewView *)activeImage { return [_active.mediaView isKindOfClass:ImagePreviewView.class] ? (ImagePreviewView *)_active.mediaView : nil; }
// The rendered view alone, with no source beside it to find or edit in.
- (BOOL)previewOnly { return _active.markup && _active.markup.markupLayout == MarkupPreview; }
- (BOOL)sourceShown { return _active.editor && !self.previewOnly; }

- (NSView *)focusViewOfActive {
    if (_active.mediaView) return [_active.mediaView conformsToProtocol:@protocol(FTZoomable)]
        ? [(id<FTZoomable>)_active.mediaView focusView] : _active.mediaView;
    return _active.markup.focusView;
}

#pragma mark Find and replace

- (BOOL)findBarVisible { return !_findBar.hidden; }

- (void)showFind:(id)sender {
    if (!_active) { NSBeep(); return; }
    // A rendered view has its own find (Markdown) or filter (a table, a tree).
    if (self.previewOnly || [_active.mediaView isKindOfClass:TreePreview.class]) { [self findInPreview]; return; }
    if (!self.sourceShown && !self.activePDF) { NSBeep(); return; }
    [self showFindBarForReplace:NO];
}

- (void)showReplace:(id)sender { if (self.sourceShown) [self showFindBarForReplace:YES]; else NSBeep(); }

- (void)showFindBarForReplace:(BOOL)replace {
    _findBar.findOnly = self.activePDF != nil;
    _findBar.hidden = NO;
    [self layoutContent];
    [_findBar resizeSubviewsWithOldSize:_findBar.bounds.size];
    NSString *sel = _active.editor.selectedText;
    if (sel.length) _findBar.find.stringValue = sel;
    if (replace && _findBar.find.stringValue.length) [_panel makeFirstResponder:_findBar.replace];
    else { [_panel makeFirstResponder:_findBar.find]; [_findBar.find selectText:nil]; }
}

- (void)hideFindBar {
    if (_findBar.hidden) return;
    _findBar.hidden = YES;
    _findBar.info.stringValue = @"";
    [self layoutContent];
    NSView *fv = self.focusViewOfActive;
    if (fv) [_panel makeFirstResponder:fv];
}

// After a tab switch: a find bar stays up for whatever can be searched, and goes for what can't.
- (void)syncFindBar {
    if (_findBar.hidden) return;
    if (!self.sourceShown && !self.activePDF) { _findBar.hidden = YES; return; }
    _findBar.findOnly = self.activePDF != nil;
    _findBar.info.stringValue = @"";
}

- (void)findInPreview {
    if ([_active.markup focusPreviewFilter]) return;
    if ([_active.mediaView respondsToSelector:@selector(focusFilter)]) { [(id)_active.mediaView focusFilter]; return; }
    MarkdownPreview *m = _active.markup.markdownView;
    if (!m) { NSBeep(); return; }
    NSMenuItem *it = [NSMenuItem new];
    it.tag = NSTextFinderActionShowFindInterface;
    [_panel makeFirstResponder:m.textView];
    [m.textView performTextFinderAction:it];
}

- (BOOL)findInActive:(NSString *)s backward:(BOOL)back {
    if (self.activePDF) return [self.activePDF find:s backward:back];
    return [_active.editor findString:s backward:back];
}

- (void)findNext:(BOOL)backward {
    if (!_findBar.find.stringValue.length) { [self showFind:nil]; return; }
    _findBar.info.stringValue = [self findInActive:_findBar.find.stringValue backward:backward] ? @"" : FTL(@"No results");
}

- (void)findNextMatch:(id)sender { [self findNext:NO]; }
- (void)findPrevMatch:(id)sender { [self findNext:YES]; }

- (void)replaceOne:(id)sender {
    if (!_findBar.find.stringValue.length || !self.sourceShown) return;
    [_active.editor replaceSelectionIfMatches:_findBar.find.stringValue with:_findBar.replace.stringValue];
    _findBar.info.stringValue = @"";
}

- (void)replaceAllAction:(id)sender {
    if (!_findBar.find.stringValue.length || !self.sourceShown) return;
    NSUInteger n = [_active.editor replaceAll:_findBar.find.stringValue with:_findBar.replace.stringValue];
    _findBar.info.stringValue = n ? [NSString stringWithFormat:FTLP(n, @"Replaced %lu occurrence", @"Replaced %lu occurrences"), (unsigned long)n] : FTL(@"No results");
}

// Return finds the next match (⇧Return the previous), Return in the replace field replaces, Esc
// closes the bar — before the panel's own Esc, which would hide the whole panel.
- (BOOL)control:(NSControl *)c textView:(NSTextView *)tv doCommandBySelector:(SEL)sel {
    if (c != _findBar.find && c != _findBar.replace) return NO;
    if (sel == @selector(insertNewline:)) {
        if (c == _findBar.replace) { [self replaceOne:nil]; return YES; }
        [self findNext:(NSApp.currentEvent.modifierFlags & NSEventModifierFlagShift) != 0];
        return YES;
    }
    if (sel == @selector(cancelOperation:)) { [self hideFindBar]; return YES; }
    return NO;
}

#pragma mark Go to line / page

- (void)promptGoToLine:(id)sender {
    PDFPreview *pdf = self.activePDF;
    if (!pdf && !self.sourceShown) { NSBeep(); return; }
    NSAlert *a = [NSAlert new];
    a.messageText = pdf ? [NSString stringWithFormat:FTL(@"Go to Page (1–%lu)"), (unsigned long)pdf.pageCount] : FTL(@"Go to Line");
    NSTextField *tf = [[NSTextField alloc] initWithFrame:NSMakeRect(0, 0, 200, 24)];
    a.accessoryView = tf;
    [a addButtonWithTitle:FTL(@"Go")];
    [a addButtonWithTitle:FTL(@"Cancel")];
    a.window.initialFirstResponder = tf;
    _modalDepth++;                     // the alert takes key; hide-on-blur must leave the panel up
    NSModalResponse r = self.alertHandler ? self.alertHandler(a) : [a runModal];
    _modalDepth--;
    if (r != NSAlertFirstButtonReturn || tf.integerValue <= 0) return;
    [self goToLine:(NSUInteger)tf.integerValue];
}

- (void)goToLine:(NSUInteger)n {
    if (!n) return;
    if (self.activePDF) [self.activePDF goToPage:n - 1];
    else if (self.sourceShown) { [_active.editor gotoLine:n]; [_panel makeFirstResponder:_active.editor]; }
}

#pragma mark Zoom and rotation

// What ⌘+ / ⌘- act on, as in the main window: 1 an image or PDF's own zoom, 2 a Markdown preview's
// scale, 3 an HTML page's zoom, 4 the editor's font, 5 a table or tree's font. 0: nothing.
- (NSInteger)zoomTarget {
    if ([_active.mediaView conformsToProtocol:@protocol(FTZoomable)]) return 1;
    if ([_active.mediaView isKindOfClass:TreePreview.class]) return 5;
    MarkupContainer *m = _active.markup;
    if (m && m.markupLayout != MarkupSource) {
        NSResponder *fr = _panel.firstResponder;
        BOOL inEditor = m.markupLayout == MarkupSplit && [fr isKindOfClass:NSView.class] && [(NSView *)fr isDescendantOf:m.editor];
        if (!inEditor) {
            if (m.kind == MarkupHTML) return 3;
            if (m.kind == MarkupTable || m.kind == MarkupJSON || m.kind == MarkupPlist) return 5;
            return 2;
        }
    }
    return _active.editor ? 4 : 0;
}

- (void)zoomBy:(NSInteger)dir {
    NSUserDefaults *ud = NSUserDefaults.standardUserDefaults;
    switch (self.zoomTarget) {
        case 1: {
            id<FTZoomable> z = (id<FTZoomable>)_active.mediaView;
            dir > 0 ? [z ftZoomIn] : dir < 0 ? [z ftZoomOut] : [z ftZoomToFit];
            break;
        }
        case 2:
            MarkdownPreview.defaultScale = dir ? MarkdownPreview.defaultScale + dir * 0.1 : 1;
            [ud setDouble:MarkdownPreview.defaultScale forKey:@"markdownScale"];
            for (FloatDoc *d in _docs) d.markup.markdownView.scale = MarkdownPreview.defaultScale;
            [self note:[NSString stringWithFormat:FTL(@"Preview zoom %.0f%%"), MarkdownPreview.defaultScale * 100]];
            break;
        case 3:
            HTMLPreview.defaultZoom = dir ? HTMLPreview.defaultZoom * (dir > 0 ? 1.1 : 1 / 1.1) : 1;
            [ud setDouble:HTMLPreview.defaultZoom forKey:@"htmlZoom"];
            for (FloatDoc *d in _docs) d.markup.htmlView.zoom = HTMLPreview.defaultZoom;
            [self note:[NSString stringWithFormat:FTL(@"Page zoom %.0f%%"), HTMLPreview.defaultZoom * 100]];
            break;
        case 5:
            FTSetDataFontSize(dir ? FTDataFontSize() + dir : 12);
            [ud setDouble:FTDataFontSize() forKey:@"dataFontSize"];
            [self note:[NSString stringWithFormat:FTL(@"Table font size %.0f"), FTDataFontSize()]];
            break;
        case 4:
            TextEditorView.defaultFontSize = dir ? TextEditorView.defaultFontSize + dir : 13;
            [ud setDouble:TextEditorView.defaultFontSize forKey:@"editorFontSize"];
            for (FloatDoc *d in _docs) d.editor.fontSize = TextEditorView.defaultFontSize;
            [self note:[NSString stringWithFormat:FTL(@"Editor font size %.0f"), TextEditorView.defaultFontSize]];
            break;
    }
    [NSNotificationCenter.defaultCenter postNotificationName:FTZoomDefaultsDidChange object:self];
}

// The main window changed a shared size: the panel's tabs follow.
- (void)zoomDefaultsChanged:(NSNotification *)n {
    if (n.object == self) return;
    for (FloatDoc *d in _docs) {
        if (d.editor.fontSize != TextEditorView.defaultFontSize) d.editor.fontSize = TextEditorView.defaultFontSize;
        if (d.markup.markdownView && d.markup.markdownView.scale != MarkdownPreview.defaultScale) d.markup.markdownView.scale = MarkdownPreview.defaultScale;
        if (d.markup.htmlView && d.markup.htmlView.zoom != HTMLPreview.defaultZoom) d.markup.htmlView.zoom = HTMLPreview.defaultZoom;
    }
}

- (void)zoomInAction:(id)sender { [self zoomBy:1]; }
- (void)zoomOutAction:(id)sender { [self zoomBy:-1]; }
- (void)zoomResetAction:(id)sender { [self zoomBy:0]; }
- (void)zoomActualAction:(id)sender {
    if (self.zoomTarget == 1) [(id<FTZoomable>)_active.mediaView ftZoomActualSize];
    else [self zoomBy:0];
}
- (BOOL)canRotate { return self.activePDF || self.activeImage; }
- (void)rotateLeftAction:(id)sender { if (self.canRotate) [(id<FTZoomable>)_active.mediaView ftRotate:-1]; }
- (void)rotateRightAction:(id)sender { if (self.canRotate) [(id<FTZoomable>)_active.mediaView ftRotate:1]; }
- (void)togglePDFThumbsAction:(id)sender {
    PDFPreview *p = self.activePDF;
    if (!p) return;
    p.showsThumbnails = !p.showsThumbnails;
    [NSUserDefaults.standardUserDefaults setBool:p.showsThumbnails forKey:@"pdfThumbnails"];
}
- (void)togglePDFTwoPagesAction:(id)sender { self.activePDF.twoPages = !self.activePDF.twoPages; }

#pragma mark Source and preview

- (void)togglePreview:(id)sender { self.layout = self.effectiveLayout == MarkupPreview ? MarkupSource : MarkupPreview; }
- (void)splitPreview:(id)sender { self.layout = self.layout == MarkupSplit ? MarkupSource : MarkupSplit; }
- (void)sourceOnly:(id)sender { self.layout = MarkupSource; }
- (void)goBackAction:(id)sender { [self goBack]; }
- (void)goForwardAction:(id)sender { [self goForward]; }

#pragma mark Files and tabs

- (void)saveDocument:(id)sender { [self save]; }
- (void)saveAllDocuments:(id)sender { [self saveAll]; }
- (void)newUntitled:(id)sender { [self newUntitled]; }
- (void)newFile:(id)sender { [self floatNewFile:sender]; }
- (void)newFolder:(id)sender { [self floatNewFolder:sender]; }

// ⌘W closes the tab on show; with none left it puts the panel away, as it does the main window.
- (void)closeTab:(id)sender {
    if (_active) [self closeDoc:_active ask:YES];
    else [self hide];
}
- (void)closeOtherTabs:(id)sender { [self closeOthersThan:_active]; }
- (void)closeAllTabs:(id)sender { for (FloatDoc *d in _docs.copy) if (![self closeDoc:d ask:YES]) return; }
- (void)closeOthersThan:(FloatDoc *)keep {
    for (FloatDoc *d in _docs.copy) if (d != keep && ![self closeDoc:d ask:YES]) return;
    if (keep) [self activateDoc:keep];
}
- (void)closeRightOf:(FloatDoc *)d {
    NSUInteger i = [_docs indexOfObject:d];
    if (i == NSNotFound) return;
    for (FloatDoc *x in [_docs subarrayWithRange:NSMakeRange(i + 1, _docs.count - i - 1)])
        if (![self closeDoc:x ask:YES]) return;
}

// ⇧⌘T: the most recently closed file that is still there.
- (BOOL)reopenClosed {
    while (_closed.count) {
        NSString *p = _closed.lastObject;
        [_closed removeLastObject];
        if (![NSFileManager.defaultManager fileExistsAtPath:p]) continue;
        [self openFile:p];
        return YES;
    }
    return NO;
}
- (void)reopenClosedTab:(id)sender { if (![self reopenClosed]) NSBeep(); }
- (void)nextTab:(id)sender { [self selectNextTab]; }
- (void)previousTab:(id)sender { [self selectPreviousTab]; }
// ⌘1…⌘8 pick that tab, ⌘9 the last one, as in the main window and in browsers.
- (void)selectTabByNumber:(NSMenuItem *)sender {
    NSInteger n = sender.tag == 9 ? (NSInteger)_docs.count - 1 : sender.tag - 1;
    [self selectTabAtIndex:n];
}

- (void)reloadTree:(id)sender { [_tree reload]; }
- (void)toggleFileSidebar:(id)sender { [self toggleFloatSidebar:sender]; }
- (void)showFilesTab:(id)sender {
    if (!self.sidebarVisible) self.sidebarVisible = YES;
    [_panel makeFirstResponder:_outline];
}

- (void)revealInFinder:(id)sender { [self floatRevealItem:sender]; }
- (void)copyItemPath:(id)sender { [self floatCopyItemPath:sender]; }
- (void)openInDefaultAppAction:(id)sender {
    if (_active.path && !_active.untitled) [NSWorkspace.sharedWorkspace openURL:[NSURL fileURLWithPath:_active.path]];
}

// Relative to the panel's folder; the folder itself and anything outside it have no such form.
- (NSArray<NSString *> *)relativePaths:(NSArray<NSString *> *)paths {
    NSString *root = _tree.rootPath;
    if (!root.length) return @[];
    NSString *prefix = [root hasSuffix:@"/"] ? root : [root stringByAppendingString:@"/"];
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *p in paths) if ([p hasPrefix:prefix] && p.length > prefix.length) [out addObject:[p substringFromIndex:prefix.length]];
    return out;
}

- (void)copyStrings:(NSArray<NSString *> *)lines {
    if (!lines.count) return;
    NSPasteboard *pb = self.pasteboard ?: NSPasteboard.generalPasteboard;
    [pb clearContents];
    [pb setString:[lines componentsJoinedByString:@"\n"] forType:NSPasteboardTypeString];
}

- (void)copyItemRelativePath:(id)sender { [self copyStrings:[self relativePaths:[self treeTargets:sender]]]; }

- (NSArray<NSString *> *)regularFiles:(NSArray<NSString *> *)paths {
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *p in paths) {
        BOOL dir = NO;
        if ([NSFileManager.defaultManager fileExistsAtPath:p isDirectory:&dir] && !dir) [out addObject:p];
    }
    return out;
}

- (void)openItemsInDefaultApp:(id)sender {
    for (NSString *p in [self regularFiles:[self treeTargets:sender]]) [NSWorkspace.sharedWorkspace openURL:[NSURL fileURLWithPath:p]];
}

// A shell in the folder (a file's own folder), in the main window's terminal panel: the panel
// carries no terminal of its own.
- (void)openTerminalHere:(id)sender {
    NSString *t = [self treeTarget:sender] ?: _tree.rootPath;
    BOOL dir = NO;
    if (t && [NSFileManager.defaultManager fileExistsAtPath:t isDirectory:&dir] && !dir) t = t.stringByDeletingLastPathComponent;
    if (t.length && self.onOpenTerminal) self.onOpenTerminal(t);
}

// "name copy" beside each one, never overwriting; the last copy is selected.
- (void)duplicateItem:(id)sender {
    NSString *last = nil;
    NSMutableArray *errors = [NSMutableArray array];
    for (NSString *p in [self trashableTreeTargets:[self treeTargets:sender]]) {
        NSString *to = FODuplicateName(p);
        NSString *err = FOCopy(p, to);
        if (err) [errors addObject:[NSString stringWithFormat:FTL(@"%@: %@"), p.lastPathComponent, err]];
        else last = to;
    }
    if (last) [_tree reloadAndReveal:last];
    if (errors.count) [self flash:[errors componentsJoinedByString:@"\n"]];
}

// The tree's files go to the main window, which has every viewer; the panel keeps its own tabs.
- (void)openInMainWindow:(id)sender {
    for (NSString *p in [self regularFiles:[self treeTargets:sender]]) if (self.onOpenElsewhere) self.onOpenElsewhere(p);
}

#pragma mark Handing a tab to the main window

// Saved first (the main window reads the file from disk), then opened there and closed here, so the
// file moves rather than being open twice. A draft has no file yet and stays.
- (BOOL)moveDocToMainWindow:(FloatDoc *)d {
    if (!d || d.untitled || !d.path.length || !self.onOpenElsewhere) return NO;
    if (FloatDocDirty(d) && ![self saveDoc:d announce:YES]) return NO;
    NSString *p = d.path;
    [self closeDoc:d ask:NO];
    [_closed removeObject:p];
    self.onOpenElsewhere(p);
    return YES;
}

- (BOOL)moveTabToMainWindow:(NSInteger)i {
    return i >= 0 && i < (NSInteger)_docs.count && [self moveDocToMainWindow:_docs[(NSUInteger)i]];
}

// A tab dragged out of the strip and let go over the main window.
- (BOOL)dragTabOut:(NSInteger)i at:(NSPoint)screenPoint {
    if (!self.isOverMainWindow || !self.isOverMainWindow(screenPoint)) return NO;
    return [self moveTabToMainWindow:i];
}

#pragma mark The tab strip's menu

- (NSMenu *)menuForTabAtIndex:(NSInteger)i {
    if (i < 0 || i >= (NSInteger)_docs.count) return nil;
    FloatDoc *d = _docs[(NSUInteger)i];
    NSMenu *m = [[NSMenu alloc] initWithTitle:@""];
    void (^add)(NSString *, SEL) = ^(NSString *t, SEL s) {
        NSMenuItem *it = [m addItemWithTitle:t action:s keyEquivalent:@""];
        it.target = self;
        it.representedObject = d;
    };
    add(FTL(@"Close"), @selector(tabMenuClose:));
    add(FTL(@"Close Others"), @selector(tabMenuCloseOthers:));
    add(FTL(@"Close to the Right"), @selector(tabMenuCloseRight:));
    add(FTL(@"Close All"), @selector(closeAllTabs:));
    [m addItem:NSMenuItem.separatorItem];
    if (d.preview) add(FTL(@"Keep Open"), @selector(tabMenuPin:));
    if (d.untitled) { add(FTL(@"Save…"), @selector(tabMenuSave:)); return m; }
    if (_tree.rootPath && FOPathIsWithin(d.path, _tree.rootPath)) add(FTL(@"Reveal in File Tree"), @selector(tabMenuRevealInTree:));
    add(FTL(@"Show in Finder"), @selector(tabMenuReveal:));
    if (![d.path.stringByDeletingLastPathComponent isEqualToString:_tree.rootPath])
        add(FTL(@"Open Enclosing Folder as Workspace"), @selector(tabMenuOpenEnclosingFolder:));
    add(FTL(@"Open in Terminal"), @selector(tabMenuOpenTerminal:));
    [m addItem:NSMenuItem.separatorItem];
    add(FTL(@"Copy Path"), @selector(tabMenuCopyPath:));
    if ([self relativePaths:@[d.path]].count) add(FTL(@"Copy Relative Path"), @selector(tabMenuCopyRelativePath:));
    if (self.onOpenElsewhere) {
        [m addItem:NSMenuItem.separatorItem];
        add(FTL(@"Move to Main Window"), @selector(tabMenuMoveToMain:));
    }
    return m;
}

- (void)tabMenuClose:(NSMenuItem *)s { [self closeDoc:s.representedObject ask:YES]; }
- (void)tabMenuCloseOthers:(NSMenuItem *)s { [self closeOthersThan:s.representedObject]; }
- (void)tabMenuCloseRight:(NSMenuItem *)s { [self closeRightOf:s.representedObject]; }
- (void)tabMenuSave:(NSMenuItem *)s { [self saveUntitledDoc:s.representedObject]; }
- (void)tabMenuPin:(NSMenuItem *)s { [self pinTab:(NSInteger)[_docs indexOfObject:s.representedObject]]; }
// Tabs → Keep Open (Pin Preview Tab)
- (void)pinPreviewTab:(id)sender { [self pinTab:(NSInteger)[_docs indexOfObject:_active]]; }
- (void)tabMenuReveal:(NSMenuItem *)s {
    [NSWorkspace.sharedWorkspace activateFileViewerSelectingURLs:@[[NSURL fileURLWithPath:[s.representedObject path]]]];
}
// The folder holding the file joins the panel's folders and is switched to; the tab stays open and
// the file is revealed in the tree.
- (void)tabMenuOpenEnclosingFolder:(NSMenuItem *)s {
    FloatDoc *d = s.representedObject;
    if (!d.path.length) return;
    [self addFolder:d.path.stringByDeletingLastPathComponent];
    if (_tree.rootPath) [_tree revealPath:d.path];
}

- (void)tabMenuRevealInTree:(NSMenuItem *)s {
    if (!self.sidebarVisible) self.sidebarVisible = YES;
    [_tree revealPath:[s.representedObject path]];
    [_panel makeFirstResponder:_outline];
}
- (void)tabMenuOpenTerminal:(NSMenuItem *)s {
    if (self.onOpenTerminal) self.onOpenTerminal([[s.representedObject path] stringByDeletingLastPathComponent]);
}
- (void)tabMenuCopyPath:(NSMenuItem *)s { [self copyStrings:@[[s.representedObject path]]]; }
- (void)tabMenuCopyRelativePath:(NSMenuItem *)s { [self copyStrings:[self relativePaths:@[[s.representedObject path]]]]; }
- (void)tabMenuMoveToMain:(NSMenuItem *)s { [self moveDocToMainWindow:s.representedObject]; }

#pragma mark Quick open

// ⌘P over the panel's folder, the same picker as the main window's over its workspace.
- (void)quickOpen:(id)sender {
    NSString *root = _tree.rootPath;
    if (!root) { NSBeep(); return; }
    [_picker dismiss];
    QuickPicker *p = [QuickPicker new];
    p.placeholder = [NSString stringWithFormat:FTL(@"Find files by name in %@"), root.lastPathComponent];
    FileList *list = [[FileList alloc] initWithRoot:root includeHidden:_tree.showHidden];
    FloatPickerGeneration *gen = [FloatPickerGeneration new];
    __weak QuickPicker *weakP = p;
    void (^refilter)(void) = ^{
        QuickPicker *picker = weakP;
        if (!picker) return;
        NSString *q = picker.query;
        NSUInteger g = ++gen.value;
        NSArray<NSString *> *paths = list.snapshot;
        BOOL done = list.done;
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
            NSArray<NSNumber *> *idx;
            if (q.length) idx = FWRank(q, paths, 200);
            else {
                NSMutableArray *a = [NSMutableArray array];
                for (NSUInteger i = 0; i < MIN(paths.count, (NSUInteger)200); i++) [a addObject:@(i)];
                idx = a;
            }
            if (gen.value != g) return;
            NSMutableArray *items = [NSMutableArray arrayWithCapacity:idx.count + 1];
            [items addObjectsFromArray:FTPickerItemsForPath(q)];   // a typed path comes first, whatever else matches
            for (NSNumber *n in idx) {
                NSString *rel = paths[n.unsignedIntegerValue];
                [items addObject:[PickerItem title:rel.lastPathComponent subtitle:rel.stringByDeletingLastPathComponent payload:rel]];
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                if (gen.value != g) return;
                [weakP setItems:items];
                [weakP setStatus:[NSString stringWithFormat:FTLP(paths.count, @"%@%lu file", @"%@%lu files"), done ? @"" : FTL(@"Scanning… "), (unsigned long)paths.count]];
            });
        });
    };
    __weak FloatPanel *weak = self;
    p.onQuery = ^(NSString *q) { refilter(); };
    p.onPick = ^(PickerItem *it) {
        if ([it.payload isKindOfClass:FTPathQuery.class]) { [weak openPathQuery:it.payload]; return; }
        [weak openFile:[root stringByAppendingPathComponent:it.payload]];
    };
    p.onDismiss = ^{
        [list cancel];
        FloatPanel *me = weak;
        if (me && me->_picker == weakP) me->_picker = nil;
    };
    _picker = p;
    [p showInWindow:_panel];
    [list startWithProgress:^(BOOL done) { refilter(); }];
}

// File → Open by Path…: the picker, with nothing to search and only the path to type.
- (void)openByPath:(id)sender {
    [_picker dismiss];
    QuickPicker *p = [QuickPicker new];
    p.placeholder = FTL(@"Type a path, starting with / or ~");
    __weak QuickPicker *weakP = p;
    __weak FloatPanel *weak = self;
    p.onQuery = ^(NSString *q) { [weakP setItems:FTPickerItemsForPath(q)]; };
    p.onPick = ^(PickerItem *it) {
        if ([it.payload isKindOfClass:FTPathQuery.class]) [weak openPathQuery:it.payload];
    };
    p.onDismiss = ^{
        FloatPanel *me = weak;
        if (me && me->_picker == weakP) me->_picker = nil;
    };
    _picker = p;
    [p showInWindow:_panel];
    [p setQueryText:@"/"];
}

// A typed path: a file opens here (a kind the panel can't show goes to the main window), a folder is
// added to the panel's folders and switched to, a path that isn't there just beeps.
- (void)openPathQuery:(FTPathQuery *)q {
    if (q.kind == FTPathQueryFolder) { [self addFolder:q.path]; return; }
    if (q.kind != FTPathQueryFile) { NSBeep(); return; }
    [self openFile:q.path];
    if (!q.line || ![_active.path isEqualToString:q.path] || !_active.editor) return;
    if (_active.preview) { _active.preview = NO; [self reloadTabs]; }
    [_active.editor selectLine:q.line column:MAX(q.column, (NSUInteger)1) length:0];
    [_panel makeFirstResponder:_active.editor];
}

- (QuickPicker *)quickPicker { return _picker; }

#pragma mark Validation

// 1 / 0 for the commands above, -1 for anything else (the tree menu's own items).
- (NSInteger)validateCommand:(NSMenuItem *)mi {
    SEL a = mi.action;
    NSUInteger tabs = _docs.count;
    BOOL pdf = self.activePDF != nil;
#define ON(x) return (x) ? 1 : 0
    if (a == @selector(showFind:)) {
        if (_active.markup.kind == MarkupHTML && self.previewOnly) return 0;    // a web page: no find of ours
        ON(pdf || self.sourceShown || self.previewOnly || [_active.mediaView isKindOfClass:TreePreview.class]);
    }
    if (a == @selector(findNextMatch:) || a == @selector(findPrevMatch:)) ON(pdf || self.sourceShown);
    if (a == @selector(showReplace:)) ON(self.sourceShown);
    if (a == @selector(promptGoToLine:)) {
        mi.title = pdf ? FTL(@"Go to Page…") : FTL(@"Go to Line…");
        ON(pdf || self.sourceShown);
    }
    if (a == @selector(zoomInAction:) || a == @selector(zoomOutAction:) || a == @selector(zoomResetAction:) || a == @selector(zoomActualAction:)) {
        if (a == @selector(zoomResetAction:)) mi.title = (pdf || self.activeImage) ? FTL(@"Fit to Window") : FTL(@"Default Size");
        ON(self.zoomTarget != 0);
    }
    if (a == @selector(rotateLeftAction:) || a == @selector(rotateRightAction:)) ON(self.canRotate);
    if (a == @selector(togglePDFThumbsAction:)) { mi.state = self.activePDF.showsThumbnails; ON(pdf); }
    if (a == @selector(togglePDFTwoPagesAction:)) { mi.state = self.activePDF.twoPages; ON(pdf); }
    if (a == @selector(togglePreview:) || a == @selector(splitPreview:) || a == @selector(sourceOnly:)) {
        BOOL markup = _active.markup && _active.markup.kind != MarkupNone;
        MarkupLayout mine = a == @selector(togglePreview:) ? MarkupPreview : a == @selector(splitPreview:) ? MarkupSplit : MarkupSource;
        mi.state = markup && self.effectiveLayout == mine ? NSControlStateValueOn : NSControlStateValueOff;
        ON(markup && (a != @selector(splitPreview:) || self.canSplit));
    }
    if (a == @selector(goBackAction:)) ON(self.canGoBack);
    if (a == @selector(goForwardAction:)) ON(self.canGoForward);
    if (a == @selector(saveDocument:)) ON(_active.editor != nil);
    if (a == @selector(saveAllDocuments:)) ON(self.dirty);
    if (a == @selector(newUntitled:)) return 1;
    if (a == @selector(newFile:) || a == @selector(newFolder:) || a == @selector(quickOpen:)) ON(_tree.rootPath != nil);
    if (a == @selector(closeTab:)) return 1;
    if (a == @selector(closeAllTabs:)) ON(tabs > 0);
    if (a == @selector(closeOtherTabs:) || a == @selector(nextTab:) || a == @selector(previousTab:)) ON(tabs > 1);
    if (a == @selector(selectTabByNumber:)) ON(mi.tag == 9 ? tabs > 0 : (NSUInteger)mi.tag <= tabs);
    if (a == @selector(reopenClosedTab:)) ON(_closed.count > 0);
    if (a == @selector(pinPreviewTab:)) ON(_active.preview);
    if (a == @selector(toggleFileSidebar:)) { mi.title = self.sidebarVisible ? FTL(@"Hide Sidebar") : FTL(@"Show Sidebar"); return 1; }
    if (a == @selector(showFilesTab:) || a == @selector(reloadTree:)) return 1;
    if (a == @selector(openInDefaultAppAction:)) ON(_active.path && !_active.untitled);
    NSArray<NSString *> *targets = [self treeTargets:mi];
    if (a == @selector(revealInFinder:)) ON(targets.count > 0);
    if (a == @selector(copyItemPath:)) {
        mi.title = targets.count > 1 ? [NSString stringWithFormat:FTL(@"Copy %lu Paths"), (unsigned long)targets.count] : FTL(@"Copy Path");
        ON(targets.count > 0);
    }
    if (a == @selector(copyItemRelativePath:)) {
        NSUInteger n = [self relativePaths:targets].count;
        mi.title = n > 1 ? [NSString stringWithFormat:FTL(@"Copy %lu Relative Paths"), (unsigned long)n] : FTL(@"Copy Relative Path");
        ON(n > 0);
    }
    if (a == @selector(duplicateItem:)) ON([self trashableTreeTargets:targets].count > 0);
    if (a == @selector(openItemsInDefaultApp:) || a == @selector(openInMainWindow:)) ON([self regularFiles:targets].count > 0);
    if (a == @selector(openTerminalHere:)) ON(self.onOpenTerminal != nil && (targets.count || _tree.rootPath));
#undef ON
    return -1;
}

@end
