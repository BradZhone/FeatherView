#import <Foundation/Foundation.h>

// What typing a path into Quick Open means. None: the text isn't a path (an ordinary search).
typedef NS_ENUM(NSInteger, FTPathQueryKind) {
    FTPathQueryNone = 0,
    FTPathQueryFile,       // a file that exists; line and column when the text ended in :12 or :12:5
    FTPathQueryFolder,     // a folder that exists
    FTPathQueryMissing,    // looks like a path, nothing is there
};

// Text typed into a picker as a path: leading ~ expanded, quotes and spaces around it dropped,
// standardized. `~/notes/a.md:12:5` → path ~/notes/a.md, line 12, column 5. A file whose own name
// ends in ":12" wins over the line reading when it exists.
@interface FTPathQuery : NSObject
@property (nonatomic) FTPathQueryKind kind;
@property (nonatomic, copy) NSString *path;     // absolute, standardized
@property (nonatomic) NSUInteger line, column;  // 0 when not given
+ (instancetype)queryWithText:(NSString *)text;   // nil when the text isn't a path
- (NSString *)displayPath;                        // with ~ for the home folder
@end

// While a path is being typed: what the folder it points into offers. "/Users/me/doc" lists the
// entries of /Users/me whose names start with "doc"; "/Users/me/doc/" lists all of /Users/me/doc.
// Folders and files, hidden ones only when the name starts with ".". The exact path typed is left
// out (the picker lists it first). Up to `limit`; empty when the text isn't a path or its folder
// isn't there.
NSArray<FTPathQuery *> *FTPathCompletions(NSString *text, NSUInteger limit);
