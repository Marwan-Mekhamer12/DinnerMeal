# 🍽️ DinnerMeal

DinnerMeal is an iOS app for discovering dinner recipes. Browse meals, search by name or category, view full recipe details, and save your favorites for offline access.

Built with **Swift** and **UIKit**, following the **MVVM** architecture with **Combine** for reactive data binding, and designed around **SOLID** principles, **protocol-oriented programming**, and **dependency injection**.

---

## 📱 Features

- 🔍 **Search meals** by name, category, or ingredient
- 📋 **Browse categories** of dinner meals
- 📖 **Detailed recipe view** with ingredients, measurements, and instructions
- ❤️ **Favorites** saved locally with Core Data (available offline)
- ⚡ **Fast image loading** with in-memory caching via `NSCache`
- 🔄 **Reactive UI updates** powered by Combine

---

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| **Swift** | Primary language |
| **UIKit** | User interface (programmatic / storyboard) |
| **MVVM** | Separation of UI, presentation logic, and data |
| **Combine** | Reactive bindings between ViewModels and Views |
| **SOLID** | Clean, maintainable, and scalable code design |
| **Dependency Injection** | Loose coupling and easy testing |
| **Protocols** | Abstractions for services, repositories, and storage |
| **NSCache** | In-memory caching for images and responses |
| **URLComponents & URLQueryItem** | Safe, structured URL building |
| **URLSession** | Networking layer |
| **Core Data** | Local persistence for favorite meals |

---

## 🏗️ Architecture

DinnerMeal follows **MVVM** with a clear separation of responsibilities:

```
┌──────────────┐     binds via Combine     ┌──────────────────┐
│    View      │ ◄──────────────────────── │    ViewModel     │
│ (UIKit VC)   │ ────── user actions ────► │ (@Published)     │
└──────────────┘                           └────────┬─────────┘
                                                    │ depends on protocols
                                                    ▼
                                    ┌───────────────────────────────┐
                                    │   Services / Repositories     │
                                    │  NetworkService  (URLSession) │
                                    │  ImageCache      (NSCache)    │
                                    │  StorageService  (Core Data)  │
                                    └───────────────────────────────┘
```

- **Model** – `Codable` data structures representing meals and categories.
- **View** – `UIViewController`s and `UIView`s, responsible only for displaying data and forwarding user actions.
- **ViewModel** – Holds presentation logic and exposes state through Combine `@Published` properties.
- **Services** – Networking, caching, and persistence, each hidden behind a protocol.

---

## 🧩 Key Design Decisions

### SOLID Principles
- **Single Responsibility** – Each class has one job (e.g., `NetworkService` only fetches data, `ImageCache` only caches images).
- **Open/Closed** – New endpoints or data sources can be added without modifying existing code.
- **Liskov Substitution** – Any conforming type (real or mock) can replace a protocol dependency.
- **Interface Segregation** – Small, focused protocols instead of large ones.
- **Dependency Inversion** – ViewModels depend on abstractions (protocols), not concrete implementations.

### Dependency Injection
Dependencies are injected through initializers, making components testable and swappable:

```swift
protocol MealServiceProtocol {
    func fetchMeals(query: String) -> AnyPublisher<[Meal], Error>
}

final class MealListViewModel {
    @Published private(set) var meals: [Meal] = []
    private let service: MealServiceProtocol
    private var cancellables = Set<AnyCancellable>()

    init(service: MealServiceProtocol) {
        self.service = service
    }
}
```

### Networking with URLComponents
URLs are built safely with `URLComponents` and `URLQueryItem` instead of string concatenation:

```swift
var components = URLComponents(string: "https://api.example.com/search.php")
components?.queryItems = [URLQueryItem(name: "s", value: query)]
```

### Caching with NSCache
Downloaded images are stored in `NSCache`, which automatically evicts items under memory pressure, reducing repeated network calls.

### Persistence with Core Data
Favorite meals are stored with Core Data so users can access them without an internet connection.

---

## 👤 Author

**Your Name**
- GitHub: [@your-username](https://github.com/your-username)
- LinkedIn: [Your Name](https://linkedin.com/in/your-profile)

---
