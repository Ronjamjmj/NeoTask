import Foundation

enum FilterOption: String, CaseIterable {
    case all       = "All"
    case today     = "Today"
    case upcoming  = "Upcoming"
    case completed = "Done"
    case high      = "High"
    case medium    = "Medium"
    case low       = "Low"
}
