#import <Foundation/Foundation.h>

// Returns an error message if `name` is not a usable single path component, else nil.
NSString *FOValidateName(NSString *name);

// Creates an empty file or a directory. Fails if it already exists. Returns error message or nil.
NSString *FOCreate(NSString *path, BOOL directory);

// Renames or moves (to another folder on the same volume); never overwrites. Case-only renames are allowed.
NSString *FORename(NSString *from, NSString *to);

// Copies a file or a folder with its contents and attributes (an APFS clone where possible); never
// overwrites, and leaves nothing behind when it fails. Returns an error message or nil.
NSString *FOCopy(NSString *from, NSString *to);

// The first free "name copy.ext", "name copy 2.ext" … beside `path`, as Finder's Duplicate names them.
NSString *FODuplicateName(NSString *path);

// Moves to the Trash (recoverable).
NSString *FOTrash(NSString *path);

// For tabs of files with the same name: path → the shortest run of its parent folders that tells it
// apart from the others ("x" for a/x/f.c vs b/y/f.c; "a/x" for a/x/f.c vs b/x/f.c). Paths whose
// name is unique among `paths` are absent.
NSDictionary<NSString *, NSString *> *FODistinguishingFolders(NSArray<NSString *> *paths);

// YES if `path` is `base` or lies inside it.
BOOL FOPathIsWithin(NSString *path, NSString *base);

// Replaces a file's contents without risking the original: a temporary file in the same folder gets the
// data, the original's permissions, extended attributes and ACLs, then is renamed over it. A file with other
// hard links, or in a folder that can't take new files, is written in place. Read-only files are refused.
// The caller must not have the file memory-mapped. Returns an error message or nil.
NSString *FOWriteFile(NSString *path, NSData *data);
