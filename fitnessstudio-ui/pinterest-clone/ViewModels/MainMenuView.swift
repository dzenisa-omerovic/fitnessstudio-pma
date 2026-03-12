

import SwiftUI


struct Image3DView: View {
    @State private var scale: CGFloat = 1.0
    @State private var rotationAngle: Angle = .zero
    @State private var flipAngle: Double = 0.0
    @State private var lastDragPosition: CGPoint? = nil
    
    var body: some View {
        VStack(spacing: 20) {
            GeometryReader { geo in
                let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                
                Image("fitnessstudio")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .scaleEffect(scale)
                    .rotationEffect(rotationAngle)
                    .rotation3DEffect(
                        .degrees(flipAngle),
                        axis: (x: 0, y: 1, z: 0)
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                if let lastPos = lastDragPosition {
                                    let prevVector = CGVector(dx: lastPos.x - center.x, dy: lastPos.y - center.y)
                                    let currVector = CGVector(dx: value.location.x - center.x, dy: value.location.y - center.y)
                                    
                                    
                                    let angleDelta = atan2(currVector.dy, currVector.dx) - atan2(prevVector.dy, prevVector.dx)
                                    rotationAngle += Angle(radians: Double(angleDelta))
                                    
                                    
                                    let xDelta = value.location.x - lastPos.x
                                    flipAngle += Double(xDelta)
                                }
                                lastDragPosition = value.location
                            }
                            .onEnded { _ in
                                lastDragPosition = nil
                            }
                    )
            }
            .padding()
            
            Slider(value: $scale, in: 0.5...3.0, step: 0.01)
                .padding(.horizontal)
            
            Text(String(format: "Zoom: %.2fx", scale))
                .font(.headline)
            
            Text(String(format: "Rotation: %.0f°", rotationAngle.degrees))
                .font(.subheadline)
            
            Text(String(format: "Flip: %.0f°", flipAngle))
                .font(.subheadline)
        }
        .padding()
    }
}































//struct ImageSliderView: View {
//    @State private var scale: CGFloat = 1.0
//    @State private var rotationAngle: Angle = .zero
//    @State private var lastDragPosition: CGPoint? = nil
//
//    var body: some View {
//        VStack(spacing: 20) {
//            GeometryReader { geo in
//                let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
//                Image("fitnessstudio")
//                    .resizable()
//                    .aspectRatio(contentMode: .fit)
//                    .scaleEffect(scale)
//                    .rotationEffect(rotationAngle)
//                    .frame(maxWidth: .infinity, maxHeight: .infinity)
//                    .gesture(
//                        DragGesture()
//                            .onChanged { value in
//                                if let lastPos = lastDragPosition {
//                                    let prevVector = CGVector(dx: lastPos.x - center.x, dy: lastPos.y - center.y)
//                                    let currVector = CGVector(dx: value.location.x - center.x, dy: value.location.y - center.y)
//
//                                    let angleDelta = atan2(currVector.dy, currVector.dx) - atan2(prevVector.dy, prevVector.dx)
//                                    rotationAngle += Angle(radians: Double(angleDelta))
//                                }
//                                lastDragPosition = value.location
//                            }
//                            .onEnded { _ in
//                                lastDragPosition = nil
//                            }
//                    )
//            }
//            .padding()
//
//            Slider(value: $scale, in: 0.5...3.0, step: 0.01)
//                .padding(.horizontal)
//
//            Text(String(format: "Zoom: %.2fx", scale))
//                .font(.headline)
//
//            Text(String(format: "Rotation: %.0f°", rotationAngle.degrees))
//                .font(.subheadline)
//        }
//        .padding()
//    }
//}
//
//
//
//
//
//








//
//struct ImageSliderView: View {
//    @State private var scale: CGFloat = 1.0
//    @State private var rotationAngle: Angle = .zero
//
//    var body: some View {
//        VStack(spacing: 20) {
//            Image("fitnessstudio")
//                .resizable()
//                .aspectRatio(contentMode: .fit)
//                .scaleEffect(scale)
//                .rotationEffect(rotationAngle)
//                .gesture(
//                    RotationGesture()
//                        .onChanged { angle in
//                            rotationAngle = angle
//                        }
//                )
//                .frame(maxWidth: .infinity, maxHeight: .infinity)
//                .padding()
//
//
//            Slider(value: $scale, in: 0.5...3.0, step: 0.01)
//                .padding(.horizontal)
//
//            Text(String(format: "Zoom: %.2fx", scale))
//                .font(.headline)
//
//            Text(String(format: "Rotation: %.0f°", rotationAngle.degrees))
//                .font(.subheadline)
//        }
//        .padding()
//    }
//}
//





//struct ImageSliderView: View {
//    @State private var scale: CGFloat = 1.0
//
//    var body: some View {
//        VStack(spacing: 20) {
//            Image("fitnessstudio")
//                .resizable()
//                .aspectRatio(contentMode: .fit)
//                .scaleEffect(scale)
//                .frame(maxWidth: .infinity, maxHeight: .infinity)
//                .padding()
//
//            Slider(value: $scale, in: 0.5...3.0, step: 0.01)
//                .padding()
//
//            Text(String(format: "Zoom: %.2fx", scale))
//                .font(.headline)
//        }
//        .padding()
//    }
//}

















//struct MainView: View {
//    var body: some View {
//        TabView {
//            ContentView()
//                .tabItem {
//                    Label("Početna", systemImage: "house")
//                }
//
//            Text("Druga stranica")
//                .tabItem {
//                    Label("Opcije", systemImage: "gear")
//                }
//        }
//    }
//}



//import Foundation
//import SwiftUI
//struct MainMenuView: View {
//    var body: some View {
//        TabView {
//            // Prvi tab – ContentView sa pickerom
//            ContentView()
//                .tabItem {
//                    Label("Opcije", systemImage: "list.bullet")
//                }
//
//            // Drugi tab – neka druga stranica
//            Text("Druga stranica")
//                .tabItem {
//                    Label("Drugi tab", systemImage: "star")
//                }
//
//            // Treći tab – još jedna stranica
//            Text("Treći tab")
//                .tabItem {
//                    Label("Treći tab", systemImage: "gear")
//                }
//        }
//    }
//}
//
//
//



//struct ContentView: View {
//
//    @State private var selectedOption = "Opcija 1"
//
//    let options = ["Opcija 1", "Opcija 2", "Opcija 3"]
//
//    var body: some View {
//        VStack(spacing: 20) {
//
//            Text("Izabrano: \(selectedOption)")
//                .font(.headline)
//
//            Picker("Izaberi opciju", selection: $selectedOption) {
//                ForEach(options, id: \.self) { option in
//                    Text(option)
//                }
//            }
//            .pickerStyle(.menu)
//        }
//        .padding()
//    }
//}






//
//struct SidebarMenuView: View {
//    var body: some View {
//        NavigationSplitView {
//            // Sidebar lista
//            List {
//                NavigationLink("Opcije", value: "picker")
//                NavigationLink("Druga stranica", value: "druga")
//                NavigationLink("Treća stranica", value: "treca")
//            }
//            .navigationTitle("Meni")
//        } detail: {
//            // Glavni sadržaj
//            DetailView(selectedTab: "picker")
//        }
//    }
//}
//
//struct DetailView: View {
//    var selectedTab: String
//
//    var body: some View {
//        switch selectedTab {
//        case "picker":
//            ContentView() // tvoj picker
//        case "druga":
//            Text("Druga stranica")
//        case "treca":
//            Text("Treća stranica")
//        default:
//            Text("Izaberi opciju")
//        }
//    }
////}
//struct ZoomableImageView: View {
//    @State private var scale: CGFloat = 1.0
//
//    var body: some View {
//        Image("example") // ime tvoje slike u Assets
//            .resizable()
//            .aspectRatio(contentMode: .fit)
//            .scaleEffect(scale)
//            .gesture(
//                MagnificationGesture()
//                    .onChanged { value in
//                        scale = value
//                    }
//            )
//            .padding()
//    }
//}
