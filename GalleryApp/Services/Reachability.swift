//
//  Reachability.swift
//  GalleryApp
//
//  Created by sandip  on 04/09/25.
//

import Foundation
import Network

final class Reachability {
    static let shared = Reachability()
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "ReachabilityMonitor")
    
    private(set) var isConnected: Bool = false {
        didSet {
            if isConnected != oldValue {
                onStatusChange?(isConnected)
            }
        }
    }
    
    // Closure for status changes
    var onStatusChange: ((Bool) -> Void)?
    
    private init() {
        monitor.pathUpdateHandler = { path in
            let status = (path.status == .satisfied)
            self.isConnected = status
        }
        monitor.start(queue: queue)
    }
}
