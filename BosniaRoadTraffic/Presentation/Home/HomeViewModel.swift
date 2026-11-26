//
//  HomeViewModel.swift
//  Bosnia Road Traffic
//

import Foundation

@MainActor
protocol HomeNavigation: AnyObject {
    func showRadars()
    func showRoadConditions()
}

enum SocialNetwork: CaseIterable, Identifiable {
    case facebook
    case instagram
    case twitter
    case linkedIn

    var id: Self { self }

    var title: String {
        switch self {
        case .facebook: return "Facebook"
        case .instagram: return "Instagram"
        case .twitter: return "Twitter"
        case .linkedIn: return "LinkedIn"
        }
    }

    var imageName: String {
        switch self {
        case .facebook: return "facebook"
        case .instagram: return "instagram"
        case .twitter: return "twitter"
        case .linkedIn: return "linkedIn"
        }
    }

    var url: URL {
        switch self {
        case .facebook: return URL(string: "https://www.facebook.com")!
        case .instagram: return URL(string: "https://www.instagram.com")!
        case .twitter: return URL(string: "https://www.twitter.com")!
        case .linkedIn: return URL(string: "https://www.linkedin.com/")!
        }
    }
}

@MainActor
final class HomeViewModel {

    private weak var navigation: HomeNavigation?

    init(navigation: HomeNavigation?) {
        self.navigation = navigation
    }

    func showRadars() {
        navigation?.showRadars()
    }

    func showRoadConditions() {
        navigation?.showRoadConditions()
    }
}
