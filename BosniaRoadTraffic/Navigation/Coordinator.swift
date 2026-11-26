//
//  Coordinator.swift
//  Bosnia Road Traffic
//

import Foundation

/// A coordinator owns the navigation logic of one flow.
/// Screens never create or present other screens, they ask their coordinator to do it.
@MainActor
protocol Coordinator: AnyObject {}

/// Navigation actions of the root navigation stack. Flow coordinators use it to push and present screens.
@MainActor
protocol StackRouter: AnyObject {
    func push(_ route: AppRoute)
    func pop()
    func present(_ sheet: AppSheet)
    func dismissSheet()
}

/// Screens that can be pushed on the navigation stack.
enum AppRoute: Hashable {
    case radars(RadarsMapViewModel)
    case roadConditions(RoadConditionsMapViewModel)
    case radarReport(RadarReportViewModel)
    case roadConditionReport(RoadConditionReportViewModel)
}

/// Screens that can be presented modally.
enum AppSheet: Identifiable {
    case filter(FilterViewModel)
    case details(DetailsViewModel)

    var id: ObjectIdentifier {
        switch self {
        case .filter(let viewModel): return ObjectIdentifier(viewModel)
        case .details(let viewModel): return ObjectIdentifier(viewModel)
        }
    }
}

/// Creates the screen models. Implemented by the dependency container.
@MainActor
protocol ViewModelFactory {
    func makeHomeViewModel(navigation: HomeNavigation) -> HomeViewModel
    func makeRadarsMapViewModel() -> RadarsMapViewModel
    func makeRoadConditionsMapViewModel() -> RoadConditionsMapViewModel
    func makeRadarReportViewModel(coordinate: GeoCoordinate) -> RadarReportViewModel
    func makeRoadConditionReportViewModel(coordinate: GeoCoordinate) -> RoadConditionReportViewModel
    func makeDetailsViewModel(content: DetailsContent) -> DetailsViewModel
}
