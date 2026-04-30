//
//  LLCenterRRNavBar.swift
//  WineGPS
//
//  Created by al00p on 2/4/26.
//

import SwiftUI

struct LLCenterRRNavBar: View {
    
    @State var fullScreenNavBarHeight : CGFloat = 53
        
    var isFullScreen: Bool = true
    var title: String
    var subTitle: String
    var navBarPadding: PaddingValues = PaddingValues(top: 0,
                                                     leading: 0,
                                                     bottom: 0,
                                                     trailing: 0)
    
    let leadingActionLeft: () -> Void
    let leadingActionRight: () -> Void
    let trailingActionLeft: () -> Void
    let trailingActionRight: () -> Void
    
    var leadingIconLeft: IconConfig
    var leadingIconRight: IconConfig
    var trailingIconLeft: IconConfig
    var trailingIconRight: IconConfig
    
    var leadingColorsLeft: [Color]
    var leadingColorsRight: [Color]
    var trailingColorsLeft: [Color]
    var trailingColorsRight: [Color]
    
    var body: some View {
        
        ZStack {
            VStack {
                Text(title)
                    .font(.headline)
                if !subTitle.isEmpty {
                    Text(subTitle)
                        .font(.footnote)
                }
            }
            .foregroundStyle(.textLight)
            
            // trailing button
            
            HStack (spacing: 20) {
                Spacer()
                
                if let name = trailingIconLeft.name, !name.isEmpty {
                    ResizedImageWithStyle(imageName: trailingIconLeft.name!,
                                          size: trailingIconLeft.size ,
                                          foregroundStyle: trailingColorsLeft)
                    .rotationEffect(.degrees(trailingIconLeft.rotation ?? 0.0))
                    .onTapGesture {
                        trailingActionLeft()
                    }
                }
                
                if let name = trailingIconRight.name, !name.isEmpty {
                    ZStack(alignment: .topTrailing) {
                        ResizedImageWithStyle(imageName: name,
                                              size: trailingIconRight.size,
                                              foregroundStyle: trailingColorsRight)
                        
                        if let count = trailingIconRight.badgeCount, count > 0 {
                            Text("\(count)")
                                .font(.caption2.bold())
                                .foregroundStyle(.white)
                                .padding(.horizontal, 4)
                                .background(.red)
                                .clipShape(Capsule())
                                .offset(x: trailingIconRight.size * 0.3, y: -trailingIconRight.size * 0.3)
                        }
                    }
                    .rotationEffect(.degrees(leadingIconLeft.rotation ?? 0.0))
                    .onTapGesture {
                        trailingActionRight()
                    }
                }
            }
            
            // leading buttons
            
            HStack (spacing: 20) {

                if let name = leadingIconLeft.name, !name.isEmpty {
                    ResizedImageWithStyle(imageName: leadingIconLeft.name!,
                                          size: leadingIconLeft.size,
                                          foregroundStyle: leadingColorsLeft)
                    .rotationEffect(.degrees(leadingIconLeft.rotation ?? 0.0))
                    .onTapGesture {
                        leadingActionLeft()
                    }
                }

                if let name = leadingIconRight.name, !name.isEmpty {
                    ResizedImageWithStyle(imageName: leadingIconRight.name!,
                                          size: leadingIconRight.size,
                                          foregroundStyle: leadingColorsRight)
                    .rotationEffect(.degrees(leadingIconRight.rotation ?? 0.0))
                    .onTapGesture {
                        leadingActionRight()
                    }
                }
                
                Spacer()
                
            }
            .padding(.leading, isFullScreen ? 0 : 53)
        }
        .onAppear {
            if UIDevice.current.userInterfaceIdiom == .pad {
                fullScreenNavBarHeight = 53
            } else {
                fullScreenNavBarHeight = 53
            }
        }
        .padding(navBarPadding.edgeInsets)
        .frame(maxWidth: .infinity)
        .frame(height: isFullScreen ? fullScreenNavBarHeight : 48)
        .background(Color("solidMainColor"))
        
    }
}

#Preview("default") {
    
    let padding = PaddingValues(top: 10, leading: 10, bottom: 10, trailing: 10)

    LLCenterRRNavBar(
        title: "Title",
        subTitle: "SubTitle",
        navBarPadding: padding,
        leadingActionLeft: {
            
        },
        leadingActionRight: {
            
        },
        trailingActionLeft: {
            
        },
        trailingActionRight: {
            
        },
        
        leadingIconLeft: IconConfig.chevronLeft,

        leadingIconRight: IconConfig(
            name: "chevron.right",
            size: 22.0,
            rotation: 0.0),
        
        trailingIconLeft: IconConfig.printer,
        trailingIconRight: IconConfig(
            name: "location",
            size: 22.0,
            rotation: 0.0),

        leadingColorsLeft: [.textLight, .textLight],
        leadingColorsRight: [.textLight, .textLight],
        trailingColorsLeft: [.textLight, .textLight],
        trailingColorsRight: [.textLight, .textLight]
    )
    Spacer()
}
