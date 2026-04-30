//
//  Utilities.swift
//  WineGPS
//
//  Created by adynak on 10/25/21.
//

import Foundation
import UIKit
import SwiftUI

class Utility : NSObject {
    
    static func determineIsFullScreen(geo: GeometryProxy) -> Bool {
        var isFullScreen: Bool = false
        
        if UIDevice.current.userInterfaceIdiom != .pad {
            isFullScreen = true
        } else {
            let safeAreaInsets = geo.safeAreaInsets
            let contentHeight = geo.size.height + safeAreaInsets.top + safeAreaInsets.bottom
            let screenHeight = UIScreen.main.bounds.height
            
            // Allow for tab bar (~49-83pt) or status bar (~44-60pt)
            let maxTabBarHeight: CGFloat = 90
            let tolerance: CGFloat = 10
            
            isFullScreen = abs(contentHeight - screenHeight) <= maxTabBarHeight + tolerance
        }
        return isFullScreen
    }
    
    static func determineIsFullScreen(using size: CGSize)  -> Bool {
        var isFullScreen: Bool = false
        if UIDevice.current.userInterfaceIdiom != .pad {
            isFullScreen = true
        } else {
            let screen = UIScreen.main.bounds
            let tolerance: CGFloat = 53
            isFullScreen =
            abs(size.width - screen.width) < tolerance &&
            abs(size.height - screen.height) < tolerance
        }
        return isFullScreen
    }
}
