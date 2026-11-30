#import "Markdown.h"

@implementation MDBlock
- (instancetype)init {
    if ((self = [super init])) { _children = [NSMutableArray array]; _task = -1; _start = 1; _tight = YES; }
    return self;
}
@end

@implementation MDDocument
- (NSArray<MDInline *> *)inlines:(NSString *)s { return MDParseInline(s ?: @"", _refs); }
@end

#pragma mark Line helpers (tabs are expanded before parsing)

static NSUInteger indentOf(NSString *s) {
    NSUInteger i = 0, n = s.length;
    while (i < n && [s characterAtIndex:i] == ' ') i++;
    return i;
}
static BOOL isBlank(NSString *s) { return indentOf(s) == s.length; }
static NSString *trim(NSString *s) { return [s stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet]; }
static NSString *stripIndent(NSString *s, NSUInteger n) { return [s substringFromIndex:MIN(n, indentOf(s))]; }

static NSString *expandTabs(NSString *line) {
    if ([line rangeOfString:@"\t"].location == NSNotFound) return line;
    NSMutableString *out = [NSMutableString string];
    NSUInteger col = 0;
    for (NSUInteger i = 0; i < line.length; i++) {
        unichar c = [line characterAtIndex:i];
        if (c == '\t') { NSUInteger k = 4 - col % 4; for (NSUInteger j = 0; j < k; j++) [out appendString:@" "]; col += k; }
        else { [out appendFormat:@"%C", c]; col++; }
    }
    return out;
}

static BOOL allChars(NSString *t, unichar c) {
    if (!t.length) return NO;
    for (NSUInteger i = 0; i < t.length; i++) if ([t characterAtIndex:i] != c) return NO;
    return YES;
}

static BOOL isRule(NSString *l) {
    if (indentOf(l) > 3) return NO;
    unichar ch = 0; NSUInteger n = 0;
    for (NSUInteger i = 0; i < l.length; i++) {
        unichar c = [l characterAtIndex:i];
        if (c == ' ') continue;
        if (!ch && (c == '-' || c == '*' || c == '_')) ch = c;
        if (c != ch) return NO;
        n++;
    }
    return n >= 3;
}

static NSInteger atxLevel(NSString *l, NSString **content) {
    NSUInteger i = indentOf(l), n = l.length, h = 0;
    if (i > 3) return 0;
    while (i + h < n && [l characterAtIndex:i + h] == '#') h++;
    if (!h || h > 6 || (i + h < n && [l characterAtIndex:i + h] != ' ')) return 0;
    NSString *c = trim([l substringFromIndex:i + h]);
    NSUInteger e = c.length;
    while (e > 0 && [c characterAtIndex:e - 1] == '#') e--;
    if (e == 0) c = @"";
    else if (e < c.length && [c characterAtIndex:e - 1] == ' ') c = trim([c substringToIndex:e]);
    *content = c;
    return h;
}

static BOOL fenceOpen(NSString *l, unichar *fc, NSUInteger *flen, NSUInteger *find, NSString **info) {
    NSUInteger i = indentOf(l), n = l.length, k = 0;
    if (i > 3 || i >= n) return NO;
    unichar c = [l characterAtIndex:i];
    if (c != '`' && c != '~') return NO;
    while (i + k < n && [l characterAtIndex:i + k] == c) k++;
    if (k < 3) return NO;
    NSString *rest = trim([l substringFromIndex:i + k]);
    if (c == '`' && [rest rangeOfString:@"`"].location != NSNotFound) return NO;
    *fc = c; *flen = k; *find = i;
    *info = [rest componentsSeparatedByString:@" "].firstObject ?: @"";
    return YES;
}

static BOOL fenceClose(NSString *l, unichar fc, NSUInteger flen) {
    NSUInteger i = indentOf(l), n = l.length, k = 0;
    if (i > 3) return NO;
    while (i + k < n && [l characterAtIndex:i + k] == fc) k++;
    return k >= flen && isBlank([l substringFromIndex:i + k]);
}

static BOOL quotePrefix(NSString *l) {
    NSUInteger i = indentOf(l);
    return i <= 3 && i < l.length && [l characterAtIndex:i] == '>';
}
static NSString *stripQuote(NSString *l) {
    NSUInteger i = indentOf(l) + 1;
    if (i < l.length && [l characterAtIndex:i] == ' ') i++;
    return [l substringFromIndex:MIN(i, l.length)];
}

// task: -1 for an ordinary marker; for a bare task box ("[ ] x" with no "- " in front, bullet '[')
// it is the box's state, 0 or 1.
typedef struct { BOOL ordered; unichar bullet; NSInteger num; NSUInteger contentCol; BOOL empty; NSInteger task; } MDMarker;

// "[ ]", "[]", "[x]" or "[X]" at i, followed by a space or the end of the line. Returns the index
// just past the "]" (0 when there is no box) and the state in *done.
static NSUInteger taskBoxAt(NSString *l, NSUInteger i, BOOL *done) {
    NSUInteger n = l.length;
    if (i >= n || [l characterAtIndex:i] != '[') return 0;
    NSUInteger close = i + 1 < n && [l characterAtIndex:i + 1] == ']' ? i + 1
                     : i + 2 < n && [l characterAtIndex:i + 2] == ']' ? i + 2 : 0;
    if (!close) return 0;
    unichar s = close == i + 2 ? [l characterAtIndex:i + 1] : ' ';
    if (s != ' ' && s != 'x' && s != 'X') return 0;
    if (close + 1 < n && [l characterAtIndex:close + 1] != ' ') return 0;
    if (done) *done = s != ' ';
    return close + 1;
}

static BOOL listMarker(NSString *l, MDMarker *m) {
    NSUInteger i = indentOf(l), n = l.length, j;
    if (i > 3 || i >= n) return NO;
    unichar c = [l characterAtIndex:i];
    m->task = -1;
    BOOL done = NO;
    NSUInteger box = taskBoxAt(l, i, &done);
    // A task box on its own, without "- " in front: written that way often enough to be meant as one.
    // It needs the space after it: "[x]" alone on a line is a shortcut link to a "[x]: …" reference.
    if (box && box < n) { m->ordered = NO; m->bullet = '['; m->num = 1; m->task = done; j = box; }
    else if (c == '-' || c == '*' || c == '+') { m->ordered = NO; m->bullet = c; m->num = 1; j = i + 1; }
    else if (c >= '0' && c <= '9') {
        NSInteger v = 0; j = i;
        while (j < n && j - i < 9 && [l characterAtIndex:j] >= '0' && [l characterAtIndex:j] <= '9') v = v * 10 + ([l characterAtIndex:j++] - '0');
        if (j >= n || ([l characterAtIndex:j] != '.' && [l characterAtIndex:j] != ')')) return NO;
        m->ordered = YES; m->bullet = [l characterAtIndex:j]; m->num = v; j++;
    } else return NO;
    if (j < n && [l characterAtIndex:j] != ' ') return NO;
    NSUInteger sp = 0;
    while (j + sp < n && [l characterAtIndex:j + sp] == ' ') sp++;
    m->empty = j + sp >= n;
    m->contentCol = (m->empty || sp > 4) ? j + 1 : j + sp;
    return YES;
}

static NSSet *blockTags(void) {
    static NSSet *s;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        s = [NSSet setWithArray:[@"address article aside blockquote body center details dialog dd div dl dt fieldset figcaption figure footer form h1 h2 h3 h4 h5 h6 header hr html iframe legend li main menu nav ol p picture pre section summary table tbody td tfoot th thead tr ul video audio script style textarea" componentsSeparatedByString:@" "]];
    });
    return s;
}

// Returns the tag name (lowercase) when the line starts an HTML block, "!--" for comments, else nil.
static NSString *htmlBlockStart(NSString *l) {
    NSUInteger i = indentOf(l);
    if (i > 3) return nil;
    NSString *t = [l substringFromIndex:i];
    if (![t hasPrefix:@"<"]) return nil;
    if ([t hasPrefix:@"<!--"]) return @"!--";
    NSUInteger k = 1, n = t.length;
    if (k < n && [t characterAtIndex:k] == '/') k++;
    NSUInteger s = k;
    while (k < n && [NSCharacterSet.alphanumericCharacterSet characterIsMember:[t characterAtIndex:k]]) k++;
    if (k == s) return nil;
    if (k < n) { unichar c = [t characterAtIndex:k]; if (c != ' ' && c != '>' && c != '/') return nil; }
    NSString *name = [t substringWithRange:NSMakeRange(s, k - s)].lowercaseString;
    return [blockTags() containsObject:name] ? name : nil;
}

static NSArray<NSString *> *splitRow(NSString *l) {
    NSString *t = trim(l);
    if ([t hasPrefix:@"|"]) t = [t substringFromIndex:1];
    if ([t hasSuffix:@"|"] && ![t hasSuffix:@"\\|"]) t = [t substringToIndex:t.length - 1];
    NSMutableArray *cells = [NSMutableArray array];
    NSMutableString *cur = [NSMutableString string];
    for (NSUInteger i = 0; i < t.length; i++) {
        unichar c = [t characterAtIndex:i];
        if (c == '\\' && i + 1 < t.length && [t characterAtIndex:i + 1] == '|') { [cur appendString:@"\\|"]; i++; continue; }
        if (c == '|') { [cells addObject:trim(cur)]; cur = [NSMutableString string]; continue; }
        [cur appendFormat:@"%C", c];
    }
    [cells addObject:trim(cur)];
    return cells;
}

static NSArray<NSNumber *> *delimRow(NSString *l, NSUInteger cols) {
    if (!cols || [l rangeOfString:@"-"].location == NSNotFound) return nil;
    NSArray *cells = splitRow(l);
    if (cells.count != cols) return nil;
    NSMutableArray *al = [NSMutableArray array];
    for (NSString *c in cells) {
        if (!c.length) return nil;
        BOOL left = [c hasPrefix:@":"], right = [c hasSuffix:@":"];
        NSString *mid = [c substringWithRange:NSMakeRange(left, c.length - left - (right && c.length > 1))];
        if (!allChars(mid, '-')) return nil;
        [al addObject:@(left && right ? MDAlignCenter : right ? MDAlignRight : left ? MDAlignLeft : MDAlignNone)];
    }
    return al;
}

#pragma mark Block parser

static MDBlock *blk(MDBlockType t, NSUInteger line) { MDBlock *b = [MDBlock new]; b.type = t; b.line = line; return b; }

// Lines that may interrupt a paragraph.
static BOOL startsBlock(NSString *l) {
    unichar fc; NSUInteger fl, fi; NSString *info, *hc; MDMarker m;
    if (fenceOpen(l, &fc, &fl, &fi, &info) || atxLevel(l, &hc) || quotePrefix(l) || isRule(l) || htmlBlockStart(l)) return YES;
    return listMarker(l, &m) && !m.empty && (!m.ordered || m.num == 1);
}

NSString *MDNormLabel(NSString *s) {
    NSArray *parts = [s.lowercaseString componentsSeparatedByCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    return [[parts filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"length > 0"]] componentsJoinedByString:@" "];
}

static BOOL parseRefDef(NSString *line, NSMutableDictionary *refs) {
    static NSRegularExpression *re;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        re = [NSRegularExpression regularExpressionWithPattern:
              @"^ {0,3}\\[([^\\]]+)\\]:[ \\t]*<?([^ \\t>]+)>?(?:[ \\t]+(?:\"([^\"]*)\"|'([^']*)'|\\(([^)]*)\\)))?[ \\t]*$" options:0 error:nil];
    });
    NSTextCheckingResult *m = [re firstMatchInString:line options:0 range:NSMakeRange(0, line.length)];
    if (!m) return NO;
    NSString *label = MDNormLabel([line substringWithRange:[m rangeAtIndex:1]]);
    NSString *title = @"";
    for (NSUInteger g = 3; g <= 5; g++) if ([m rangeAtIndex:g].location != NSNotFound) title = [line substringWithRange:[m rangeAtIndex:g]];
    if (label.length && !refs[label]) refs[label] = @[[line substringWithRange:[m rangeAtIndex:2]], title];
    return YES;
}

static NSString *joinPara(NSArray<NSString *> *para) {
    NSMutableArray *a = [NSMutableArray arrayWithCapacity:para.count];
    for (NSString *l in para) [a addObject:[l substringFromIndex:indentOf(l)]];
    return [[a componentsJoinedByString:@"\n"] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
}

static const NSUInteger kMaxBlockDepth = 48;            // deeper quotes / lists are shown as plain text
static NSMutableArray<MDBlock *> *parseBlocks(NSArray<NSString *> *L, NSUInteger base, NSMutableDictionary *refs, NSUInteger depth);

static NSUInteger parseList(NSArray<NSString *> *L, NSUInteger i, NSUInteger base, NSMutableDictionary *refs, NSMutableArray *out, NSUInteger depth) {
    MDMarker first = {0};
    listMarker(L[i], &first);
    MDBlock *list = blk(MDList, base + i);
    list.ordered = first.ordered;
    list.start = first.num;
    NSUInteger n = L.count;
    BOOL loose = NO;
    while (i < n) {
        MDMarker m;
        if (isRule(L[i]) || !listMarker(L[i], &m) || m.ordered != first.ordered || m.bullet != first.bullet) break;
        NSUInteger col = m.contentCol, s = i;
        NSMutableArray<NSString *> *content = [NSMutableArray arrayWithObject:L[i].length > col ? [L[i] substringFromIndex:col] : @""];
        BOOL prevBlank = NO;
        for (i++; i < n; i++) {
            NSString *x = L[i];
            if (isBlank(x)) { [content addObject:@""]; prevBlank = YES; continue; }
            if (indentOf(x) >= col) { [content addObject:[x substringFromIndex:col]]; prevBlank = NO; continue; }
            MDMarker sib;
            BOOL marker = listMarker(x, &sib);              // any marker ends the item, even "4." that can't interrupt a paragraph
            if (!prevBlank && !marker && !startsBlock(x) && !(m.empty && content.count == 1)) { [content addObject:x]; continue; }   // lazy line
            break;
        }
        NSUInteger trailing = 0;
        while (content.count > 1 && !content.lastObject.length) { [content removeLastObject]; trailing++; }

        MDBlock *item = blk(MDItem, base + s);
        NSString *f = content[0];
        BOOL done = NO;
        NSUInteger box = m.task >= 0 ? 0 : taskBoxAt(f, 0, &done);
        if (m.task >= 0) item.task = m.task;               // a bare "[ ] x": the box was the marker
        else if (box) { item.task = done; content[0] = [f substringFromIndex:MIN(box + 1, f.length)]; }   // "- [ ] x", "- [] x"
        item.children = parseBlocks(content, base + s, refs, depth + 1);
        for (NSUInteger k = 1; k < item.children.count; k++) {
            NSUInteger r = item.children[k].line - (base + s);
            if (r > 0 && r - 1 < content.count && isBlank(content[r - 1])) loose = YES;
        }
        [list.children addObject:item];
        MDMarker next;
        if (trailing && i < n && listMarker(L[i], &next) && next.ordered == first.ordered && next.bullet == first.bullet) loose = YES;
    }
    list.tight = !loose;
    [out addObject:list];
    return i;
}

static NSMutableArray<MDBlock *> *parseBlocks(NSArray<NSString *> *L, NSUInteger base, NSMutableDictionary *refs, NSUInteger depth) {
    NSMutableArray<MDBlock *> *out = [NSMutableArray array];
    if (depth >= kMaxBlockDepth) {                                       // bounds recursion (and the renderer's)
        MDBlock *b = blk(MDCode, base); b.text = [L componentsJoinedByString:@"\n"]; b.info = @"";
        [out addObject:b];
        return out;
    }
    NSMutableArray<NSString *> *para = [NSMutableArray array];
    __block NSUInteger paraLine = 0;
    void (^flush)(void) = ^{
        while (para.count && parseRefDef(para[0], refs)) { [para removeObjectAtIndex:0]; paraLine++; }
        if (para.count) { MDBlock *p = blk(MDParagraph, base + paraLine); p.text = joinPara(para); [out addObject:p]; }
        [para removeAllObjects];
    };
    NSUInteger i = 0, n = L.count;
    while (i < n) {
        NSString *l = L[i];
        if (isBlank(l)) { flush(); i++; continue; }
        if (!para.count && indentOf(l) >= 4) {                           // indented code
            NSMutableArray *code = [NSMutableArray array];
            NSUInteger s = i;
            while (i < n && (isBlank(L[i]) || indentOf(L[i]) >= 4)) { [code addObject:isBlank(L[i]) ? @"" : stripIndent(L[i], 4)]; i++; }
            while (code.count && ![code.lastObject length]) [code removeLastObject];
            MDBlock *b = blk(MDCode, base + s); b.text = [code componentsJoinedByString:@"\n"]; b.info = @"";
            [out addObject:b];
            continue;
        }
        unichar fc; NSUInteger flen, find; NSString *info, *hc;
        if (fenceOpen(l, &fc, &flen, &find, &info)) {
            flush();
            NSUInteger s = i++;
            NSMutableArray *code = [NSMutableArray array];
            while (i < n && !fenceClose(L[i], fc, flen)) [code addObject:stripIndent(L[i++], find)];
            if (i < n) i++;
            MDBlock *b = blk(MDCode, base + s); b.text = [code componentsJoinedByString:@"\n"]; b.info = info;
            [out addObject:b];
            continue;
        }
        NSInteger h = atxLevel(l, &hc);
        if (h) { flush(); MDBlock *b = blk(MDHeading, base + i); b.level = h; b.text = hc; [out addObject:b]; i++; continue; }
        if (para.count && indentOf(l) <= 3 && (allChars(trim(l), '=') || allChars(trim(l), '-'))) {   // setext
            MDBlock *b = blk(MDHeading, base + paraLine);
            b.level = [trim(l) hasPrefix:@"="] ? 1 : 2;
            b.text = joinPara(para);
            [para removeAllObjects];
            [out addObject:b];
            i++; continue;
        }
        if (isRule(l)) { flush(); [out addObject:blk(MDRule, base + i)]; i++; continue; }
        if (quotePrefix(l)) {
            flush();
            NSUInteger s = i;
            NSMutableArray *inner = [NSMutableArray array];
            BOOL lastPara = NO;
            while (i < n) {
                if (quotePrefix(L[i])) {
                    NSString *x = stripQuote(L[i]);
                    [inner addObject:x];
                    lastPara = !isBlank(x) && !startsBlock(x) && indentOf(x) < 4;
                    i++;
                } else if (lastPara && !isBlank(L[i]) && !startsBlock(L[i])) { [inner addObject:L[i++]]; }
                else break;
            }
            MDBlock *q = blk(MDQuote, base + s);
            q.children = parseBlocks(inner, base + s, refs, depth + 1);
            [out addObject:q];
            continue;
        }
        MDMarker m;
        if (listMarker(l, &m) && (!para.count || (!m.empty && (!m.ordered || m.num == 1)))) {
            flush();
            i = parseList(L, i, base, refs, out, depth);
            continue;
        }
        if (para.count && [para.lastObject rangeOfString:@"|"].location != NSNotFound) {   // GFM table
            NSArray *header = splitRow(para.lastObject);
            NSArray *al = delimRow(l, header.count);
            if (al) {
                [para removeLastObject];
                NSUInteger headAt = paraLine + para.count;
                flush();
                MDBlock *t = blk(MDTable, base + headAt);
                NSMutableArray *rows = [NSMutableArray arrayWithObject:header];
                for (i++; i < n && !isBlank(L[i]) && !startsBlock(L[i]); i++) {
                    NSMutableArray *r = [splitRow(L[i]) mutableCopy];
                    while (r.count < header.count) [r addObject:@""];
                    [rows addObject:[r subarrayWithRange:NSMakeRange(0, header.count)]];
                }
                t.rows = rows; t.align = al;
                [out addObject:t];
                continue;
            }
        }
        NSString *tag = htmlBlockStart(l);
        if (tag) {
            flush();
            NSUInteger s = i;
            NSMutableArray *raw = [NSMutableArray array];
            NSString *end = [tag isEqualToString:@"!--"] ? @"-->" :
                            [@[@"pre", @"script", @"style", @"textarea"] containsObject:tag] ? [NSString stringWithFormat:@"</%@>", tag] : nil;
            while (i < n) {
                if (!end && isBlank(L[i])) break;
                [raw addObject:L[i]];
                BOOL done = end && [L[i].lowercaseString rangeOfString:end].location != NSNotFound;
                i++;
                if (done) break;
            }
            MDBlock *b = blk(MDHTMLBlock, base + s); b.text = [raw componentsJoinedByString:@"\n"]; b.info = tag;
            [out addObject:b];
            continue;
        }
        if (!para.count) paraLine = i;
        [para addObject:l];
        i++;
    }
    flush();
    return out;
}

// Every ASCII punctuation character escaped, so front-matter values show literally (no emphasis or links).
static NSString *literal(NSString *s) {
    NSMutableString *o = [NSMutableString stringWithCapacity:s.length];
    for (NSUInteger i = 0; i < s.length; i++) {
        unichar c = [s characterAtIndex:i];
        if (c < 128 && ispunct(c)) [o appendString:@"\\"];
        [o appendFormat:@"%C", c];
    }
    return o;
}

static NSString *unquoted(NSString *v) {
    v = trim(v);
    if (v.length >= 2) {
        unichar a = [v characterAtIndex:0], b = [v characterAtIndex:v.length - 1];
        if ((a == '"' || a == '\'') && a == b) return [v substringWithRange:NSMakeRange(1, v.length - 2)];
    }
    return v;
}

// Flat "key: value" (YAML) or "key = value" (TOML) lines, YAML lists joined; nil if anything is nested.
static NSArray<NSArray<NSString *> *> *frontMatterPairs(NSArray<NSString *> *body, BOOL toml) {
    NSMutableArray *rows = [NSMutableArray array];
    for (NSString *l in body) {
        if (isBlank(l) || [trim(l) hasPrefix:@"#"]) continue;
        NSString *t = trim(l);
        if (!toml && indentOf(l) > 0 && [t hasPrefix:@"- "] && rows.count) {     // list item under the previous key
            NSMutableArray *last = [rows.lastObject mutableCopy];
            NSString *item = unquoted([t substringFromIndex:2]);
            last[1] = [last[1] length] ? [NSString stringWithFormat:@"%@, %@", last[1], item] : item;
            rows[rows.count - 1] = last;
            continue;
        }
        if (indentOf(l) > 0) return nil;
        NSRange sep = [l rangeOfString:toml ? @"=" : @":"];
        if (sep.location == NSNotFound || sep.location == 0) return nil;
        NSString *k = trim([l substringToIndex:sep.location]), *v = trim([l substringFromIndex:NSMaxRange(sep)]);
        if (toml && [v hasPrefix:@"["] && ![v hasSuffix:@"]"]) return nil;
        if ([k hasPrefix:@"["] || [v isEqualToString:@"|"] || [v isEqualToString:@">"]) return nil;
        if (!toml && [v hasPrefix:@"["] && [v hasSuffix:@"]"]) {                  // [a, b] flow list
            NSMutableArray *items = [NSMutableArray array];
            for (NSString *x in [[v substringWithRange:NSMakeRange(1, v.length - 2)] componentsSeparatedByString:@","]) if (trim(x).length) [items addObject:unquoted(x)];
            v = [items componentsJoinedByString:@", "];
        } else v = unquoted(v);
        [rows addObject:@[unquoted(k), v]];
    }
    return rows;
}

// "---" YAML or "+++" TOML at the very top: metadata, shown as a table (or as code when nested), never as
// a heading. Returns the number of lines it used, 0 when there is none.
static NSUInteger frontMatter(NSArray<NSString *> *L, NSMutableArray<MDBlock *> *out) {
    if (!L.count) return 0;
    NSString *open = L[0];
    BOOL toml = [open isEqualToString:@"+++"];
    if (![open isEqualToString:@"---"] && !toml) return 0;
    NSUInteger end = 1;
    while (end < L.count && ![L[end] isEqualToString:open] && !(!toml && [L[end] isEqualToString:@"..."])) end++;
    if (end >= L.count) return 0;                                     // never closed: an ordinary rule
    NSArray *body = [L subarrayWithRange:NSMakeRange(1, end - 1)];
    if (!body.count) return end + 1;
    NSArray<NSArray<NSString *> *> *pairs = frontMatterPairs(body, toml);
    MDBlock *b = blk(pairs.count ? MDTable : MDCode, 0);
    if (pairs.count) {
        NSMutableArray *rows = [NSMutableArray arrayWithObject:@[@"Property", @"Value"]];
        for (NSArray *p in pairs) [rows addObject:@[literal(p[0]), literal(p[1])]];
        b.rows = rows; b.align = @[@(MDAlignNone), @(MDAlignNone)];
        b.info = @"frontmatter";
    } else { b.text = [body componentsJoinedByString:@"\n"]; b.info = toml ? @"toml" : @"yaml"; }
    [out addObject:b];
    return end + 1;
}

MDDocument *MDParse(NSString *source) {
    NSMutableArray *lines = [NSMutableArray array];
    for (NSString *l in [source componentsSeparatedByString:@"\n"])
        [lines addObject:expandTabs([l hasSuffix:@"\r"] ? [l substringToIndex:l.length - 1] : l)];
    if (lines.count && [lines[0] hasPrefix:@"\uFEFF"]) lines[0] = [lines[0] substringFromIndex:1];
    NSMutableDictionary *refs = [NSMutableDictionary dictionary];
    MDDocument *d = [MDDocument new];
    NSMutableArray<MDBlock *> *blocks = [NSMutableArray array];
    NSUInteger skip = frontMatter(lines, blocks);
    [blocks addObjectsFromArray:parseBlocks([lines subarrayWithRange:NSMakeRange(skip, lines.count - skip)], skip, refs, 0)];
    d.blocks = blocks;
    d.refs = refs;
    return d;
}
