#import "TerminalView.h"
#import "VTEscape.h"
#import "Localization.h"
#include <CoreText/CoreText.h>

static CGFloat gFontSize = 13;

// The first 16 palette entries follow the appearance; 16-255 are the standard xterm cube and greys.
static void themeColors(BOOL dark, uint32_t *out16, uint32_t *bg, uint32_t *fg) {
    if (dark) {
        uint32_t c[16] = {0x31363F, 0xE06C60, 0x7DBE50, 0xD9A94A, 0x6CA4E8, 0xC586C0, 0x56B6C2, 0x9DA5AE,
                          0x737A82, 0xF07178, 0x8CC265, 0xE5C07B, 0x82AAFF, 0xD55FDE, 0x69C3CE, 0xE6E6E6};
        memcpy(out16, c, sizeof c);
        *bg = 0x1B1E23;
        *fg = 0xD6DADF;
    } else {
        uint32_t c[16] = {0x495057, 0xC13B32, 0x338A22, 0x9A6A00, 0x2258A8, 0x8A3E9C, 0x1C7C74, 0x7A8087,
                          0x6B7178, 0xD9534F, 0x4E9A06, 0xB07D00, 0x3D6DD0, 0xA854B8, 0x22A094, 0xB9BEC4};
        memcpy(out16, c, sizeof c);
        *bg = 0xFFFFFF;
        *fg = 0x24292E;
    }
}

// Screen/process state belongs to the session; viewport and selection follow this attachment.
@interface TerminalView () <NSTextInputClient> {
    TSession *_session;
    CGFloat _size;
    CTFontRef _font, _italicFont;
    CGFloat _ascent, _cellH, _cellW;
    BOOL _followBottom, _wasAlt, _primaryFollowBottom;
    CGFloat _anchorLine, _primaryAnchorLine;
    NSInteger _lastDark;
    NSUInteger _historyStart;
    NSUInteger _lastBell;
    CFTimeInterval _flashUntil;
    // selection: two cells of the scrollable text (history lines first, then screen rows)
    NSInteger _aLine, _aCol, _bLine, _bCol;
    NSString *_marked;                     // IME composition
    NSRange _markedSel;
    NSEventModifierFlags _keyModifiers;    // scoped to input-context command callbacks
    FTTerminalLink *_hoverLink;            // under the pointer while ⌘ is held, else nil
    NSInteger _hoverLine;                  // its line (history first, then screen rows)
    NSRange _hoverCols;                    // the cells it covers, for the underline
    NSPoint _lastMouse;                    // to re-check when ⌘ goes down or up without a move
    NSTrackingArea *_tracking;
    BOOL _dragging;
    NSTimer *_autoscroll;
    NSPoint _dragPoint, _pressPoint;
}
- (void)applyFont;
- (void)applyTheme;
- (void)syncSize;
- (void)terminalChanged;
- (void)write:(NSString *)s;
- (void)selectionRange:(NSInteger *)aLine col:(NSInteger *)aCol endLine:(NSInteger *)bLine col2:(NSInteger *)bCol;
@end
@implementation FTTerminalLink
@end

@implementation TerminalView {
    void (^_onOpenPath)(NSString *, NSUInteger, NSUInteger);
}

- (void (^)(NSString *, NSUInteger, NSUInteger))onOpenPath { return _onOpenPath; }
- (void)setOnOpenPath:(void (^)(NSString *, NSUInteger, NSUInteger))b { _onOpenPath = [b copy]; }

+ (CGFloat)defaultFontSize { return gFontSize; }
+ (void)setDefaultFontSize:(CGFloat)s { gFontSize = MIN(MAX(s, 8), 32); }

- (instancetype)initWithSession:(TSession *)session {
    if (!(self = [super initWithFrame:NSZeroRect])) return nil;
    _session = session;
    _size = gFontSize;
    _followBottom = YES;
    _lastDark = -1;
    _wasAlt = session.screen.altScreen;
    _historyStart = session.screen.historyStart;
    _aLine = _aCol = _bLine = _bCol = -1;
    _hoverLine = -1;
    __weak typeof(self) weakSelf = self;
    session.onChange = ^{ [weakSelf terminalChanged]; };
    session.onExit = ^{ weakSelf.needsDisplay = YES; };
    [self registerForDraggedTypes:@[NSPasteboardTypeFileURL]];      // files from Finder or the tree type their paths
    [self applyFont];
    [self applyTheme];
    _anchorLine = _cellH ? self.scrollY / _cellH : 0;
    return self;
}

- (void)dealloc {
    // the callbacks only hold a weak self, so a released view's callbacks are harmless no-ops;
    // clearing them here would also erase the callbacks of the view that replaced this one
    if (_font) CFRelease(_font);
    if (_italicFont) CFRelease(_italicFont);
    [_autoscroll invalidate];
}

- (TSession *)session { return _session; }

#pragma mark Font

- (void)applyFont {
    if (_font) CFRelease(_font);
    NSFont *mono = [NSFont monospacedSystemFontOfSize:_size weight:NSFontWeightRegular];
    _font = mono ? (CTFontRef)CFBridgingRetain(mono) : CTFontCreateWithName(CFSTR("Menlo"), _size, NULL);
    _ascent = ceil(CTFontGetAscent(_font));
    UniChar ch = 'M';
    CGGlyph g;
    CGSize adv;
    CTFontGetGlyphsForCharacters(_font, &ch, &g, 1);
    CTFontGetAdvancesForGlyphs(_font, kCTFontOrientationHorizontal, &g, &adv, 1);
    _cellW = MAX(adv.width, 1);
    _cellH = ceil(_ascent + CTFontGetDescent(_font) + CTFontGetLeading(_font)) + 2;
    if (_italicFont) CFRelease(_italicFont);
    _italicFont = CTFontCreateCopyWithSymbolicTraits(_font, 0, NULL, kCTFontItalicTrait, kCTFontItalicTrait);
}

- (CGFloat)fontSize { return _size; }

- (void)setFontSize:(CGFloat)size {
    size = MIN(MAX(size, 8), 32);
    if (fabs(size - _size) < 0.01) return;
    _size = size;
    gFontSize = size;                      // the next terminal opens at this size
    [[NSUserDefaults standardUserDefaults] setDouble:size forKey:@"terminalFontSize"];
    [self applyFont];
    [self syncSize];
}

#pragma mark Geometry

// Temporary zero frames and detached/hidden tabs must not resize a live PTY to a tiny grid.
- (BOOL)hasUsableGeometry {
    return self.window && self.superview && !self.isHiddenOrHasHiddenAncestor && _cellW > 0 && _cellH > 0 &&
           isfinite(self.bounds.size.width) && isfinite(self.bounds.size.height) &&
           self.bounds.size.width >= 16 + 4 * _cellW && self.bounds.size.height >= 6 + 2 * _cellH;
}

- (NSUInteger)visibleHistoryCount { return _session.screen.altScreen ? 0 : _session.screen.historyCount; }
- (CGFloat)contentHeight { return (self.visibleHistoryCount + _session.screen.rows) * _cellH + 8; }

- (void)syncSize {
    if (![self hasUsableGeometry]) return;
    TScreen *s = _session.screen;
    NSUInteger c = (NSUInteger)floor((self.bounds.size.width - 6 - [CanvasView indicatorWidth]) / _cellW);
    NSUInteger r = (NSUInteger)floor((self.bounds.size.height - 6) / _cellH);
    if (c != s.cols || r != s.rows) [_session resizeCols:c rows:r];
    [self terminalChanged];
}

- (void)setFrameSize:(NSSize)size {
    [super setFrameSize:size];
    if (_session) [self syncSize];
}

- (void)viewDidMoveToSuperview { [super viewDidMoveToSuperview]; if (_session) [self syncSize]; }
- (void)viewDidMoveToWindow { [super viewDidMoveToWindow]; if (_session) { [self applyTheme]; [self syncSize]; } }
- (void)layout { [super layout]; if (_session) [self syncSize]; }

- (void)setScrollY:(CGFloat)y {
    [super setScrollY:y];
    _followBottom = self.scrollY >= self.maxScrollY - 0.5;
    _anchorLine = (_session.screen.altScreen ? 0 : _session.screen.historyStart) + self.scrollY / MAX(_cellH, 1);
}

- (void)terminalChanged {
    TScreen *s = _session.screen;
    if (s.altScreen != _wasAlt) {
        if (s.altScreen) {
            _primaryFollowBottom = _followBottom;
            _primaryAnchorLine = _anchorLine;
            _followBottom = YES;
        } else {
            _followBottom = _primaryFollowBottom;
            _anchorLine = _primaryAnchorLine;
        }
        _aLine = _bLine = -1;
        _wasAlt = s.altScreen;
    }
    if (!s.altScreen && s.historyStart != _historyStart && _aLine >= 0) {
        NSInteger lost = (NSInteger)(s.historyStart - _historyStart);
        if (_aLine < lost || _bLine < lost) _aLine = _bLine = -1;
        else { _aLine -= lost; _bLine -= lost; }
    }
    _historyStart = s.historyStart;
    // Internal clamps preserve the user's intent even when a growing viewport temporarily fits it all.
    CGFloat target = _followBottom ? self.maxScrollY : (_anchorLine - (s.altScreen ? 0 : s.historyStart)) * _cellH;
    [super setScrollY:target];
    if (!_followBottom && !s.altScreen && _anchorLine < s.historyStart) _anchorLine = s.historyStart;
    self.needsDisplay = YES;
}

#pragma mark Colors

- (NSColor *)colorOf:(uint32_t)rgb defaultColor:(NSColor *)def {
    if (rgb == TCDefault) return def;
    return [NSColor colorWithSRGBRed:((rgb >> 16) & 0xFF) / 255.0 green:((rgb >> 8) & 0xFF) / 255.0 blue:(rgb & 0xFF) / 255.0 alpha:1];
}

// fg: TCDefault → label, palette (bold palette 0-7 uses the bright half), or RGB
- (NSColor *)fgOf:(TCell)c {
    TScreen *s = _session.screen;
    uint32_t v = c.fg;
    if (v == TCDefault) return [self colorOf:s.defaultFg defaultColor:NSColor.labelColor];
    if (v & TCPal) {
        NSUInteger i = v & 0xFF;
        if ((c.attrs & TFBold) && i < 8) i += 8;
        return [self colorOf:_session.screen.palette[i] defaultColor:NSColor.labelColor];
    }
    return [self colorOf:v defaultColor:NSColor.labelColor];
}

- (NSColor *)bgOf:(TCell)c {
    TScreen *s = _session.screen;
    uint32_t v = c.bg;
    if (v == TCDefault) return [self colorOf:s.defaultBg defaultColor:NSColor.textBackgroundColor];
    if (v & TCPal) return [self colorOf:_session.screen.palette[v & 0xFF] defaultColor:NSColor.textBackgroundColor];
    return [self colorOf:v defaultColor:NSColor.textBackgroundColor];
}

#pragma mark Drawing

- (void)applyTheme {
    if (!_session) return;
    BOOL dark = [[self.effectiveAppearance bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]]
                 isEqualToString:NSAppearanceNameDarkAqua];
    if (dark == _lastDark) return;
    _lastDark = dark;
    uint32_t c[16], bg, fg;
    themeColors(dark, c, &bg, &fg);
    [_session.screen setPalette16:c];
    _session.screen.defaultBg = bg;
    _session.screen.defaultFg = fg;
}

- (void)viewDidChangeEffectiveAppearance {
    [super viewDidChangeEffectiveAppearance];
    [self applyTheme];
    self.needsDisplay = YES;
}

- (void)drawRect:(NSRect)dirty {
    TScreen *s = _session.screen;
    [self applyTheme];
    if (s.altScreen != _wasAlt || s.historyStart != _historyStart) [self terminalChanged];
    CGContextRef cg = NSGraphicsContext.currentContext.CGContext;
    if (s.inverse) {
        [NSColor.labelColor setFill];
        NSRectFill(dirty);
    } else {
        [[self bgOf:(TCell){0, TCDefault, TCDefault, 0}] setFill];
        NSRectFill(dirty);
    }

    NSUInteger history = self.visibleHistoryCount;
    NSUInteger first = (NSUInteger)MAX(0, floor(self.scrollY / _cellH));
    NSUInteger last = MIN(history + s.rows, (NSUInteger)ceil((self.scrollY + NSMaxY(dirty)) / _cellH) + 1);
    BOOL focused = self.window.firstResponder == self && self.window.isKeyWindow;
    CGContextSetTextMatrix(cg, CGAffineTransformMakeScale(1, -1));

    // selection underlay
    NSInteger aL, aC, bL, bC;
    [self selectionRange:&aL col:&aC endLine:&bL col2:&bC];
    if (aL >= 0) {
        [[NSColor.selectedTextBackgroundColor colorWithAlphaComponent:0.55] setFill];
        for (NSUInteger abs = first; abs < last; abs++) {
            NSInteger line = (NSInteger)abs;
            if (line < aL || line > bL) continue;
            NSInteger c0 = line == aL ? aC : 0, c1 = line == bL ? bC : (NSInteger)s.cols - 1;
            NSRectFillUsingOperation(NSMakeRect(8 + c0 * _cellW, 8 + abs * _cellH - self.scrollY,
                                                MAX(_cellW, (c1 - c0 + 1) * _cellW), _cellH), NSCompositingOperationSourceOver);
        }
    }

    TCell *scratch = calloc(s.cols, sizeof(TCell));
    for (NSUInteger abs = first; abs < last; abs++) {
        CGFloat top = 8 + abs * _cellH - self.scrollY;
        if (top + _cellH < NSMinY(dirty) || top > NSMaxY(dirty)) continue;
        NSUInteger n = 0;
        const TCell *cells;
        if (abs < history) {
            cells = [s historyCells:abs];
            n = [s historyLength:abs];
        } else {
            NSUInteger r = abs - history;
            for (NSUInteger c = 0; c < s.cols; c++) scratch[c] = [s cellAtRow:r col:c];
            cells = scratch;
            n = s.cols;
        }
        [self drawCells:cells count:n top:top cg:cg absolute:abs focused:focused];
    }
    free(scratch);

    if (_marked.length && focused) {
        CGFloat x = 8 + MIN(s.cursorCol, s.cols - 1) * _cellW;
        CGFloat y = 8 + (history + s.cursorRow) * _cellH - self.scrollY;
        NSAttributedString *as = [[NSAttributedString alloc] initWithString:_marked attributes:@{
            (id)kCTFontAttributeName: (__bridge id)_font,
            (id)kCTForegroundColorAttributeName: (__bridge id)NSColor.labelColor.CGColor,
            (id)kCTUnderlineStyleAttributeName: @(kCTUnderlineStyleSingle)}];
        CTLineRef l = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)as);
        CGContextSetTextPosition(cg, x, y + _ascent);
        CTLineDraw(l, cg);
        CFRelease(l);
    }

    if (s.bellCount != _lastBell) {
        _lastBell = s.bellCount;
        _flashUntil = [NSDate timeIntervalSinceReferenceDate] + 0.15;
    }
    if ([NSDate timeIntervalSinceReferenceDate] < _flashUntil) {
        [[NSColor.controlAccentColor colorWithAlphaComponent:0.18] setFill];
        NSRectFillUsingOperation(dirty, NSCompositingOperationSourceOver);
    }
    [self drawScrollIndicator];
}

// UTF-8 text of one cell
- (NSString *)textOfChar:(uint32_t)ch {
    char buf[4];
    NSInteger m = ch < 0x80 ? 1 : ch < 0x800 ? 2 : ch < 0x10000 ? 3 : 4;
    if (ch < 0x80) buf[0] = (char)ch;
    else if (ch < 0x800) { buf[0] = 0xC0 | (ch >> 6); buf[1] = 0x80 | (ch & 0x3F); }
    else if (ch < 0x10000) { buf[0] = 0xE0 | (ch >> 12); buf[1] = 0x80 | ((ch >> 6) & 0x3F); buf[2] = 0x80 | (ch & 0x3F); }
    else { buf[0] = 0xF0 | (ch >> 18); buf[1] = 0x80 | ((ch >> 12) & 0x3F); buf[2] = 0x80 | ((ch >> 6) & 0x3F); buf[3] = 0x80 | (ch & 0x3F); }
    return [[NSString alloc] initWithBytes:buf length:m encoding:NSUTF8StringEncoding] ?: @"?";
}

// Runs of same-styled cells, backgrounds first, then text, then underlines; the cursor over its cell.
- (void)drawCells:(const TCell *)cells count:(NSUInteger)n top:(CGFloat)top cg:(CGContextRef)cg absolute:(NSUInteger)absolute focused:(BOOL)focused {
    TScreen *s = _session.screen;
    NSUInteger history = self.visibleHistoryCount;
    NSUInteger curR = s.cursorRow, curC = s.cursorCol;
    BOOL cursorRow = s.cursorVisible && absolute == history + curR;
    for (NSUInteger i = 0; i < n;) {
        TCell c = cells[i];
        if (c.attrs & TFCont) { i++; continue; }
        NSUInteger j = i + 1;
        while (j < n && !(cells[j].attrs & TFCont) && cells[j].fg == c.fg && cells[j].bg == c.bg && cells[j].attrs == c.attrs) j++;
        CGFloat x = 8 + i * _cellW, w = (j - i) * _cellW;
        NSColor *bg = [self bgOf:c];
        if (![bg isEqual:[self bgOf:(TCell){0, TCDefault, TCDefault, 0}]]) {
            [bg setFill];
            NSRectFillUsingOperation(NSMakeRect(x, top, w, _cellH), NSCompositingOperationSourceOver);
        }
        NSAttributedString *as = [[NSAttributedString alloc] initWithString:[self textOfRange:cells from:i to:j]
                                                                 attributes:@{(id)kCTFontAttributeName: (__bridge id)((c.attrs & TFItalic) && _italicFont ? _italicFont : _font),
                                                                              (id)kCTForegroundColorAttributeName: (__bridge id)[self fgOf:c].CGColor}];
        CTLineRef l = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)as);
        CGContextSetTextPosition(cg, x, top + _ascent + 1);
        CTLineDraw(l, cg);
        CFRelease(l);
        NSColor *fg = [self fgOf:c];
        if (c.attrs & (TFUnderline | TFStrike)) {
            [fg setFill];
            CGFloat y = (c.attrs & TFStrike) ? top + _cellH / 2 : top + _ascent + 3;
            NSRectFillUsingOperation(NSMakeRect(x, y, w, 1), NSCompositingOperationSourceOver);
        }
        i = j;
    }
    if (_hoverLink && (NSInteger)absolute == _hoverLine && _hoverCols.length) {
        [NSColor.linkColor setFill];
        NSRectFillUsingOperation(NSMakeRect(8 + _hoverCols.location * _cellW, top + _ascent + 3, _hoverCols.length * _cellW, 1),
                                 NSCompositingOperationSourceOver);
    }
    // the cursor over what it covers (block when focused, a thin outline otherwise)
    if (cursorRow && curC < MIN(s.cols, n)) {
        CGFloat x = 8 + curC * _cellW;
        TCell under = cells[curC];
        if (focused) {
            [NSColor.controlAccentColor setFill];
            NSRectFillUsingOperation(NSMakeRect(x, top, _cellW * (under.attrs & TFWide ? 2 : 1), _cellH), NSCompositingOperationSourceOver);
            if (under.ch) {
                NSAttributedString *as = [[NSAttributedString alloc] initWithString:[self textOfChar:under.ch]
                                                                         attributes:@{(id)kCTFontAttributeName: (__bridge id)_font,
                                                                                      (id)kCTForegroundColorAttributeName: (__bridge id)NSColor.textBackgroundColor.CGColor}];
                CTLineRef l = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)as);
                CGContextSetTextPosition(cg, x, top + _ascent + 1);
                CTLineDraw(l, cg);
                CFRelease(l);
            }
        } else {
            [[NSColor.controlAccentColor colorWithAlphaComponent:0.9] setStroke];
            NSBezierPath *p = [NSBezierPath bezierPathWithRect:NSMakeRect(x + 0.5, top + 0.5, _cellW * (under.attrs & TFWide ? 2 : 1) - 1, _cellH - 1)];
            p.lineWidth = 1;
            [p stroke];
        }
    }
}

- (NSString *)textOfRange:(const TCell *)cells from:(NSUInteger)i to:(NSUInteger)j {
    NSMutableString *t = [NSMutableString string];
    char buf[4];
    for (NSUInteger k = i; k < j; k++) {
        if (cells[k].attrs & TFCont) continue;
        uint32_t ch = cells[k].ch ?: ' ';
        NSInteger m = ch < 0x80 ? 1 : ch < 0x800 ? 2 : ch < 0x10000 ? 3 : 4;
        if (ch < 0x80) buf[0] = (char)ch;
        else if (ch < 0x800) { buf[0] = 0xC0 | (ch >> 6); buf[1] = 0x80 | (ch & 0x3F); }
        else if (ch < 0x10000) { buf[0] = 0xE0 | (ch >> 12); buf[1] = 0x80 | ((ch >> 6) & 0x3F); buf[2] = 0x80 | (ch & 0x3F); }
        else { buf[0] = 0xF0 | (ch >> 18); buf[1] = 0x80 | ((ch >> 12) & 0x3F); buf[2] = 0x80 | ((ch >> 6) & 0x3F); buf[3] = 0x80 | (ch & 0x3F); }
        [t appendString:[[NSString alloc] initWithBytes:buf length:m encoding:NSUTF8StringEncoding] ?: @"?"];
    }
    return t;
}

#pragma mark Selection

- (void)selectionRange:(NSInteger *)aLine col:(NSInteger *)aCol endLine:(NSInteger *)bLine col2:(NSInteger *)bC {
    if (_aLine < 0 || (_aLine == _bLine && _aCol == _bCol)) { *aLine = *bLine = -1; return; }
    if (_aLine < _bLine || (_aLine == _bLine && _aCol <= _bCol)) {
        *aLine = _aLine; *aCol = _aCol; *bLine = _bLine; *bC = _bCol;
    } else {
        *aLine = _bLine; *aCol = _bCol; *bLine = _aLine; *bC = _aCol;
    }
}

- (NSString *)selectedText {
    NSInteger aL, aC, bL, bC;
    [self selectionRange:&aL col:&aC endLine:&bL col2:&bC];
    if (aL < 0) return @"";
    TScreen *s = _session.screen;
    NSUInteger history = self.visibleHistoryCount;
    NSMutableString *out = [NSMutableString string];
    for (NSInteger line = aL; line <= bL && out.length < (NSUInteger)1 << 20; line++) {
        NSInteger c0 = line == aL ? MAX(aC, 0) : 0;
        NSInteger c1 = line == bL ? bC : (NSInteger)s.cols - 1;
        if (line < 0) continue;
        NSMutableString *row = [NSMutableString string];
        for (NSInteger c = c0; c <= c1; c++) {
            TCell cell;
            if ((NSUInteger)line < history) {
                NSUInteger n = [s historyLength:line];
                NSUInteger idx = (NSUInteger)c;
                if (idx >= n) break;
                cell = [s historyCells:line][idx];
            } else {
                NSUInteger r = (NSUInteger)line - history;
                if (r >= s.rows || c >= (NSInteger)s.cols) break;
                cell = [s cellAtRow:r col:(NSUInteger)c];
            }
            if (cell.attrs & TFCont) continue;
            [row appendString:cell.ch ? [self textOfChar:cell.ch] : @" "];
        }
        if (out.length) [out appendString:@"\n"];
        [out appendString:row];
    }
    NSMutableString *clean = [NSMutableString string];
    for (NSString *row in [out componentsSeparatedByString:@"\n"]) {
        if (clean.length) [clean appendString:@"\n"];
        [clean appendString:[row stringByReplacingOccurrencesOfString:@"[ \t]+$" withString:@"" options:NSRegularExpressionSearch range:NSMakeRange(0, row.length)]];
    }
    return clean;
}

- (BOOL)hasSelection { return _aLine >= 0 && (_aLine != _bLine || _aCol != _bCol); }

#pragma mark Keys

- (void)write:(NSString *)s { [_session writeString:s]; }

- (BOOL)acceptsFirstResponder { return YES; }
- (BOOL)becomeFirstResponder { self.needsDisplay = YES; return YES; }
- (BOOL)resignFirstResponder { self.needsDisplay = YES; return YES; }

// AppKit tries menu equivalents before keyDown:. Claim only terminal control/function keys while
// focused; printable text remains with NSTextInputContext and Command shortcuts remain menus.
- (unichar)keyCharacter:(NSEvent *)e {
    NSString *ign = e.charactersIgnoringModifiers;
    if (ign.length) return [ign characterAtIndex:0];
    switch (e.keyCode) {
        case 36: case 76: return '\r';
        case 48: return '\t';
        case 51: return 0x7f;
        case 53: return 27;
        case 115: return NSHomeFunctionKey;
        case 119: return NSEndFunctionKey;
        case 116: return NSPageUpFunctionKey;
        case 121: return NSPageDownFunctionKey;
        case 117: return NSDeleteFunctionKey;
        case 122: return NSF1FunctionKey; case 120: return NSF2FunctionKey;
        case 99: return NSF3FunctionKey; case 118: return NSF4FunctionKey;
        case 96: return NSF5FunctionKey; case 97: return NSF6FunctionKey;
        case 98: return NSF7FunctionKey; case 100: return NSF8FunctionKey;
        case 101: return NSF9FunctionKey; case 109: return NSF10FunctionKey;
        case 103: return NSF11FunctionKey; case 111: return NSF12FunctionKey;
        case 114: return NSInsertFunctionKey;
        case 123: return NSLeftArrowFunctionKey; case 124: return NSRightArrowFunctionKey;
        case 125: return NSDownArrowFunctionKey; case 126: return NSUpArrowFunctionKey;
        default: return 0;
    }
}

- (BOOL)isTerminalKeyEvent:(NSEvent *)e {
    NSEventModifierFlags m = e.modifierFlags;
    if (m & NSEventModifierFlagCommand) return NO;
    NSString *characters = e.characters;
    NSString *ignoring = e.charactersIgnoringModifiers;
    if (e.keyCode == 8 && ([characters rangeOfString:@"\x03"].location != NSNotFound ||
                            [ignoring rangeOfString:@"\x03"].location != NSNotFound)) return YES;
    unichar k = [self keyCharacter:e];
    if (m & NSEventModifierFlagControl) return YES;
    if (k >= NSUpArrowFunctionKey && k <= NSF24FunctionKey) return YES;
    return k == '\r' || k == '\t' || k == 0x19 || k == 0x7f || k == 27;
}

- (BOOL)performKeyEquivalent:(NSEvent *)e {
    if (e.type != NSEventTypeKeyDown || !self.window || self.window.firstResponder != self) return NO;
    // ⌘K clears, as in Terminal and iTerm. No menu item carries it: the editor has no ⌘K of its own.
    NSEventModifierFlags m = e.modifierFlags & NSEventModifierFlagDeviceIndependentFlagsMask & ~(NSEventModifierFlagCapsLock | NSEventModifierFlagFunction | NSEventModifierFlagNumericPad);
    if (m == NSEventModifierFlagCommand && [e.charactersIgnoringModifiers.lowercaseString isEqualToString:@"k"]) { [self clear:nil]; return YES; }
    if (![self isTerminalKeyEvent:e]) return NO;
    NSData *d = [self bytesForEvent:e];
    if (!d.length) return NO;
    [_session writeData:d];
    return YES;
}

- (void)keyDown:(NSEvent *)e {
    if (e.modifierFlags & NSEventModifierFlagCommand) return; // app shortcuts never become PTY input
    if ([self isTerminalKeyEvent:e]) {
        NSData *d = [self bytesForEvent:e];
        if (d.length) { [_session writeData:d]; return; }
    }
    NSEventModifierFlags saved = _keyModifiers;
    _keyModifiers = e.modifierFlags;
    @try {
        if (![self.inputContext handleEvent:e]) {
            NSData *d = [self bytesForEvent:e];
            if (d.length) [_session writeData:d];
        }
    } @finally { _keyModifiers = saved; }
}

- (NSString *)cursorKey:(NSString *)letter modifiers:(NSEventModifierFlags)m {
    NSInteger modifier = 1 + ((m & NSEventModifierFlagShift) ? 1 : 0) +
                            ((m & NSEventModifierFlagOption) ? 2 : 0) + ((m & NSEventModifierFlagControl) ? 4 : 0);
    if (modifier > 1) return [NSString stringWithFormat:@"\x1b[1;%ld%@", (long)modifier, letter];
    return [(_session.screen.appCursorKeys ? @"\x1bO" : @"\x1b[") stringByAppendingString:letter];
}

- (NSString *)functionKey:(NSInteger)number modifiers:(NSEventModifierFlags)m {
    NSInteger modifier = 1 + ((m & NSEventModifierFlagShift) ? 1 : 0) +
                            ((m & NSEventModifierFlagOption) ? 2 : 0) + ((m & NSEventModifierFlagControl) ? 4 : 0);
    return modifier == 1 ? [NSString stringWithFormat:@"\x1b[%ld~", (long)number] :
                            [NSString stringWithFormat:@"\x1b[%ld;%ld~", (long)number, (long)modifier];
}

// Input methods can still issue text commands. Physical control/function keys are translated
// before the input context: Cocoa binds Ctrl+C/Z/U/W to noop:, Ctrl+D to deleteForward:, etc.
- (void)doCommandBySelector:(SEL)sel {
    NSString *s = nil;
    if (sel == @selector(insertNewline:) || sel == @selector(insertLineBreak:)) s = @"\r";
    else if (sel == @selector(deleteBackward:) || sel == @selector(deleteBackwardByDecomposingPreviousCharacter:)) s = @"\x7f";
    else if (sel == @selector(deleteForward:)) s = @"\x1b[3~";
    else if (sel == @selector(deleteWordBackward:)) s = @"\x17";
    else if (sel == @selector(deleteWordForward:)) s = @"\x1b" @"d";
    else if (sel == @selector(moveUp:) || sel == @selector(moveUpAndModifySelection:)) s = [self cursorKey:@"A" modifiers:_keyModifiers];
    else if (sel == @selector(moveDown:) || sel == @selector(moveDownAndModifySelection:)) s = [self cursorKey:@"B" modifiers:_keyModifiers];
    else if (sel == @selector(moveRight:) || sel == @selector(moveForward:) || sel == @selector(moveRightAndModifySelection:)) s = [self cursorKey:@"C" modifiers:_keyModifiers];
    else if (sel == @selector(moveLeft:) || sel == @selector(moveBackward:) || sel == @selector(moveLeftAndModifySelection:)) s = [self cursorKey:@"D" modifiers:_keyModifiers];
    else if (sel == @selector(moveWordLeft:) || sel == @selector(moveWordBackward:)) s = @"\x1b" @"b";
    else if (sel == @selector(moveWordRight:) || sel == @selector(moveWordForward:)) s = @"\x1b" @"f";
    else if (sel == @selector(moveToBeginningOfLine:) || sel == @selector(moveToBeginningOfParagraph:)) s = @"\x01";
    else if (sel == @selector(moveToEndOfLine:) || sel == @selector(moveToEndOfParagraph:)) s = @"\x05";
    else if (sel == @selector(moveToBeginningOfDocument:) || sel == @selector(scrollToBeginningOfDocument:)) s = [self cursorKey:@"H" modifiers:_keyModifiers];
    else if (sel == @selector(moveToEndOfDocument:) || sel == @selector(scrollToEndOfDocument:) || sel == @selector(moveToEndOfDocumentAndModifySelection:)) s = [self cursorKey:@"F" modifiers:_keyModifiers];
    else if (sel == @selector(deleteToBeginningOfLine:) || sel == @selector(deleteToBeginningOfParagraph:)) s = @"\x15";
    else if (sel == @selector(deleteToEndOfLine:) || sel == @selector(deleteToEndOfParagraph:)) s = @"\x0b";
    else if (sel == @selector(centerSelectionInVisibleArea:)) s = @"\x0c";
    else if (sel == @selector(pageUp:) || sel == @selector(scrollPageUp:) || sel == @selector(pageUpAndModifySelection:)) s = [self functionKey:5 modifiers:_keyModifiers];
    else if (sel == @selector(pageDown:) || sel == @selector(scrollPageDown:) || sel == @selector(pageDownAndModifySelection:)) s = [self functionKey:6 modifiers:_keyModifiers];
    else if (sel == @selector(insertTab:)) s = @"\t";
    else if (sel == @selector(insertBacktab:)) s = @"\x1b[Z";
    else if (sel == @selector(cancelOperation:)) s = @"\x1b";
    else if (sel == @selector(transpose:)) s = @"\x14";
    if (s) [_session writeString:s];
}

// Only terminal keys belong here. Printable/Option Unicode text goes through NSTextInputContext.
- (NSData *)bytesForEvent:(NSEvent *)e {
    NSEventModifierFlags m = e.modifierFlags;
    unichar k = [self keyCharacter:e];
    if (m & NSEventModifierFlagCommand) return nil;
    BOOL ctrl = (m & NSEventModifierFlagControl) != 0, alt = (m & NSEventModifierFlagOption) != 0;
    if (ctrl && k >= 1 && k <= 26) k = (unichar)('a' + k - 1); // Some layouts expose Ctrl+C as ETX in both character fields.
    if (_marked.length && !ctrl) return nil;                 // composition owns Return/arrows/Escape
    if (!k) return nil;
    NSString *s = nil;
    if (ctrl) {
        int control = -1;
        if (k >= 'a' && k <= 'z') control = k - 'a' + 1;
        else if (k >= '@' && k <= '_') control = k - '@';
        else if (k == ' ') control = 0;
        else if (k == '/') control = 31;
        else if (k == '?') control = 127;
        if (control >= 0) {
            uint8_t byte = (uint8_t)control;
            NSData *d = [NSData dataWithBytes:&byte length:1];
            if (!alt) return d;
            NSMutableData *meta = [NSMutableData dataWithBytes:"\x1b" length:1];
            [meta appendData:d]; return meta;
        }
    }
    switch (k) {
        case NSUpArrowFunctionKey: s = [self cursorKey:@"A" modifiers:m]; break;
        case NSDownArrowFunctionKey: s = [self cursorKey:@"B" modifiers:m]; break;
        case NSRightArrowFunctionKey: case NSLeftArrowFunctionKey:
            if (alt && !(m & (NSEventModifierFlagControl | NSEventModifierFlagShift))) s = k == NSLeftArrowFunctionKey ? @"\x1b" @"b" : @"\x1b" @"f";
            else s = [self cursorKey:k == NSLeftArrowFunctionKey ? @"D" : @"C" modifiers:m];
            break;
        case NSHomeFunctionKey: s = [self cursorKey:@"H" modifiers:m]; break;
        case NSEndFunctionKey: s = [self cursorKey:@"F" modifiers:m]; break;
        case NSDeleteFunctionKey:
            if (alt && !ctrl) s = @"\x1b" @"d";
            break;
        case 0x7f: s = alt ? @"\x17" : ctrl ? @"\x08" : @"\x7f"; break;
        case '\r': case 3: s = @"\r"; break;                 // Return / keypad Enter
        case '\t': case 0x19: s = (m & NSEventModifierFlagShift) ? @"\x1b[Z" : @"\t"; break;
        case 27: s = @"\x1b"; break;
        default: break;
    }
    NSInteger modifier = 1 + ((m & NSEventModifierFlagShift) ? 1 : 0) + (alt ? 2 : 0) + (ctrl ? 4 : 0);
    if (!s && k >= NSF1FunctionKey && k <= NSF4FunctionKey) {
        unichar letter = 'P' + k - NSF1FunctionKey;
        s = modifier == 1 ? [NSString stringWithFormat:@"\x1bO%C", letter] : [NSString stringWithFormat:@"\x1b[1;%ld%C", (long)modifier, letter];
    }
    if (!s) {
        NSInteger number = 0;
        switch (k) {
            case NSInsertFunctionKey: number = 2; break;
            case NSDeleteFunctionKey: number = 3; break;
            case NSPageUpFunctionKey: number = 5; break;
            case NSPageDownFunctionKey: number = 6; break;
            default:
                if (k >= NSF5FunctionKey && k <= NSF12FunctionKey) {
                    const NSInteger numbers[] = {15, 17, 18, 19, 20, 21, 23, 24};
                    number = numbers[k - NSF5FunctionKey];
                }
                break;
        }
        if (number) s = modifier == 1 ? [NSString stringWithFormat:@"\x1b[%ld~", (long)number] :
                                       [NSString stringWithFormat:@"\x1b[%ld;%ld~", (long)number, (long)modifier];
    }
    if (s) return [s dataUsingEncoding:NSUTF8StringEncoding];
    if (ctrl) return nil;                                    // an unmapped Ctrl key is not text input
    NSString *typed = e.characters;
    if (!typed.length) return nil;
    if (alt && typed.length == 1 && [typed characterAtIndex:0] < 0x80)
        return [[@"\x1b" stringByAppendingString:typed] dataUsingEncoding:NSUTF8StringEncoding];
    return [typed dataUsingEncoding:NSUTF8StringEncoding];
}

#pragma mark Mouse

- (void)updateTrackingAreas {
    [super updateTrackingAreas];
    if (_tracking) [self removeTrackingArea:_tracking];
    _tracking = [[NSTrackingArea alloc] initWithRect:NSZeroRect
                                             options:NSTrackingMouseMoved | NSTrackingActiveInKeyWindow | NSTrackingInVisibleRect
                                               owner:self userInfo:nil];
    [self addTrackingArea:_tracking];
}

- (NSUInteger)modifierBits:(NSEvent *)e {
    NSEventModifierFlags m = e.modifierFlags;
    return ((m & NSEventModifierFlagShift) ? 4 : 0) + ((m & NSEventModifierFlagOption) ? 8 : 0) + ((m & NSEventModifierFlagControl) ? 16 : 0);
}

- (BOOL)appWantsMouse { return _session.screen.mouseMode != TMouseOff && !_session.exited; }

- (NSInteger)lineAtPoint:(NSPoint)p { return (NSInteger)floor((p.y + self.scrollY - 8) / _cellH); }
- (NSInteger)colAtPoint:(NSPoint)p { return (NSInteger)MAX(0, floor((p.x - 8) / _cellW)); }

- (void)sendMouse:(NSInteger)code at:(NSPoint)p release:(BOOL)release event:(NSEvent *)e {
    NSInteger col = [self colAtPoint:p] + 1, row = [self lineAtPoint:p] - (NSInteger)self.visibleHistoryCount + 1;
    if (row < 1) return;
    [self write:[NSString stringWithFormat:@"\x1b[<%ld;%ld;%ld%c", (long)(code + (NSInteger)[self modifierBits:e]), (long)col, (long)row, release ? 'm' : 'M']];
}

- (void)canvasMouseDown:(NSEvent *)e {
    [self.window makeFirstResponder:self];
    NSPoint p = [self convertPoint:e.locationInWindow fromView:nil];
    _pressPoint = p;
    // ⌘-click opens what is under it, even in a program that takes the mouse (vim, less, htop).
    if (e.clickCount == 1 && (e.modifierFlags & NSEventModifierFlagCommand)) {
        FTTerminalLink *link = [self linkAtPoint:p];
        if (link) { [self openLink:link]; _pressPoint = NSMakePoint(-1e6, -1e6); return; }
    }
    if ([self appWantsMouse]) { [self sendMouse:e.clickCount == 2 ? 1 : 0 at:p release:NO event:e]; return; }
    _aLine = _bLine = [self lineAtPoint:p];
    _aCol = _bCol = [self colAtPoint:p];
    if (e.clickCount == 2) [self extendWordSelection];
    else if (e.clickCount >= 3) _bCol = (NSInteger)_session.screen.cols - 1;
    _dragging = YES;
    self.needsDisplay = YES;
}

// One cell of the scrollable text (history lines first, then screen rows).
- (TCell)absCell:(NSInteger)line col:(NSInteger)col {
    TScreen *s = _session.screen;
    NSUInteger history = self.visibleHistoryCount;
    if (line < 0 || col < 0) return (TCell){0, 0, 0, 0};
    if ((NSUInteger)line < history) {
        NSUInteger n = [s historyLength:line];
        return (NSUInteger)col < n ? [s historyCells:line][(NSUInteger)col] : (TCell){0, 0, 0, 0};
    }
    NSUInteger r = (NSUInteger)line - history;
    return r < s.rows && (NSUInteger)col < s.cols ? [s cellAtRow:r col:(NSUInteger)col] : (TCell){0, 0, 0, 0};
}

// Double click: the run of non-blank cells around the anchor.
- (void)extendWordSelection {
    NSInteger line = _aLine, col = _aCol;
    TCell at = [self absCell:line col:col];
    if (!at.ch) { _aCol = _bCol = col; return; }
    BOOL wide = at.ch >= 0x80;
    NSInteger a = col, b = col;
    while (a > 0) {
        TCell p1 = [self absCell:line col:a - 1];
        if (!p1.ch || p1.ch == ' ' || (p1.attrs & TFCont)) break;
        if (!wide && p1.ch >= 0x80) break;
        a--;
    }
    while (b < (NSInteger)_session.screen.cols - 1) {
        TCell p2 = [self absCell:line col:b + 1];
        if (!p2.ch || p2.ch == ' ' || (p2.attrs & TFCont)) break;
        if (!wide && p2.ch >= 0x80) break;
        b++;
    }
    _aCol = a;
    _bCol = b;
}

- (void)canvasMouseDragged:(NSEvent *)e {
    NSPoint p = [self convertPoint:e.locationInWindow fromView:nil];
    if ([self appWantsMouse]) { [self sendMouse:32 at:p release:NO event:e]; return; }
    if (!_dragging) return;
    _dragPoint = p;
    [self dragSelectTo:p];
    CGFloat over = p.y < 0 ? p.y : (p.y > self.bounds.size.height ? p.y - self.bounds.size.height : 0);
    if (over) {
        self.scrollY += (over < 0 ? -1 : 1) * _cellH * MIN(5, 1 + fabs(over) / 30);
        if (!_autoscroll) {
            __weak typeof(self) weakSelf = self;
            _autoscroll = [NSTimer scheduledTimerWithTimeInterval:0.06 repeats:YES block:^(NSTimer *t) {
                typeof(self) me = weakSelf;
                if (!me || !(NSEvent.pressedMouseButtons & 1)) { [t invalidate]; if (me) me->_autoscroll = nil; return; }
                [me dragSelectTo:me->_dragPoint];
            }];
        }
    } else if (_autoscroll) {
        [_autoscroll invalidate];
        _autoscroll = nil;
    }
}

- (void)dragSelectTo:(NSPoint)p {
    _bLine = [self lineAtPoint:p];
    _bCol = [self colAtPoint:p];
    self.needsDisplay = YES;
}

- (void)mouseUp:(NSEvent *)e {
    [_autoscroll invalidate];
    _autoscroll = nil;
    NSPoint p = [self convertPoint:e.locationInWindow fromView:nil];
    if ([self appWantsMouse]) { [self sendMouse:0 at:p release:YES event:e]; return; }
    _dragging = NO;
}

- (void)scrollWheel:(NSEvent *)e {
    if ([self appWantsMouse]) {
        CGFloat dy = e.scrollingDeltaY;
        if (!dy) return;
        NSInteger clicks = (NSInteger)MAX(1, round(fabs(dy) / ([e hasPreciseScrollingDeltas] ? 4 : 1)));
        NSPoint p = [self convertPoint:e.locationInWindow fromView:nil];
        for (NSInteger i = 0; i < MIN(clicks, (NSInteger)10); i++) [self sendMouse:dy < 0 ? 64 : 65 at:p release:NO event:e];
        return;
    }
    [super scrollWheel:e];
}

- (void)mouseMoved:(NSEvent *)e {
    NSPoint p = [self convertPoint:e.locationInWindow fromView:nil];
    _lastMouse = p;
    [self updateHover:(e.modifierFlags & NSEventModifierFlagCommand) != 0];
    if ([self appWantsMouse] && _session.screen.mouseMode == TMouseAny) [self sendMouse:32 at:p release:NO event:e];
}

// Links show (underline, pointing hand) only while ⌘ is held, as in Terminal and iTerm: a plain
// click is for selecting text and never sends the reader off to a browser.
- (void)flagsChanged:(NSEvent *)e {
    [super flagsChanged:e];
    NSPoint p = [self convertPoint:[self.window mouseLocationOutsideOfEventStream] fromView:nil];
    if (!NSPointInRect(p, self.visibleRect)) return;
    _lastMouse = p;
    [self updateHover:(e.modifierFlags & NSEventModifierFlagCommand) != 0];
}

- (void)updateHover:(BOOL)command {
    FTTerminalLink *link = command ? [self linkAtPoint:_lastMouse] : nil;
    NSInteger line = link ? [self lineAtPoint:_lastMouse] : -1;
    BOOL same = (link == nil && _hoverLink == nil) ||
                (link && _hoverLink && line == _hoverLine && NSEqualRanges(link.range, _hoverLink.range));
    if (same) return;
    _hoverLink = link;
    _hoverLine = line;
    _hoverCols = link ? [self columnsOfRange:link.range line:line] : NSMakeRange(0, 0);
    self.needsDisplay = YES;
    [self.window invalidateCursorRectsForView:self];
}

- (void)mouseExited:(NSEvent *)e {
    if (_hoverLink) { _hoverLink = nil; _hoverLine = -1; self.needsDisplay = YES; [self.window invalidateCursorRectsForView:self]; }
}

- (void)resetCursorRects {
    [self addCursorRect:self.bounds cursor:_hoverLink ? NSCursor.pointingHandCursor : NSCursor.IBeamCursor];
}

#pragma mark Links

// One line's text, and for each UTF-16 unit the cell it came from (wide characters take two cells,
// characters outside the BMP two units), so a match maps back to columns exactly.
- (NSString *)textOfLine:(NSInteger)line columns:(NSMutableData *)cols {
    TScreen *s = _session.screen;
    NSUInteger history = self.visibleHistoryCount;
    NSUInteger n;
    if (line < 0) return @"";
    if ((NSUInteger)line < history) n = [s historyLength:(NSUInteger)line];
    else if ((NSUInteger)line - history < s.rows) n = s.cols;
    else return @"";
    NSMutableString *t = [NSMutableString string];
    for (NSUInteger c = 0; c < n && c < 4096; c++) {
        TCell cell = [self absCell:line col:(NSInteger)c];
        if (cell.attrs & TFCont) continue;
        NSString *ch = cell.ch ? [self textOfChar:cell.ch] : @" ";
        for (NSUInteger k = 0; k < ch.length; k++) [cols appendBytes:&c length:sizeof c];
        [t appendString:ch];
    }
    return t;
}

- (NSRange)columnsOfRange:(NSRange)r line:(NSInteger)line {
    NSMutableData *cols = [NSMutableData data];
    NSString *t = [self textOfLine:line columns:cols];
    if (!r.length || NSMaxRange(r) > t.length) return NSMakeRange(0, 0);
    const NSUInteger *c = cols.bytes;
    NSUInteger first = c[r.location], last = c[NSMaxRange(r) - 1];
    TCell end = [self absCell:line col:(NSInteger)last];
    return NSMakeRange(first, last - first + ((end.attrs & TFWide) ? 2 : 1));
}

- (NSString *)workingDirectory {
    NSString *cwd = _session.screen.cwd;
    return cwd.length ? cwd : (_session.directory ?: NSHomeDirectory());
}

- (FTTerminalLink *)linkAtPoint:(NSPoint)p {
    NSInteger line = [self lineAtPoint:p], col = [self colAtPoint:p];
    NSMutableData *cols = [NSMutableData data];
    NSString *t = [self textOfLine:line columns:cols];
    if (!t.length) return nil;
    const NSUInteger *c = cols.bytes;
    NSUInteger unit = NSNotFound;
    for (NSUInteger i = 0; i < t.length; i++) if ((NSInteger)c[i] == col) { unit = i; break; }
    if (unit == NSNotFound) return nil;
    for (FTTerminalLink *l in [TerminalView linksInText:t directory:self.workingDirectory])
        if (NSLocationInRange(unit, l.range)) return l;
    return nil;
}

- (void)openLink:(FTTerminalLink *)l {
    if (l.path && _onOpenPath) { _onOpenPath(l.path, l.line, l.column); return; }
    NSURL *u = l.url ?: (l.path ? [NSURL fileURLWithPath:l.path] : nil);
    if (u) [NSWorkspace.sharedWorkspace openURL:u];
}

// Web addresses through the system's detector (with a scheme or host, so "v1.2" isn't one); then
// runs of path characters that name something on disk, with a trailing ":12" or ":12:5" kept
// apart as the place to open. Quotes, brackets and trailing punctuation are not part of a path.
+ (NSArray<FTTerminalLink *> *)linksInText:(NSString *)text directory:(NSString *)directory {
    NSMutableArray<FTTerminalLink *> *out = [NSMutableArray array];
    if (!text.length || text.length > 20000) return out;
    static NSDataDetector *detector;
    static NSRegularExpression *pathRun, *place;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        detector = [[NSDataDetector alloc] initWithTypes:NSTextCheckingTypeLink error:nil];
        pathRun = [NSRegularExpression regularExpressionWithPattern:@"[^\\s\"'`()<>\\[\\]{}|,;]+" options:0 error:nil];
        place = [NSRegularExpression regularExpressionWithPattern:@":(\\d+)(?::(\\d+))?$" options:0 error:nil];
    });
    for (NSTextCheckingResult *m in [detector matchesInString:text options:0 range:NSMakeRange(0, text.length)]) {
        NSString *raw = [text substringWithRange:m.range];
        NSURL *u = m.URL;
        BOOL explicit = [raw rangeOfString:@"://"].location != NSNotFound || [raw.lowercaseString hasPrefix:@"mailto:"] ||
                        [raw.lowercaseString hasPrefix:@"www."];
        if (!u || u.isFileURL || !explicit) continue;
        FTTerminalLink *l = [FTTerminalLink new];
        l.range = m.range;
        l.url = u;
        [out addObject:l];
    }
    NSFileManager *fm = NSFileManager.defaultManager;
    for (NSTextCheckingResult *m in [pathRun matchesInString:text options:0 range:NSMakeRange(0, text.length)]) {
        NSRange r = m.range;
        BOOL taken = NO;
        for (FTTerminalLink *l in out) if (NSIntersectionRange(l.range, r).length) { taken = YES; break; }
        if (taken) continue;
        NSString *word = [text substringWithRange:r];
        // "file.c:12:5:" from a compiler, "notes.md." at the end of a sentence
        while (word.length && [@".:" rangeOfString:[word substringFromIndex:word.length - 1]].location != NSNotFound &&
               ![word hasSuffix:@".."] && ![word isEqualToString:@"."]) {
            NSTextCheckingResult *pl = [place firstMatchInString:word options:0 range:NSMakeRange(0, word.length)];
            if (pl && NSMaxRange(pl.range) == word.length) break;
            word = [word substringToIndex:word.length - 1];
        }
        NSUInteger line = 0, column = 0;
        NSTextCheckingResult *pl = [place firstMatchInString:word options:0 range:NSMakeRange(0, word.length)];
        NSString *name = word;
        if (pl) {
            line = (NSUInteger)[word substringWithRange:[pl rangeAtIndex:1]].integerValue;
            if ([pl rangeAtIndex:2].location != NSNotFound) column = (NSUInteger)[word substringWithRange:[pl rangeAtIndex:2]].integerValue;
            name = [word substringToIndex:pl.range.location];
        }
        if ([name hasPrefix:@"file://"]) name = [NSURL URLWithString:name].path ?: name;
        // "/", "~/", "..": too common in prompts and prose to be what was meant
        if (name.length < 2 || [@[@"~/", @"./", @"..", @"../", @"//"] containsObject:name]) continue;
        // a bare word ("make", "done") is never taken for a file: it needs a slash or an extension
        if ([name rangeOfString:@"/"].location == NSNotFound && name.pathExtension.length == 0) continue;
        NSString *full = [name hasPrefix:@"~"] ? name.stringByExpandingTildeInPath
                       : [name hasPrefix:@"/"] ? name
                       : directory.length ? [directory stringByAppendingPathComponent:name] : nil;
        full = full.stringByStandardizingPath;
        if (!full.length || ![fm fileExistsAtPath:full]) continue;
        FTTerminalLink *l = [FTTerminalLink new];
        l.range = NSMakeRange(r.location, word.length);
        l.path = full;
        l.line = line;
        l.column = column;
        [out addObject:l];
    }
    [out sortUsingComparator:^NSComparisonResult(FTTerminalLink *a, FTTerminalLink *b) {
        return a.range.location < b.range.location ? NSOrderedAscending : a.range.location > b.range.location ? NSOrderedDescending : NSOrderedSame;
    }];
    return out;
}

- (NSMenu *)menuForEvent:(NSEvent *)e {
    NSMenu *m = [[NSMenu alloc] initWithTitle:@""];
    NSMenuItem *copy = [[NSMenuItem alloc] initWithTitle:FTL(@"Copy") action:@selector(copy:) keyEquivalent:@""];
    copy.target = self;
    NSMenuItem *paste = [[NSMenuItem alloc] initWithTitle:FTL(@"Paste") action:@selector(paste:) keyEquivalent:@""];
    paste.target = self;
    NSMenuItem *all = [[NSMenuItem alloc] initWithTitle:FTL(@"Select All") action:@selector(selectAll:) keyEquivalent:@""];
    all.target = self;
    NSMenuItem *clear = [[NSMenuItem alloc] initWithTitle:FTL(@"Clear") action:@selector(clear:) keyEquivalent:@"k"];   // shown; handled in performKeyEquivalent:
    clear.target = self;
    [m addItem:copy];
    [m addItem:paste];
    [m addItem:[NSMenuItem separatorItem]];
    [m addItem:all];
    [m addItem:clear];
    return m;
}

#pragma mark Commands (menu targets)

- (void)copy:(id)sender {
    NSString *s = self.selectedText;
    if (!s.length) {                                          // no selection: ⌘C means interrupt
        [_session writeData:[@"\x03" dataUsingEncoding:NSUTF8StringEncoding]];
        return;
    }
    [NSPasteboard.generalPasteboard clearContents];
    [NSPasteboard.generalPasteboard setString:s forType:NSPasteboardTypeString];
}

- (void)paste:(id)sender {
    // Files copied in Finder (or the file tree) paste as their quoted paths, not their bare names.
    NSString *s = [TerminalView quotedPathsOn:NSPasteboard.generalPasteboard] ?: [NSPasteboard.generalPasteboard stringForType:NSPasteboardTypeString];
    if (!s.length) return;
    s = [[s stringByReplacingOccurrencesOfString:@"\r\n" withString:@"\n"] stringByReplacingOccurrencesOfString:@"\r" withString:@"\n"];
    s = [s stringByReplacingOccurrencesOfString:@"\n" withString:@"\r"];
    if (_session.screen.bracketedPaste) s = [NSString stringWithFormat:@"\x1b[200~%@\x1b[201~", s];
    [_session writeString:s];
}

- (void)selectAll:(id)sender {
    _aLine = 0;
    _aCol = 0;
    _bLine = (NSInteger)(self.visibleHistoryCount + [_session.screen rows]) - 1;
    _bCol = (NSInteger)_session.screen.cols - 1;
    self.needsDisplay = YES;
}

- (void)clear:(id)sender {
    TScreen *s = _session.screen;
    [s clearScrollback];
    [s cursorToRow:0 col:0 origin:NO];
    [s eraseInDisplay:2];
    _aLine = _bLine = -1;
    _followBottom = YES;
    self.scrollY = 0;
    self.needsDisplay = YES;
}

- (BOOL)validateMenuItem:(NSMenuItem *)item {
    if (item.action == @selector(copy:)) return YES;          // without a selection it interrupts
    if (item.action == @selector(paste:))
        return [NSPasteboard.generalPasteboard stringForType:NSPasteboardTypeString].length > 0 || [TerminalView quotedPathsOn:NSPasteboard.generalPasteboard];
    return YES;
}

#pragma mark Files dropped or pasted

// A path the shell reads back as one word: left alone when it is plain, else in single quotes.
+ (NSString *)shellQuoted:(NSString *)path {
    static NSCharacterSet *unsafe;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        unsafe = [[NSCharacterSet characterSetWithCharactersInString:
                   @"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-./+@%:,=~"] invertedSet];
    });
    if (path.length && [path rangeOfCharacterFromSet:unsafe].location == NSNotFound && ![path hasPrefix:@"~"]) return path;
    return [NSString stringWithFormat:@"'%@'", [path stringByReplacingOccurrencesOfString:@"'" withString:@"'\\''"]];
}

// The pasteboard's files as quoted paths separated by spaces, with a trailing space so the next
// argument can follow; nil when it holds no files.
+ (NSString *)quotedPathsOn:(NSPasteboard *)pb {
    NSArray<NSURL *> *urls = [pb readObjectsForClasses:@[NSURL.class] options:@{NSPasteboardURLReadingFileURLsOnlyKey: @YES}];
    if (!urls.count) return nil;
    NSMutableArray *words = [NSMutableArray array];
    for (NSURL *u in urls) [words addObject:[self shellQuoted:u.path]];
    return [[words componentsJoinedByString:@" "] stringByAppendingString:@" "];
}

- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)info {
    return [TerminalView quotedPathsOn:info.draggingPasteboard] ? NSDragOperationCopy : NSDragOperationNone;
}
- (NSDragOperation)draggingUpdated:(id<NSDraggingInfo>)info { return [self draggingEntered:info]; }
- (BOOL)performDragOperation:(id<NSDraggingInfo>)info {
    NSString *s = [TerminalView quotedPathsOn:info.draggingPasteboard];
    if (!s) return NO;
    [_session writeString:s];
    [self.window makeFirstResponder:self];
    return YES;
}

#pragma mark NSTextInputClient

- (void)insertText:(id)string replacementRange:(NSRange)rr {
    NSString *s = [string isKindOfClass:NSAttributedString.class] ? [(NSAttributedString *)string string] : string;
    _marked = nil;
    s = [[s stringByReplacingOccurrencesOfString:@"\r\n" withString:@"\r"] stringByReplacingOccurrencesOfString:@"\n" withString:@"\r"];
    [_session writeString:s];
    self.needsDisplay = YES;
}

- (void)setMarkedText:(id)string selectedRange:(NSRange)sel replacementRange:(NSRange)rr {
    _marked = [string isKindOfClass:NSAttributedString.class] ? [(NSAttributedString *)string string] : string;
    _markedSel = sel;
    self.needsDisplay = YES;
}

- (void)unmarkText { _marked = nil; self.needsDisplay = YES; }
- (BOOL)hasMarkedText { return _marked.length > 0; }
- (NSRange)markedRange { return _marked.length ? NSMakeRange(0, _marked.length) : NSMakeRange(NSNotFound, 0); }
- (NSRange)selectedRange { return NSMakeRange(0, 0); }

- (NSArray<NSAttributedStringKey> *)validAttributesForMarkedText { return @[]; }

- (NSAttributedString *)attributedSubstringForProposedRange:(NSRange)r actualRange:(NSRangePointer)actual {
    NSString *s = self.selectedText;
    if (!s.length || r.location > s.length) return nil;
    NSRange clipped = NSIntersectionRange(r, NSMakeRange(0, s.length));
    if (actual) *actual = clipped;
    return [[NSAttributedString alloc] initWithString:[s substringWithRange:clipped]];
}

- (NSRect)firstRectForCharacterRange:(NSRange)r actualRange:(NSRangePointer)actual {
    TScreen *s = _session.screen;
    NSUInteger history = self.visibleHistoryCount;
    NSRect local = NSMakeRect(8 + s.cursorCol * _cellW, 8 + (history + s.cursorRow) * _cellH - self.scrollY, _cellW, _cellH);
    if (actual) *actual = r;
    return [self.window convertRectToScreen:[self convertRect:local toView:nil]];
}

- (NSUInteger)characterIndexForPoint:(NSPoint)p { return 0; }

@end
