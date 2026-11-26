//
//  ReachabilityNetworkMonitor.swift
//  BosniaRoadTraffic
//
//  Created by Eldar Haseljic on 5/15/21.
//  Copyright © 2021 Eldar Haseljic. All rights reserved.
//
//  Used form:
//  https://stackoverflow.com/a/39782859

import Foundation
import SystemConfiguration

struct ReachabilityNetworkMonitor: NetworkMonitoring {

    var isConnected: Bool {
        var zeroAddress = sockaddr_in(sin_len: .zero,
                                      sin_family: .zero,
                                      sin_port: .zero,
                                      sin_addr: in_addr(s_addr: .zero),
                                      sin_zero: (.zero, .zero, .zero, .zero, .zero, .zero, .zero, .zero))
        zeroAddress.sin_len = UInt8(MemoryLayout.size(ofValue: zeroAddress))
        zeroAddress.sin_family = sa_family_t(AF_INET)

        let defaultRouteReachability = withUnsafePointer(to: &zeroAddress) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { zeroSockAddress in
                SCNetworkReachabilityCreateWithAddress(nil, zeroSockAddress)
            }
        }

        var flags = SCNetworkReachabilityFlags(rawValue: .zero)
        guard
            let reachability = defaultRouteReachability,
            SCNetworkReachabilityGetFlags(reachability, &flags)
        else { return false }

        // Works for cellular and WiFi.
        let isReachable = flags.contains(.reachable)
        let needsConnection = flags.contains(.connectionRequired)
        return isReachable && !needsConnection
    }
}
