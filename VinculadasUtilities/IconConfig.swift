//
//  IconConfig.swift
//  WineGPS
//
//  Created by al00p on 2/8/24.
//

import SwiftUI

struct PaddingValues {
    let top: CGFloat
    let leading: CGFloat
    let bottom: CGFloat
    let trailing: CGFloat
    
    var edgeInsets: EdgeInsets {
        EdgeInsets(top: top, leading: leading, bottom: bottom, trailing: trailing)
    }
}


struct IconConfig {
    let name: String?
    let size: CGFloat
    let rotation: CGFloat?
    let badgeCount: Int?
    
    init(name: String = "", size: CGFloat, rotation: CGFloat? = nil, badgeCount: Int? = nil) {
        self.name = name.isEmpty ? nil : name
        self.size = size
        self.rotation = rotation
        self.badgeCount = badgeCount
    }
    
    static let chevronLeft = IconConfig(
        name: "chevron.left",
        size: 22.0,
        rotation: 0.0
    )
    
    static let xmarkApp = IconConfig(
        name: "xmark.app",
        size: 22.0,
        rotation: 0.0
    )
    
    static let placeholder = IconConfig(
        name: "",
        size: 22.0,
        rotation: 0.0)
    
    static let printer = IconConfig(
        name: "printer",
        size: 22.0,
        rotation: 0.0)
    
    static let logout = IconConfig(
        name: "rectangle.portrait.and.arrow.right",
        size: 20.0,
        rotation: -180.0)

}

extension IconConfig {
    init(name: String, size: CGFloat) {
        self.name = name
        self.size = size
        self.rotation = 0.0
        self.badgeCount = nil
    }

    init(name: String, size: CGFloat, rotation: CGFloat) {
        self.name = name
        self.size = size
        self.rotation = rotation
        self.badgeCount = nil
    }
}
