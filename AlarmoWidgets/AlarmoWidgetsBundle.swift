import WidgetKit
import SwiftUI

@main
struct AlarmoWidgetsBundle: WidgetBundle {
    var body: some Widget {
        NextAlarmWidget()
        TodayGroupWidget()
        AlarmListWidget()
    }
}
