//
//  Exercise.swift
//  pinterest-clone
//
//  Created by apple on 09.01.25.
//
import CoreGraphics


import Foundation

struct Exercise: Identifiable, Codable {
    let id: Int64
    let title: String
    let description: String
    let categories: [String]
    let imageUrl: String
    let userId: Int64
    let aspectRatio: CGFloat
    let ownerUsername: String?
    
    var optimizedImageUrl: String {
            return imageUrl.replacingOccurrences(of: "/upload/", with: "/upload/f_auto,q_auto,w_500/")
        }
}

enum Tab: String {
    case home
    case search
    case add
    case daily
    case stats
    case profile
    case more
    
    var title: String {
        switch self {
        case .home: return "Home"
        case .search: return "Search"
        case .add: return "Add"
        case .daily: return "Daily"
        case .stats: return "Stats"
        case .profile: return "Profile"
        case .more: return "More"
        }
    }
    
    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .search: return "magnifyingglass"
        case .add: return "plus.circle.fill"
        case .daily: return "bolt.circle"
        case .stats: return "chart.bar.xaxis"
        case .profile: return "person.circle.fill"
        case .more: return "ellipsis.circle"
        }
    }
}
// alarm moze dva puta da se upali kada se ode u novi prozor i vrati i onda dva zvone i odbrojavaju, ali mozda to nije bug, mozda je feature
// cucanj sa sopstvenom tezinom je nesto problem, nece ceo da se prikaze u my workout plans, znaci i druge mozda vezbe nece lepo
// exercises viewed bi moglo da bude malo uravnjano sa ostalim stavkama ispod (gde su ikonice)
// eventualno related exercises bi mogli da budu malo lepsi redom, ali moze i onako
// jos popuniti bazu svim i svacim
// izabrati jos slika dosta za postavljanje
