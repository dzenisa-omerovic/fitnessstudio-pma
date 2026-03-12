//
//  RootView.swift
//  pinterest-clone
//
//  Created by apple on 14.12.24.
//

import Foundation

import SwiftUI

struct RootView: View {
    @StateObject private var authService = AuthService.shared
    
    var body: some View {
        Group {
            if authService.isAuthenticated {
                HomeView()
            } else {
                AuthenticationView()
            }
        }
    }
}
