import SwiftUI
import SDWebImageSwiftUI


import AudioToolbox

struct RestSound1Player {
    static func playStartSound() {
        // Klik zvuk kad krene odmor
        AudioServicesPlaySystemSound(1104) // "Tock" / tap sound
    }
    
    static func playEndSound() {
        // Zvuk kad istekne odmor
        AudioServicesPlaySystemSound(1005) // SMS tone / alert style
    }
    static func playTickSound() {
        // kratko "tock" na svaku sekundu
        AudioServicesPlaySystemSound(1103)
    }
}

struct DailyChallengeView: View {
    @State private var daily: DailyChallengeDto?
    @State private var isLoading = true
    //@State private var isCompleted = false
    @State private var showChallenge = false
    
    
    @State private var restDuration: Int = 30
    @State private var remainingRestTime: Int = 30
    @State private var isRestRunning: Bool = false
    @State private var restTimer: Timer?
    
    private let service = DailyChallengeService()
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack {
                if isLoading {
                    ProgressView("Loading Challenge...")
                        .padding()
                } else if let daily = daily {
                    ScrollView {
                        VStack(spacing: 22) {
                            // MARK: - CHALLENGE CARD
                            VStack(spacing: 14) {

                                // Badge sa ikonicom
                                HStack(spacing: 6) {
                                    Image(systemName: "flame.fill")
                                        .foregroundColor(.white)
                                        .font(.subheadline)

                                    Text("Danasnji izazov")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6)
                                .background(Color.orange.opacity(0.9))
                                .clipShape(Capsule())

                                // Challenge tekst
                                Text(daily.challengeText)
                                    .font(.body)
                                    .fontWeight(.medium)
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                                    .padding(.top, 4)
                            }
                            .padding(.vertical, 18)
                            .frame(maxWidth: .infinity)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.orange.opacity(0.9),
                                        Color.orange.opacity(0.7)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(22)
                            .shadow(color: Color.orange.opacity(0.35),
                                    radius: 10, x: 0, y: 6)
                            .scaleEffect(showChallenge ? 1 : 0.94)
                            .opacity(showChallenge ? 1 : 0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.85), value: showChallenge)
                            .onAppear {
                                showChallenge = true
                            }

                            
                            // MARK: - IMAGE CARD
                            if let url = URL(string: daily.imageUrl) {
                                WebImage(url: url)
                                    .resizable()                                            .scaledToFit()                       //  umesto .fill
                                            .frame(maxWidth: .infinity)         // koristi širinu iz VStack + padding
                                            .cornerRadius(22)
                                            .shadow(radius: 8, y: 6)
                            } else {
                                RoundedRectangle(cornerRadius: 22)
                                    .fill(Color.gray.opacity(0.15))
                                    .frame(height: 280)
                                    .overlay(
                                        Image(systemName: "photo")
                                            .font(.largeTitle)
                                            .foregroundColor(.gray)
                                    )
                                    .shadow(radius: 6, y: 4)
                            }

                            // MARK: - TITLE + DESCRIPTION
                            VStack(alignment: .center, spacing: 8) {
                                Text(daily.title)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                Text(daily.description)
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.horizontal, 22)
                            .frame(maxWidth: .infinity, alignment: .center)
                            
                            // MARK: - Rest timer
                            VStack(alignment: .center, spacing: 12) {
                                Text("Rest timer")
                                    .font(.headline)
                                
                                
                                // dugmići 30 / 45 / 60
                                HStack(spacing: 8) {
                                    ForEach([30, 45, 60], id: \.self) { seconds in
                                        Button(action: {
                                            selectRestDuration(seconds)
                                        }) {
                                            Text("\(seconds)s")
                                                .font(.subheadline)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .fill(restDuration == seconds ? Color.blue : Color(.secondarySystemBackground))
                                                )
                                                .foregroundColor(restDuration == seconds ? .white : .primary)
                                        }
                                    }
                                }

                                // veliki timer na sredini
                                HStack {
                                    Spacer()
                                    Text(timeString(from: remainingRestTime))
                                        .font(.system(size: 36, weight: .bold))
                                        .monospacedDigit()
                                    Spacer()
                                }
                                .padding(.top, 4)

                                // status + Start / Stop
                                VStack(alignment: .center, spacing: 6) {
                                    Text(isRestRunning ? "Resting... breathe and get ready for the next set." : "Ready for the next set.")
                                        .font(.footnote)
                                        .foregroundColor(.secondary)

                                    Button(action: {
                                        if isRestRunning {
                                            stopRestTimer(playEndSound: false)
                                        } else {
                                            startRestTimer()
                                        }
                                    }) {
                                        Text(isRestRunning ? "Stop" : "Start")
                                            .font(.headline)
                                            .foregroundColor(.white)
                                            .padding()
                                            .frame(maxWidth: .infinity)
                                            .background(isRestRunning ? Color.red : Color.blue)
                                            .cornerRadius(12)
                                    }
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                            )

                        }
                        
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 24)
                    }
                } else {
                    Text("No challenge available.")
                        .foregroundColor(.secondary)
                }
            }
        }
        .onAppear(perform: loadDaily)
        .navigationTitle("Daily Challenge")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func loadDaily() {
        service.fetchDailyChallenge { dto in
            DispatchQueue.main.async {
                self.showChallenge = false     // reset
                            self.daily = dto
                            self.isLoading = false
                            // opet trigger – mali delay da bude vidljivo
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                self.showChallenge = true
                            }
            }
        }
    }
    
    private func selectRestDuration(_ seconds: Int) {
        restDuration = seconds
        remainingRestTime = seconds

        // ako je već radio timer, zaustavi ga bez zvuka
        if isRestRunning {
            stopRestTimer(playEndSound: false)
        }
    }

    private func startRestTimer() {
        // ako već radi, ne pokrećemo opet
        guard !isRestRunning else { return }

        // ako je izbrojao do 0, vrati remaining na izabranu dužinu
        if remainingRestTime <= 0 {
            remainingRestTime = restDuration
        }

        isRestRunning = true
        RestSound1Player.playStartSound()

        // poništi stari timer
        restTimer?.invalidate()

        restTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if remainingRestTime > 0 {
                remainingRestTime -= 1
                RestSound1Player.playTickSound()   // tik svaku sekundu
            } else {
                stopRestTimer(playEndSound: true)
            }
        }
    }

    private func stopRestTimer(playEndSound: Bool) {
        restTimer?.invalidate()
        restTimer = nil
        isRestRunning = false
        remainingRestTime = 0

        if playEndSound {
            RestSound1Player.playEndSound()
        }
    }

    private func timeString(from seconds: Int) -> String {
        let clamped = max(seconds, 0)
        let m = clamped / 60
        let s = clamped % 60
        return String(format: "%02d:%02d", m, s)
    }
}


