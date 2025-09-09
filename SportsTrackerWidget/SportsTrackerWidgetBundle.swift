//
//  SportsTrackerWidgetBundle.swift
//  SportsTrackerWidget
//
//  Created by Michael VanLoon on 9/8/25.
//

import WidgetKit
import SwiftUI

@main
struct SportsTrackerWidgetBundle: WidgetBundle {
    var body: some Widget {
        SportsTrackerWidget()
        SportsTrackerWidgetControl()
        SportsTrackerWidgetLiveActivity()
    }
}
