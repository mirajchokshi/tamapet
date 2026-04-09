import Foundation

enum PetMood: String, Codable, CaseIterable {
    case ecstatic, happy, neutral, sad, hungry, tired, sick

    var emoji: String {
        switch self {
        case .ecstatic: return "🤩"
        case .happy:    return "😊"
        case .neutral:  return "😐"
        case .sad:      return "😢"
        case .hungry:   return "😫"
        case .tired:    return "😴"
        case .sick:     return "🤒"
        }
    }

    var description: String {
        switch self {
        case .ecstatic: return "Feeling amazing!"
        case .happy:    return "Happy and healthy"
        case .neutral:  return "Doing okay"
        case .sad:      return "Needs attention"
        case .hungry:   return "So hungry..."
        case .tired:    return "Very sleepy"
        case .sick:     return "Not feeling well"
        }
    }
}

enum EvolutionStage: Int, Codable, CaseIterable {
    case egg = 0, baby, child, teen, adult

    var name: String {
        switch self {
        case .egg:   return "Egg"
        case .baby:  return "Baby"
        case .child: return "Child"
        case .teen:  return "Teen"
        case .adult: return "Adult"
        }
    }

    var daysRequired: Int {
        switch self {
        case .egg:   return 0
        case .baby:  return 1
        case .child: return 3
        case .teen:  return 7
        case .adult: return 14
        }
    }
}

struct Pet: Codable {
    var name: String
    var hunger: Double
    var happiness: Double
    var energy: Double
    var lastUpdated: Date
    var age: Int
    var evolutionStage: Int
    var isSleeping: Bool
    var sleepStarted: Date?
    var birthDate: Date

    var stage: EvolutionStage {
        EvolutionStage(rawValue: evolutionStage) ?? .egg
    }

    var isAlive: Bool {
        hunger > 0.05 && happiness > 0.05
    }

    var mood: PetMood {
        if !isAlive { return .sick }
        if energy < 0.15 { return .tired }
        if hunger < 0.15 { return .hungry }
        if happiness < 0.2 { return .sad }

        let avg = (hunger + happiness + energy) / 3.0
        if avg > 0.8 { return .ecstatic }
        if avg > 0.5 { return .happy }
        return .neutral
    }

    var character: String {
        switch stage {
        case .egg:
            return "🥚"
        case .baby:
            return "🐣"
        case .child:
            switch mood {
            case .tired:                    return "😴"
            case .sad, .hungry, .sick:      return "😢"
            default:                        return "🐥"
            }
        case .teen:
            switch mood {
            case .sad, .hungry, .sick:      return "😤"
            default:                        return "🐤"
            }
        case .adult:
            switch mood {
            case .sick:                     return "🤒"
            case .sad, .hungry:             return "😤"
            default:                        return "🐔"
            }
        }
    }

    static func newPet(name: String = "Tammy") -> Pet {
        let now = Date()
        return Pet(
            name: name,
            hunger: 0.8,
            happiness: 0.8,
            energy: 0.8,
            lastUpdated: now,
            age: 0,
            evolutionStage: 0,
            isSleeping: false,
            sleepStarted: nil,
            birthDate: now
        )
    }

    // MARK: - Decay

    static let hungerDecayPerHour: Double = 0.10
    static let happinessDecayPerHour: Double = 0.08
    static let energyDecayPerHour: Double = 0.06
    static let sleepDurationHours: Double = 2.0

    mutating func applyDecay() {
        let now = Date()
        let hours = now.timeIntervalSince(lastUpdated) / 3600.0
        guard hours > 0 else { return }

        hunger = max(0, hunger - Pet.hungerDecayPerHour * hours)
        happiness = max(0, happiness - Pet.happinessDecayPerHour * hours)

        // Energy doesn't decay while sleeping
        if isSleeping, let sleepStart = sleepStarted {
            let sleepElapsed = now.timeIntervalSince(sleepStart) / 3600.0
            if sleepElapsed >= Pet.sleepDurationHours {
                isSleeping = false
                sleepStarted = nil
                // Decay only the time after sleep ended
                let awakeHours = hours - (Pet.sleepDurationHours - lastUpdated.timeIntervalSince(sleepStart) / 3600.0)
                if awakeHours > 0 {
                    energy = max(0, energy - Pet.energyDecayPerHour * awakeHours)
                }
            }
            // Still sleeping — no energy decay
        } else {
            energy = max(0, energy - Pet.energyDecayPerHour * hours)
        }

        // Update age
        let daysSinceBirth = Calendar.current.dateComponents([.day], from: birthDate, to: now).day ?? 0
        age = daysSinceBirth

        // Check evolution
        for stage in EvolutionStage.allCases.reversed() {
            if age >= stage.daysRequired {
                evolutionStage = stage.rawValue
                break
            }
        }

        lastUpdated = now
    }

    // MARK: - Actions

    mutating func feed() {
        applyDecay()
        hunger = min(1, hunger + 0.4)
        energy = max(0, energy - 0.05)
        lastUpdated = Date()
    }

    mutating func play() {
        applyDecay()
        happiness = min(1, happiness + 0.3)
        energy = max(0, energy - 0.15)
        hunger = max(0, hunger - 0.1)
        lastUpdated = Date()
    }

    mutating func sleep() {
        applyDecay()
        energy = min(1, energy + 0.5)
        isSleeping = true
        sleepStarted = Date()
        lastUpdated = Date()
    }
}
