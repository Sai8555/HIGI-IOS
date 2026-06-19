# HIGI - Complete Folder Structure

## Phase 3: Project Organization

```
Xperiment/
├── Xperiment/ (Main App Target)
│   ├── LaunchAnimationView.swift ✓ (Already created)
│   ├── ContentView.swift ✓ (Already created)
│   ├── XperimentApp.swift ✓ (Already updated)
│   │
│   ├── App/
│   │   ├── AppDelegate.swift
│   │   ├── SceneDelegate.swift
│   │   └── AppCoordinator.swift
│   │
│   ├── Core/
│   │   ├── DIContainer.swift
│   │   ├── AppConfig.swift
│   │   ├── AppError.swift
│   │   └── Constants.swift
│   │
│   ├── Models/
│   │   ├── Domain/
│   │   │   ├── Device.swift
│   │   │   ├── BatteryHealth.swift
│   │   │   ├── Performance.swift
│   │   │   ├── StorageAnalysis.swift
│   │   │   ├── Insight.swift
│   │   │   ├── User.swift
│   │   │   └── AppSettings.swift
│   │   └── API/
│   │       ├── APIModels.swift
│   │       └── DTOs.swift
│   │
│   ├── ViewModels/
│   │   ├── Dashboard/
│   │   │   ├── DashboardViewModel.swift
│   │   │   ├── DashboardCoordinator.swift
│   │   │   └── DeviceSelectorViewModel.swift
│   │   ├── Battery/
│   │   │   ├── BatteryViewModel.swift
│   │   │   └── BatteryCoordinator.swift
│   │   ├── Performance/
│   │   │   ├── PerformanceViewModel.swift
│   │   │   └── PerformanceCoordinator.swift
│   │   ├── Storage/
│   │   │   ├── StorageViewModel.swift
│   │   │   └── StorageCoordinator.swift
│   │   ├── Timeline/
│   │   │   ├── TimelineViewModel.swift
│   │   │   └── TimelineCoordinator.swift
│   │   ├── Insights/
│   │   │   ├── InsightsViewModel.swift
│   │   │   └── InsightsCoordinator.swift
│   │   ├── Devices/
│   │   │   ├── DevicesViewModel.swift
│   │   │   └── DevicesCoordinator.swift
│   │   ├── Settings/
│   │   │   ├── SettingsViewModel.swift
│   │   │   └── SettingsCoordinator.swift
│   │   └── Shared/
│   │       ├── RootViewModel.swift
│   │       └── AppStateViewModel.swift
│   │
│   ├── Services/
│   │   ├── Device/
│   │   │   ├── DeviceMonitorService.swift
│   │   │   └── DeviceMonitorServiceProtocol.swift
│   │   ├── Battery/
│   │   │   ├── BatteryService.swift
│   │   │   └── BatteryServiceProtocol.swift
│   │   ├── Performance/
│   │   │   ├── PerformanceService.swift
│   │   │   └── PerformanceServiceProtocol.swift
│   │   ├── Storage/
│   │   │   ├── StorageService.swift
│   │   │   └── StorageServiceProtocol.swift
│   │   ├── Analytics/
│   │   │   ├── AnalyticsService.swift
│   │   │   └── AnalyticsServiceProtocol.swift
│   │   ├── Insight/
│   │   │   ├── InsightService.swift
│   │   │   └── InsightServiceProtocol.swift
│   │   ├── Sync/
│   │   │   ├── CloudSyncService.swift
│   │   │   └── CloudSyncServiceProtocol.swift
│   │   └── Notification/
│   │       ├── NotificationService.swift
│   │       └── NotificationServiceProtocol.swift
│   │
│   ├── Repositories/
│   │   ├── Device/
│   │   │   ├── DeviceRepository.swift
│   │   │   └── DeviceRepositoryProtocol.swift
│   │   ├── Battery/
│   │   │   ├── BatteryRepository.swift
│   │   │   └── BatteryRepositoryProtocol.swift
│   │   ├── Performance/
│   │   │   ├── PerformanceRepository.swift
│   │   │   └── PerformanceRepositoryProtocol.swift
│   │   ├── Storage/
│   │   │   ├── StorageRepository.swift
│   │   │   └── StorageRepositoryProtocol.swift
│   │   ├── Insight/
│   │   │   ├── InsightRepository.swift
│   │   │   └── InsightRepositoryProtocol.swift
│   │   └── Settings/
│   │       ├── SettingsRepository.swift
│   │       └── SettingsRepositoryProtocol.swift
│   │
│   ├── Persistence/
│   │   ├── CoreData/
│   │   │   ├── CoreDataManager.swift
│   │   │   ├── PersistenceController.swift
│   │   │   ├── Entities/
│   │   │   │   ├── DeviceCoreData.swift
│   │   │   │   ├── BatteryHealthCoreData.swift
│   │   │   │   ├── PerformanceSnapshotCoreData.swift
│   │   │   │   ├── StorageAnalysisCoreData.swift
│   │   │   │   └── InsightCoreData.swift
│   │   │   └── HIGI.xcdatamodeld/
│   │   │       └── HIGI.xcdatamodel/
│   │   ├── UserDefaults/
│   │   │   ├── UserDefaultsManager.swift
│   │   │   └── AppPreferences.swift
│   │   ├── FileCache/
│   │   │   └── FileCacheManager.swift
│   │   └── CloudKit/
│   │       └── CloudKitManager.swift
│   │
│   ├── UI/
│   │   ├── Components/
│   │   │   ├── Glass/
│   │   │   │   ├── GlassView.swift
│   │   │   │   ├── GlassCardView.swift
│   │   │   │   ├── GlassScrollView.swift
│   │   │   │   └── GlassModifier.swift
│   │   │   ├── Common/
│   │   │   │   ├── LoadingView.swift
│   │   │   │   ├── ErrorView.swift
│   │   │   │   ├── EmptyStateView.swift
│   │   │   │   ├── TopTabBar.swift
│   │   │   │   ├── FloatingActionButton.swift
│   │   │   │   ├── HorizontalScroller.swift
│   │   │   │   └── RefreshControl.swift
│   │   │   ├── Cards/
│   │   │   │   ├── DeviceCardView.swift
│   │   │   │   ├── MetricCardView.swift
│   │   │   │   ├── HealthScoreCardView.swift
│   │   │   │   ├── QuickActionCardView.swift
│   │   │   │   └── InsightCardView.swift
│   │   │   ├── Charts/
│   │   │   │   ├── LineChartView.swift
│   │   │   │   ├── BarChartView.swift
│   │   │   │   ├── PieChartView.swift
│   │   │   │   ├── AreaChartView.swift
│   │   │   │   └── ChartLegend.swift
│   │   │   ├── Progress/
│   │   │   │   ├── CircularProgressView.swift
│   │   │   │   ├── LinearProgressView.swift
│   │   │   │   ├── HealthScoreIndicator.swift
│   │   │   │   └── AnimatedPercentageView.swift
│   │   │   ├── Indicators/
│   │   │   │   ├── StatusBadge.swift
│   │   │   │   ├── ThermalIndicator.swift
│   │   │   │   ├── BatteryIndicator.swift
│   │   │   │   └── StorageIndicator.swift
│   │   │   └── Modifiers/
│   │   │       ├── GlassModifier.swift
│   │   │       ├── ShadowModifier.swift
│   │   │       ├── LoadingModifier.swift
│   │   │       ├── AnimationModifier.swift
│   │   │       └── AccessibilityModifier.swift
│   │   │
│   │   ├── Design/
│   │   │   ├── Colors.swift
│   │   │   ├── Typography.swift
│   │   │   ├── Spacing.swift
│   │   │   ├── Shadows.swift
│   │   │   ├── Gradients.swift
│   │   │   └── Tokens.swift
│   │   │
│   │   └── Screens/
│   │       ├── Dashboard/
│   │       │   ├── DashboardView.swift
│   │       │   ├── DashboardHeroView.swift
│   │       │   ├── DeviceHealthCarouselView.swift
│   │       │   ├── QuickActionsView.swift
│   │       │   ├── DailyInsightView.swift
│   │       │   └── DashboardDetailView.swift
│   │       ├── Battery/
│   │       │   ├── BatteryMainView.swift
│   │       │   ├── BatteryHealthView.swift
│   │       │   ├── BatteryAnalyticsView.swift
│   │       │   ├── ChargingHistoryView.swift
│   │       │   ├── BatteryRecommendationsView.swift
│   │       │   └── BatteryDetailView.swift
│   │       ├── Performance/
│   │       │   ├── PerformanceMainView.swift
│   │       │   ├── CPUMemoryView.swift
│   │       │   ├── ThermalStateView.swift
│   │       │   ├── PerformanceTrendsView.swift
│   │       │   ├── ProcessListView.swift
│   │       │   └── PerformanceDetailView.swift
│   │       ├── Storage/
│   │       │   ├── StorageMainView.swift
│   │       │   ├── StorageBreakdownView.swift
│   │       │   ├── LargeFilesView.swift
│   │       │   ├── CleanupRecommendationsView.swift
│   │       │   ├── DuplicateFilesView.swift
│   │       │   └── StorageDetailView.swift
│   │       ├── Timeline/
│   │       │   ├── TimelineMainView.swift
│   │       │   ├── TimelineSelectorView.swift
│   │       │   ├── HistoricalChartsView.swift
│   │       │   ├── WeeklyReportView.swift
│   │       │   ├── MonthlyReportView.swift
│   │       │   └── TimelineDetailView.swift
│   │       ├── Insights/
│   │       │   ├── InsightsMainView.swift
│   │       │   ├── InsightCardListView.swift
│   │       │   ├── InsightDetailView.swift
│   │       │   ├── RecommendationListView.swift
│   │       │   └── InsightsDetailView.swift
│   │       ├── Devices/
│   │       │   ├── DevicesMainView.swift
│   │       │   ├── DeviceListView.swift
│   │       │   ├── DeviceDetailView.swift
│   │       │   ├── AddDeviceView.swift
│   │       │   ├── CompareDevicesView.swift
│   │       │   └── DeviceSettingsView.swift
│   │       └── Settings/
│   │           ├── SettingsMainView.swift
│   │           ├── NotificationSettingsView.swift
│   │           ├── PrivacySettingsView.swift
│   │           ├── ThemeSettingsView.swift
│   │           ├── DataManagementView.swift
│   │           ├── HelpSupportView.swift
│   │           └── AboutView.swift
│   │
│   ├── Utils/
│   │   ├── Extensions/
│   │   │   ├── Color+Extensions.swift
│   │   │   ├── Date+Extensions.swift
│   │   │   ├── NumberFormatter+Extensions.swift
│   │   │   ├── Device+Extensions.swift
│   │   │   └── View+Extensions.swift
│   │   ├── Helpers/
│   │   │   ├── DateFormatter.swift
│   │   │   ├── ByteFormatter.swift
│   │   │   ├── PercentageCalculator.swift
│   │   │   ├── TimeCalculator.swift
│   │   │   └── ValidationHelper.swift
│   │   ├── Timer/
│   │   │   └── RefreshTimerManager.swift
│   │   └── Animations/
│   │       ├── AnimationPresets.swift
│   │       └── TransitionPresets.swift
│   │
│   ├── Localization/
│   │   ├── Localizable.strings
│   │   ├── Localizable.stringsdict
│   │   └── Strings/
│   │       └── StringConstants.swift
│   │
│   ├── Assets.xcassets/
│   │   ├── AppIcon
│   │   ├── LaunchScreen
│   │   ├── Colors (Color Sets)
│   │   ├── Icons (SF Symbols + Custom)
│   │   ├── Illustrations
│   │   └── Gradients
│   │
│   └── LaunchScreen.storyboard
│
├── XperimentTests/
│   ├── UnitTests/
│   │   ├── Services/
│   │   │   ├── BatteryServiceTests.swift
│   │   │   ├── PerformanceServiceTests.swift
│   │   │   ├── StorageServiceTests.swift
│   │   │   └── InsightServiceTests.swift
│   │   ├── ViewModels/
│   │   │   ├── DashboardViewModelTests.swift
│   │   │   ├── BatteryViewModelTests.swift
│   │   │   └── SettingsViewModelTests.swift
│   │   ├── Repositories/
│   │   │   ├── BatteryRepositoryTests.swift
│   │   │   └── StorageRepositoryTests.swift
│   │   ├── Models/
│   │   │   ├── DeviceTests.swift
│   │   │   ├── BatteryHealthTests.swift
│   │   │   └── InsightTests.swift
│   │   └── Utils/
│   │       ├── ByteFormatterTests.swift
│   │       └── DateExtensionTests.swift
│   │
│   ├── Mock/
│   │   ├── MockDeviceMonitorService.swift
│   │   ├── MockBatteryService.swift
│   │   ├── MockPerformanceService.swift
│   │   ├── MockStorageService.swift
│   │   ├── MockRepositories.swift
│   │   └── MockData.swift
│   │
│   └── XperimentTests.swift (existing)
│
├── XperimentUITests/
│   ├── UITests/
│   │   ├── DashboardUITests.swift
│   │   ├── BatteryScreenUITests.swift
│   │   ├── SettingsUITests.swift
│   │   ├── NavigationUITests.swift
│   │   └── MultiDeviceUITests.swift
│   ├── XperimentUITests.swift (existing)
│   └── XperimentUITestsLaunchTests.swift (existing)
│
├── Xperiment.xcodeproj/
│   ├── project.pbxproj
│   └── ...
│
├── Documentation/
│   ├── API.md
│   ├── DEVELOPER_GUIDE.md
│   ├── ARCHITECTURE_DEEP_DIVE.md
│   └── TROUBLESHOOTING.md
│
├── Scripts/
│   ├── build.sh
│   ├── test.sh
│   ├── lint.sh
│   └── release.sh
│
└── README.md
```

## Key Organizational Principles

### 1. **Separation of Concerns**
- UI (Views) completely separated from business logic (ViewModels, Services)
- Services handle domain logic, repositories handle data access
- Each layer has clear responsibilities

### 2. **Feature-Based Organization**
- Each major feature has own folder (Battery, Storage, Performance, etc.)
- Related files grouped together (ViewModel, Coordinator, protocol)
- Easy to locate feature code

### 3. **Reusability**
- Common components in `UI/Components`
- Design system in `UI/Design`
- Utilities in `Utils`
- Extensions in `Utils/Extensions`

### 4. **Testability**
- Protocols for all services and repositories
- Mock implementations for testing
- Dependency injection throughout

### 5. **Scalability**
- Can add new features without touching existing code
- Services are loosely coupled
- Coordinator pattern enables easy navigation expansion

### 6. **Documentation**
- Separate docs folder for architecture guides
- In-code documentation for complex logic
- README at root level

---

## Naming Conventions

### Files
- ViewModels: `{FeatureName}ViewModel.swift`
- Services: `{FeatureName}Service.swift` + `{FeatureName}ServiceProtocol.swift`
- Repositories: `{FeatureName}Repository.swift` + `{FeatureName}RepositoryProtocol.swift`
- Views: `{FeatureName}View.swift` or `{ScreenName}View.swift`
- Models: Domain models named directly (e.g., `Device.swift`, `BatteryHealth.swift`)

### Classes/Structs
- Follow Swift naming conventions (PascalCase)
- Use descriptive names (`BatteryHealthAnalyzer` vs `BatteryHelper`)
- Protocols end with `Protocol` or start with `Capable`

### Variables/Functions
- Use camelCase
- Descriptive names that explain intent
- Boolean properties start with `is` or `has`

---

## Implementation Priority

### Phase 3.1: Core Foundation
- ✅ Already done: App entry, Launch animation
- Create Core layer (DIContainer, AppError, Constants)
- Create Models (Domain models)
- Create Persistence layer (CoreData + UserDefaults)

### Phase 3.2: Services & Repositories
- Create all Service protocols and implementations
- Create all Repository protocols and implementations
- Create mock services for testing

### Phase 3.3: ViewModels & UI Coordination
- Create root ViewModel
- Create ViewModel for each feature
- Set up Coordinator pattern

### Phase 3.4: UI Components & Design System
- Create design tokens (colors, typography, spacing)
- Create reusable components (Glass cards, progress views)
- Create all screens

### Phase 3.5: Integration & Testing
- Wired everything together
- Write unit tests
- Write UI tests

---

End of Phase 3: Folder Structure

**Next**: Phase 4 - Database Schema & Phase 5 onwards
