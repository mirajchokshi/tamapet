import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var pet: Pet = PetStore.shared.load()
    @State private var showReset = false
    @State private var newName = ""
    @State private var feedBounce = false
    @State private var playBounce = false
    @State private var sleepBounce = false

    let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color(hex: "0D0D0D").ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    petDisplay
                    statsSection
                    actionButtons
                    infoSection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
        }
        .onReceive(timer) { _ in
            refreshPet()
        }
        .onAppear {
            refreshPet()
        }
        .alert("New Pet", isPresented: $showReset) {
            TextField("Pet name", text: $newName)
            Button("Hatch!") {
                let name = newName.isEmpty ? "Tammy" : newName
                PetStore.shared.reset(name: name)
                pet = PetStore.shared.load()
                reloadWidget()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Give your new pet a name")
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("TamaPet")
                    .font(.title.bold())
                    .foregroundColor(.white)
                Text(pet.isAlive ? pet.mood.description : "Your pet has passed away...")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            Spacer()
            Button {
                showReset = true
                newName = ""
            } label: {
                Image(systemName: "arrow.counterclockwise.circle.fill")
                    .font(.title2)
                    .foregroundColor(.gray)
            }
        }
    }

    // MARK: - Pet Display

    private var petDisplay: some View {
        VStack(spacing: 12) {
            Text(pet.character)
                .font(.system(size: 100))
                .shadow(color: moodGlowColor.opacity(0.6), radius: 20)
                .scaleEffect(pet.isSleeping ? 0.9 : 1.0)
                .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: pet.isSleeping)

            Text(pet.name)
                .font(.title2.bold())
                .foregroundColor(.white)

            HStack(spacing: 16) {
                Label(pet.stage.name, systemImage: "star.fill")
                    .font(.caption)
                    .foregroundColor(.yellow)
                Label("Day \(pet.age)", systemImage: "calendar")
                    .font(.caption)
                    .foregroundColor(.gray)
                if pet.isSleeping {
                    Label("Sleeping", systemImage: "moon.zzz.fill")
                        .font(.caption)
                        .foregroundColor(.indigo)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(hex: "1A1A1A"))
        )
    }

    // MARK: - Stats

    private var statsSection: some View {
        VStack(spacing: 12) {
            StatBar(label: "Hunger", value: pet.hunger, color: .orange, icon: "fork.knife")
            StatBar(label: "Happiness", value: pet.happiness, color: .pink, icon: "heart.fill")
            StatBar(label: "Energy", value: pet.energy, color: .cyan, icon: "bolt.fill")
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "1A1A1A"))
        )
    }

    // MARK: - Actions

    private var actionButtons: some View {
        HStack(spacing: 12) {
            ActionButton(
                title: "Feed",
                icon: "fork.knife",
                color: .orange,
                bouncing: $feedBounce
            ) {
                pet.feed()
                savePet()
                feedBounce = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { feedBounce = false }
            }

            ActionButton(
                title: "Play",
                icon: "gamecontroller.fill",
                color: .pink,
                bouncing: $playBounce
            ) {
                pet.play()
                savePet()
                playBounce = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { playBounce = false }
            }

            ActionButton(
                title: "Sleep",
                icon: "moon.zzz.fill",
                color: .indigo,
                bouncing: $sleepBounce
            ) {
                pet.sleep()
                savePet()
                sleepBounce = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { sleepBounce = false }
            }
        }
        .disabled(!pet.isAlive)
        .opacity(pet.isAlive ? 1 : 0.4)
    }

    // MARK: - Info

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Evolution Path")
                .font(.headline)
                .foregroundColor(.white)

            HStack(spacing: 0) {
                ForEach(EvolutionStage.allCases, id: \.rawValue) { stage in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(pet.evolutionStage >= stage.rawValue ? Color.yellow : Color.gray.opacity(0.3))
                            .frame(width: 10, height: 10)
                        Text(stage.name)
                            .font(.caption2)
                            .foregroundColor(pet.evolutionStage >= stage.rawValue ? .white : .gray)
                    }
                    if stage != .adult {
                        Rectangle()
                            .fill(pet.evolutionStage > stage.rawValue ? Color.yellow : Color.gray.opacity(0.3))
                            .frame(height: 2)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: "1A1A1A"))
        )
    }

    // MARK: - Helpers

    private var moodGlowColor: Color {
        switch pet.mood {
        case .ecstatic: return .yellow
        case .happy:    return .green
        case .neutral:  return .blue
        case .sad:      return .purple
        case .hungry:   return .orange
        case .tired:    return .indigo
        case .sick:     return .red
        }
    }

    private func refreshPet() {
        pet = PetStore.shared.load()
        savePet()
    }

    private func savePet() {
        PetStore.shared.save(pet)
        reloadWidget()
    }

    private func reloadWidget() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}

// MARK: - Stat Bar

struct StatBar: View {
    let label: String
    let value: Double
    let color: Color
    let icon: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 20)

            Text(label)
                .font(.subheadline)
                .foregroundColor(.gray)
                .frame(width: 72, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * CGFloat(value), height: 8)
                        .animation(.spring(response: 0.4), value: value)
                }
            }
            .frame(height: 8)

            Text("\(Int(value * 100))%")
                .font(.caption.monospacedDigit())
                .foregroundColor(.white)
                .frame(width: 36, alignment: .trailing)
        }
    }
}

// MARK: - Action Button

struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    @Binding var bouncing: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.caption.bold())
            }
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(color.opacity(0.15))
            )
            .scaleEffect(bouncing ? 1.1 : 1.0)
            .animation(.spring(response: 0.3), value: bouncing)
        }
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255
        )
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
