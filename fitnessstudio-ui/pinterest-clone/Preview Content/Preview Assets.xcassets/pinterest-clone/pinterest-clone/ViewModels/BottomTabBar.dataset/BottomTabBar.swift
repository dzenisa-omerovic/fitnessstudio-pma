//
//  BottomTabBar.swift
//  pinterest-clone
//
//  Created by apple on 09.01.25.
//

import Foundation
import SwiftUI

struct BottomTabBar: View {
    @Binding var selectedTab: Tab
    
    var body: some View {
        HStack {
            ForEach([Tab.home, Tab.search, Tab.add, Tab.profile], id: \.self) { tab in
                Spacer()
                Button(action: {
                    selectedTab = tab
                }) {
                    VStack {
                        Image(systemName: tab.icon)
                            .font(.system(size: 24))
                    }
                }
                Spacer()
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }
}
