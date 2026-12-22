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
