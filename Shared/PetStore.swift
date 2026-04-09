import Foundation

final class PetStore {
    static let shared = PetStore()
    static let suiteName = "group.com.mirajchokshi.tamapet"
    static let petKey = "pet_data"

    private let defaults: UserDefaults

    init() {
        defaults = UserDefaults(suiteName: PetStore.suiteName) ?? .standard
    }

    func load() -> Pet {
        guard let data = defaults.data(forKey: PetStore.petKey),
              var pet = try? JSONDecoder().decode(Pet.self, from: data) else {
            return Pet.newPet()
        }
        pet.applyDecay()
        return pet
    }

    func save(_ pet: Pet) {
        guard let data = try? JSONEncoder().encode(pet) else { return }
        defaults.set(data, forKey: PetStore.petKey)
    }

    func reset(name: String = "Tammy") {
        let pet = Pet.newPet(name: name)
        save(pet)
    }
}
