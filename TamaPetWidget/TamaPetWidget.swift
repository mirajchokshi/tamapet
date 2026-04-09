import WidgetKit
import SwiftUI

// MARK: - Timeline Entry

struct PetEntry: TimelineEntry {
    let date: Date
    let pet: Pet
}

// MARK: - Timeline Provider

struct PetTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> PetEntry {
        PetEntry(date: .now, pet: .newPet())
    }

    func getSnapshot(in context: Context, completion: @escaping (PetEntry) -> Void) {
        let pet = PetStore.shared.load()
        completion(PetEntry(date: .now, pet: pet))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PetEntry>) -> Void) {
        var entries: [PetEntry] = []
        var pet = PetStore.shared.load()
        let now = Date()

        // Generate entries every 30 minutes for the next 4 hours
        for minuteOffset in stride(from: 0, through: 240, by: 30) {
            let entryDate = Calendar.current.date(byAdding: .minute, value: minuteOffset, to: now)!
            var futurePet = pet
            futurePet.lastUpdated = pet.lastUpdated
            // Simulate decay to the future time
            let hours = entryDate.timeIntervalSince(pet.lastUpdated) / 3600.0
            if hours > 0 {
                futurePet.hunger = max(0, pet.hunger - Pet.hungerDecayPerHour * hours)
                futurePet.happiness = max(0, pet.happiness - Pet.happinessDecayPerHour * hours)
                if !futurePet.isSleeping {
                    futurePet.energy = max(0, pet.energy - Pet.energyDecayPerHour * hours)
                }
            }
            entries.append(PetEntry(date: entryDate, pet: futurePet))
        }

        let timeline = Timeline(entries: entries, policy: .after(
            Calendar.current.date(byAdding: .hour, value: 4, to: now)!
        ))
        completion(timeline)
    }
}

// MARK: - Widget Views

struct PetWidgetSmallView: View {
    let pet: Pet

    var body: some View {
        VStack(spacing: 6) {
            Text(pet.character)
                .font(.system(size: 40))

            Text(pet.name)
                .font(.caption.bold())
                .foregroundColor(.white)

            Text(pet.mood.emoji + " " + pet.mood.rawValue.capitalized)
                .font(.system(size: 9))
                .foregroundColor(.gray)

            HStack(spacing: 4) {
                MiniBar(value: pet.hunger, color: .orange)
                MiniBar(value: pet.happiness, color: .pink)
                MiniBar(value: pet.energy, color: .cyan)
            }
            .padding(.horizontal, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: "1A1A1A"))
    }
}

struct PetWidgetMediumView: View {
    let pet: Pet

    var body: some View {
        HStack(spacing: 16) {
            // Left: Pet character
            VStack(spacing: 6) {
                Text(pet.character)
                    .font(.system(size: 50))
                Text(pet.name)
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                Text(pet.mood.description)
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)

            // Right: Stats
            VStack(alignment: .leading, spacing: 8) {
                WidgetStatRow(icon: "fork.knife", label: "Hunger", value: pet.hunger, color: .orange)
                WidgetStatRow(icon: "heart.fill", label: "Happy", value: pet.happiness, color: .pink)
                WidgetStatRow(icon: "bolt.fill", label: "Energy", value: pet.energy, color: .cyan)

                Spacer()

                HStack(spacing: 8) {
                    Label(pet.stage.name, systemImage: "star.fill")
                        .font(.system(size: 9))
                        .foregroundColor(.yellow)
                    Label("Day \(pet.age)", systemImage: "calendar")
                        .font(.system(size: 9))
                        .foregroundColor(.gray)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: "1A1A1A"))
    }
}

struct WidgetStatRow: View {
    let icon: String
    let label: String
    let value: Double
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 10))
                .foregroundColor(color)
                .frame(width: 14)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 9))
                    .foregroundColor(.gray)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.white.opacity(0.1))
                        RoundedRectangle(cornerRadius: 2)
                            .fill(color)
                            .frame(width: geo.size.width * CGFloat(value))
                    }
                }
                .frame(height: 4)
            }
        }
    }
}

struct MiniBar: View {
    let value: Double
    let color: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.white.opacity(0.1))
                RoundedRectangle(cornerRadius: 2)
                    .fill(color)
                    .frame(width: geo.size.width * CGFloat(value))
            }
        }
        .frame(height: 4)
    }
}

// MARK: - Widget Configuration

struct TamaPetWidget: Widget {
    let kind: String = "TamaPetWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PetTimelineProvider()) { entry in
            if #available(iOSApplicationExtension 17.0, *) {
                PetWidgetEntryView(entry: entry)
                    .containerBackground(Color(hex: "1A1A1A"), for: .widget)
            } else {
                PetWidgetEntryView(entry: entry)
            }
        }
        .configurationDisplayName("TamaPet")
        .description("Keep an eye on your virtual pet!")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct PetWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: PetEntry

    var body: some View {
        switch family {
        case .systemMedium:
            PetWidgetMediumView(pet: entry.pet)
        default:
            PetWidgetSmallView(pet: entry.pet)
        }
    }
}

// MARK: - Widget Bundle & Color Extension

@main
struct TamaPetWidgetBundle: WidgetBundle {
    var body: some Widget {
        TamaPetWidget()
    }
}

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
