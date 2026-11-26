# IOS-BosniaRoadTraffic


[PDF version of graduation thesis](diplomski/finalna_verzija/Novi_Novi_Finalni_zavrsni_rad_Haseljic_Eldar.pdf)

[Word version of graduation thesis](diplomski/finalna_verzija/Novi_Novi_Finalni_zavrsni_rad_Haseljic_Eldar.docx)

[PowerPoint presentation of graduation thesis](diplomski/finalna_verzija/Presentation1.pptx)

## Architecture

SwiftUI app (iOS 18+) organised per Clean Architecture with the Coordinator pattern. Dependencies are managed with Swift Package Manager (Firebase).

| Folder | Contents |
|--------|----------|
| `App/` | `@main` app, `Info.plist`, dependency container (`DI/AppContainer`) |
| `Domain/` | Entities, repository and service protocols, use cases. No framework dependencies. |
| `Data/` | Firestore data source, Core Data cache, repository implementations, location and network services |
| `Presentation/` | SwiftUI screens and `@Observable` view models (Home, Radars, RoadConditions, Details, Filter, Report) |
| `Navigation/` | Coordinators (`AppCoordinator`, `RadarsCoordinator`, `RoadConditionsCoordinator`), routes and the `NavigationStack` host |
| `Core/` | Small shared extensions |
| `Resources/` | Asset catalogs and localizations |

Dependency direction: `Presentation` and `Navigation` → `Domain` ← `Data`. View models never present screens; they call a navigation protocol that the coordinators implement.
