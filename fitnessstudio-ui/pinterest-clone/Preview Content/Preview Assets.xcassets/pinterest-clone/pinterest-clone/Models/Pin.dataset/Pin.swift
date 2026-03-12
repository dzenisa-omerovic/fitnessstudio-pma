//
//  Pin.swift
//  pinterest-clone
//
//  Created by apple on 09.01.25.
//
import CoreGraphics


import Foundation

struct Pin: Identifiable, Codable {
    let id: Int64
    let title: String
    let description: String
    let categories: [String]
    let imageUrl: String
    let userId: Int64
    let aspectRatio: CGFloat
    
    var optimizedImageUrl: String {
            return imageUrl.replacingOccurrences(of: "/upload/", with: "/upload/f_auto,q_auto,w_500/")
        }
}

enum Tab: String {
    case home
    case search
    case add
    case profile
    
    var title: String {
        switch self {
        case .home: return "Home"
        case .search: return "Search"
        case .add: return "Add"
        case .profile: return "Profile"
        }
    }
    
    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .search: return "magnifyingglass"
        case .add: return "plus.circle.fill"
        case .profile: return "person.circle.fill"
        }
    }
}
