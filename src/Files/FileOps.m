#import "FileOps.h"
#import "Localization.h"
#include <fcntl.h>
#include <stdio.h>
#include <sys/stat.h>
#include <unistd.h>
#include <copyfile.h>
#include <errno.h>

static NSString *errnoMessage(int e) {
    switch (e) {
        case EEXIST: return FTL(@"An item with that name already exists");
        case EACCES: case EPERM: return FTL(@"Permission denied");
        case ENOENT: return FTL(@"The file doesn’t exist");
        case EROFS: return FTL(@"The disk is read-only");
        case ENOSPC: return FTL(@"Not enough disk space");
        case EXDEV: return FTL(@"Can’t move to another disk; hold Option to copy");
        default: return @(strerror(e));
    }
}

NSString *FOValidateName(NSString *name) {
    NSString *t = [name stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!t.length) return FTL(@"The name can’t be empty");
    if ([t isEqualToString:@"."] || [t isEqualToString:@".."]) return FTL(@"Invalid name");
    if ([t rangeOfString:@"/"].location != NSNotFound || [t rangeOfString:@":"].location != NSNotFound)
        return FTL(@"The name can’t contain / or :");
    if ([t rangeOfCharacterFromSet:[NSCharacterSet characterSetWithRange:NSMakeRange(0, 1)]].location != NSNotFound)
        return FTL(@"Invalid name");
    if ([t lengthOfBytesUsingEncoding:NSUTF8StringEncoding] > 255) return FTL(@"The name is too long");
    return nil;
}

NSString *FOCreate(NSString *path, BOOL directory) {
    const char *p = path.fileSystemRepresentation;
    if (directory) return mkdir(p, 0755) == 0 ? nil : errnoMessage(errno);
    int fd = open(p, O_WRONLY | O_CREAT | O_EXCL, 0644);
    if (fd < 0) return errnoMessage(errno);
    close(fd);
    return nil;
}

NSString *FORename(NSString *from, NSString *to) {
    if ([from isEqualToString:to]) return nil;
    const char *a = from.fileSystemRepresentation, *b = to.fileSystemRepresentation;
    struct stat sa, sb;
    if (lstat(a, &sa) != 0) return errnoMessage(errno);
    if (lstat(b, &sb) == 0) {
        // On case-insensitive volumes "a.txt" -> "A.txt" resolves to the same inode: allowed.
        if (sa.st_dev != sb.st_dev || sa.st_ino != sb.st_ino) return errnoMessage(EEXIST);
        return rename(a, b) == 0 ? nil : errnoMessage(errno);
    }
    return renamex_np(a, b, RENAME_EXCL) == 0 ? nil : errnoMessage(errno);
}

NSString *FOCopy(NSString *from, NSString *to) {
    struct stat st;
    if (lstat(from.fileSystemRepresentation, &st) != 0) return errnoMessage(errno);
    if (lstat(to.fileSystemRepresentation, &st) == 0) return errnoMessage(EEXIST);
    if (FOPathIsWithin(to, from)) return FTL(@"A folder can’t be copied into itself");
    copyfile_flags_t f = COPYFILE_ALL | COPYFILE_RECURSIVE | COPYFILE_CLONE | COPYFILE_EXCL | COPYFILE_NOFOLLOW_SRC;
    if (copyfile(from.fileSystemRepresentation, to.fileSystemRepresentation, NULL, f) == 0) return nil;
    int e = errno;
    // Nothing was at `to` before (checked above), so whatever is there now is this copy's remains.
    [NSFileManager.defaultManager removeItemAtPath:to error:nil];
    return errnoMessage(e);
}

NSString *FODuplicateName(NSString *path) {
    NSString *dir = path.stringByDeletingLastPathComponent, *name = path.lastPathComponent;
    BOOL isDir = NO;
    [NSFileManager.defaultManager fileExistsAtPath:path isDirectory:&isDir];
    NSString *ext = isDir ? @"" : name.pathExtension;
    NSString *base = ext.length ? name.stringByDeletingPathExtension : name;
    for (NSUInteger i = 1; ; i++) {
        NSString *n = i == 1 ? [NSString stringWithFormat:FTL(@"%@ copy"), base] : [NSString stringWithFormat:FTL(@"%@ copy %lu"), base, (unsigned long)i];
        if (ext.length) n = [n stringByAppendingPathExtension:ext];
        NSString *p = [dir stringByAppendingPathComponent:n];
        struct stat st;
        if (lstat(p.fileSystemRepresentation, &st) != 0) return p;
    }
}

NSString *FOTrash(NSString *path) {
    NSError *e = nil;
    if ([NSFileManager.defaultManager trashItemAtURL:[NSURL fileURLWithPath:path] resultingItemURL:nil error:&e]) return nil;
    return e.localizedDescription ?: FTL(@"Couldn’t Move to Trash");
}

NSDictionary<NSString *, NSString *> *FODistinguishingFolders(NSArray<NSString *> *paths) {
    NSMutableDictionary<NSString *, NSMutableArray<NSString *> *> *byName = [NSMutableDictionary dictionary];
    for (NSString *p in [NSOrderedSet orderedSetWithArray:paths]) {
        if (!p.length) continue;
        NSString *n = p.lastPathComponent;
        if (!byName[n]) byName[n] = [NSMutableArray array];
        [byName[n] addObject:p];
    }
    NSMutableDictionary *out = [NSMutableDictionary dictionary];
    for (NSArray<NSString *> *group in byName.allValues) {
        if (group.count < 2) continue;
        NSMutableArray<NSArray *> *dirs = [NSMutableArray array];       // parent components, innermost first
        NSUInteger longest = 0;
        for (NSString *p in group) {
            NSArray *c = [[p.stringByDeletingLastPathComponent pathComponents] reverseObjectEnumerator].allObjects;
            [dirs addObject:c];
            longest = MAX(longest, c.count);
        }
        // Each path takes as many folders as it needs to differ from every other one in its group.
        for (NSUInteger i = 0; i < group.count; i++) {
            NSUInteger depth = 1;
            for (; depth < longest; depth++) {
                NSArray *mine = [dirs[i] subarrayWithRange:NSMakeRange(0, MIN(depth, [dirs[i] count]))];
                BOOL clash = NO;
                for (NSUInteger j = 0; j < group.count && !clash; j++) {
                    if (j == i) continue;
                    NSArray *theirs = [dirs[j] subarrayWithRange:NSMakeRange(0, MIN(depth, [dirs[j] count]))];
                    clash = [mine isEqualToArray:theirs];
                }
                if (!clash) break;
            }
            NSArray *take = [dirs[i] subarrayWithRange:NSMakeRange(0, MIN(depth, [dirs[i] count]))];
            NSString *s = [NSString pathWithComponents:take.reverseObjectEnumerator.allObjects];
            if ([s hasPrefix:@"//"]) s = [s substringFromIndex:1];
            if (take.count < [dirs[i] count] && take.count > 1) s = [@"…/" stringByAppendingString:s];
            out[group[i]] = s;
        }
    }
    return out;
}

BOOL FOPathIsWithin(NSString *path, NSString *base) {
    if (!path || !base) return NO;
    if ([path isEqualToString:base]) return YES;
    NSString *b = [base hasSuffix:@"/"] ? base : [base stringByAppendingString:@"/"];
    return [path hasPrefix:b];
}

static BOOL writeAllFD(int fd, const void *p, size_t n) {
    const uint8_t *b = p;
    while (n) {
        ssize_t w = write(fd, b, n);
        if (w < 0) { if (errno == EINTR) continue; return NO; }
        b += w; n -= (size_t)w;
    }
    return YES;
}

NSString *FOWriteFile(NSString *path, NSData *data) {
    NSString *real = path.stringByResolvingSymlinksInPath;
    const char *rp = real.fileSystemRepresentation;
    if (access(rp, W_OK) != 0 && errno != ENOENT) return errno == EROFS ? FTL(@"The disk is read-only") : FTL(@"The file is read-only");
    struct stat st;
    BOOL exists = stat(rp, &st) == 0;
    char tmp[PATH_MAX];
    strlcpy(tmp, [real.stringByDeletingLastPathComponent stringByAppendingPathComponent:@".feather-XXXXXX"].fileSystemRepresentation, sizeof tmp);
    int fd = exists && st.st_nlink > 1 ? -1 : mkstemp(tmp);
    if (fd < 0 && (!exists || (st.st_nlink <= 1 && errno != EACCES))) return FTL(@"Couldn’t create a temporary file in this folder");
    if (fd < 0) {                                                                   // in place
        int out = open(rp, O_WRONLY | O_TRUNC);
        if (out < 0) return FTL(@"Write failed");
        BOOL ok = writeAllFD(out, data.bytes, data.length) && fsync(out) == 0;
        close(out);
        return ok ? nil : FTL(@"Write failed");
    }
    BOOL ok = writeAllFD(fd, data.bytes, data.length);
    if (ok && exists) {
        fchmod(fd, st.st_mode & 07777);
        int from = open(rp, O_RDONLY);
        if (from >= 0) { copyfile_state_t cs = copyfile_state_alloc(); fcopyfile(from, fd, cs, COPYFILE_XATTR | COPYFILE_ACL); copyfile_state_free(cs); close(from); }
    }
    ok = ok && fsync(fd) == 0;
    close(fd);
    if (!ok || rename(tmp, rp) != 0) { unlink(tmp); return FTL(@"Write failed"); }
    return nil;
}
