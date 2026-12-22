#import <Cocoa/Cocoa.h>
#import "QuickPicker.h"
#import "FTPathQuery.h"

// The first row of Quick Open when the text is a path: the path itself, saying what picking it does.
// Its payload is the FTPathQuery; the window that owns the picker decides how to open it.
PickerItem *FTPathPickItem(FTPathQuery *q);

// What a path picker lists for the text typed: the path itself and what its folder offers.
NSArray<PickerItem *> *FTPickerItemsForPath(NSString *text);
