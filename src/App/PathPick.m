#import "PathPick.h"
#import "Localization.h"

PickerItem *FTPathPickItem(FTPathQuery *q) {
    NSString *subtitle;
    switch (q.kind) {
        case FTPathQueryFile: subtitle = FTL(@"Open File"); break;
        case FTPathQueryFolder: subtitle = FTL(@"Open as Workspace"); break;
        default: subtitle = FTL(@"Not Found"); break;
    }
    return [PickerItem title:q.displayPath subtitle:subtitle payload:q];
}

NSArray<PickerItem *> *FTPickerItemsForPath(NSString *text) {
    NSMutableArray<PickerItem *> *items = [NSMutableArray array];
    FTPathQuery *q = [FTPathQuery queryWithText:text];
    if (q) [items addObject:FTPathPickItem(q)];
    for (FTPathQuery *c in FTPathCompletions(text, 50)) [items addObject:FTPathPickItem(c)];
    return items;
}
