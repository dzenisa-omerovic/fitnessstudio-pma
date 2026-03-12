//
//  PullToRefreshView.swift
//  pinterest-clone
//
//  Created by apple on 09.01.25.
//

import Foundation

import SwiftUI

struct PullToRefreshView<Content: View>: UIViewRepresentable {
    let content: Content
    let onRefresh: () -> Void

    init(content: Content, onRefresh: @escaping () -> Void) {
        self.content = content
        self.onRefresh = onRefresh
    }

    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = UIScrollView()
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(context.coordinator, action: #selector(Coordinator.handleRefresh), for: .valueChanged)
        scrollView.refreshControl = refreshControl
        
        let hostingController = UIHostingController(rootView: content)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(hostingController.view)

        NSLayoutConstraint.activate([
            hostingController.view.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            hostingController.view.topAnchor.constraint(equalTo: scrollView.topAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            hostingController.view.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])

        return scrollView
    }

    func updateUIView(_ uiView: UIScrollView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onRefresh: onRefresh)
    }

    class Coordinator: NSObject {
        let onRefresh: () -> Void

        init(onRefresh: @escaping () -> Void) {
            self.onRefresh = onRefresh
        }

        @objc func handleRefresh(sender: UIRefreshControl) {
            onRefresh()
            sender.endRefreshing()
        }
    }
}
