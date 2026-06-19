# HIGI - System Architecture Document

## Phase 2: System Architecture

### Architecture Pattern: MVVM + Coordinator

```
┌─────────────────────────────────────────────────────────────┐
│                        SwiftUI Layer                         │
│         (View, ViewModifier, State Management)              │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│                    ViewModel Layer                           │
│        (Business Logic, State Aggregation, Updates)         │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│                    Service Layer                             │
│    (Device Monitoring, Battery, Performance, Storage,       │
│     Analytics, Recommendations, Cloud Sync)                 │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│                   Repository Layer                           │
│            (Data Access, Caching, Local DB)                 │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│                    Data Layer                                │
│     (Core Data, UserDefaults, CloudKit, File System)        │
└─────────────────────────────────────────────────────────────┘
```

### Layer Responsibilities

#### 1. **SwiftUI Layer** (Presentation)
- Declarative UI components
- State binding via @State, @StateObject, @ObservedObject
- Navigation handling (NavigationStack, NavigationSplitView)
- Animations and transitions
- Accessibility features

#### 2. **ViewModel Layer** (Business Logic)
- @MainActor @ObservableObject classes
- Aggregates data from services
- Handles user interactions
- Manages UI state
- Formats data for display
- Error handling

#### 3. **Service Layer** (Domain Logic)
- DeviceMonitorService: Accesses system metrics
- BatteryService: Battery health calculations
- PerformanceService: CPU/Memory monitoring
- StorageService: Storage analysis
- AnalyticsService: Metrics aggregation
- InsightService: AI recommendations
- CloudSyncService: iCloud coordination

#### 4. **Repository Layer** (Data Access)
- DeviceRepository
- BatteryRepository
- PerformanceRepository
- StorageRepository
- InsightRepository
- Acts as single source of truth
- Manages Core Data operations
- Handles caching strategy

#### 5. **Data Layer** (Persistence)
- Core Data models
- UserDefaults for preferences
- CloudKit containers
- File system access
- Cache management

---

### Navigation Architecture

```swift
Coordinator Pattern:
AppCoordinator
├── AuthenticationCoordinator
├── MainCoordinator
│   ├── DashboardCoordinator
│   ├── BatteryCoordinator
│   ├── PerformanceCoordinator
│   ├── StorageCoordinator
│   ├── TimelineCoordinator
│   ├── InsightsCoordinator
│   ├── DevicesCoordinator
│   └── SettingsCoordinator
└── LaunchCoordinator
```

### State Management Strategy

```
Root App State:
AppState
├── isLaunchComplete: Bool
├── currentUser: User?
├── selectedDevice: Device?
├── theme: AppTheme
├── notificationSettings: NotificationSettings
└── appSettings: AppSettings

Dashboard State:
DashboardState
├── devices: [Device]
├── selectedDeviceHealth: DeviceHealth
├── isRefreshing: Bool
└── lastUpdated: Date

Module States:
- BatteryState
- PerformanceState
- StorageState
- TimelineState
- InsightsState
```

---

### Data Flow Architecture

```
User Interaction
     ↓
View.onTapGesture
     ↓
ViewModel Method Call
     ↓
Service Call (Network/System)
     ↓
Repository Update
     ↓
Core Data/Cache Update
     ↓
@Published var update
     ↓
SwiftUI Automatic Redraw
```

---

### Dependency Injection Strategy

```swift
// Container Pattern
class DIContainer {
    // Services
    let deviceMonitorService: DeviceMonitorServiceProtocol
    let batteryService: BatteryServiceProtocol
    let performanceService: PerformanceServiceProtocol
    let storageService: StorageServiceProtocol
    let analyticsService: AnalyticsServiceProtocol
    let insightService: InsightServiceProtocol
    let cloudSyncService: CloudSyncServiceProtocol
    
    // Repositories
    let deviceRepository: DeviceRepositoryProtocol
    let batteryRepository: BatteryRepositoryProtocol
    let performanceRepository: PerformanceRepositoryProtocol
    let storageRepository: StorageRepositoryProtocol
    let insightRepository: InsightRepositoryProtocol
}
```

Injection via environment:
```swift
.environment(\.diContainer, DIContainer())
```

---

### Error Handling Strategy

```
Hierarchy:
AppError (base)
├── NetworkError
│   ├── noInternet
│   ├── timeout
│   ├── serverError
│   └── invalidResponse
├── DataError
│   ├── decodingFailed
│   ├── invalidData
│   └── notFound
├── SystemError
│   ├── permissionDenied
│   ├── deviceBusy
│   └── notSupported
└── SyncError
    ├── cloudKitError
    ├── conflictResolution
    └── syncTimeout
```

Handling pattern:
```swift
do {
    try await service.fetchData()
} catch let error as AppError {
    viewModel.errorState = error
    // Show user-friendly message
}
```

---

### Caching Strategy

**Multi-Tier Cache**:
1. **In-Memory Cache** (@State, @StateObject)
   - Duration: Session
   - Size: Unlimited
   - Fast access

2. **Disk Cache** (FileManager)
   - Duration: 24 hours
   - Size: Pruned to 100MB
   - Moderate access

3. **Core Data**
   - Duration: Persistent
   - Size: Unlimited
   - Slowest access

**Cache Invalidation**:
- Time-based: 5 min for real-time metrics, 1 hr for analytics
- Event-based: User actions, background refresh
- Manual: Pull-to-refresh

---

### Networking Architecture

```
API Client (URLSession wrapper)
├── Request Builder
├── Response Decoder
├── Error Handler
└── Logger

Services use API Client for:
- CloudKit syncing
- Analytics upload
- Remote config fetch
- A/B testing
```

URLSession Features:
- Background sessions for long-running operations
- Waitsfor connectivity
- Automatic retry with exponential backoff
- Request timeout: 30 seconds
- Response caching

---

### Local Storage Architecture

**Core Data Schema**:
```
Device
├── identifier: String (PK)
├── name: String
├── model: String
├── osVersion: String
├── storageCapacity: Int64
└── batteryHealthRecords: [BatteryHealthRecord] (relationship)

BatteryHealthRecord
├── timestamp: Date
├── healthPercentage: Int
├── cycleCount: Int
├── temperatureC: Float
└── device: Device (relationship)

PerformanceSnapshot
├── timestamp: Date
├── cpuUsage: Float
├── memoryUsage: Float
├── thermalState: Int
└── device: Device (relationship)

StorageAnalysis
├── timestamp: Date
├── totalUsed: Int64
├── appUsage: Int64
├── photoVideo: Int64
├── documents: Int64
└── device: Device (relationship)

Insight
├── id: UUID
├── type: String (enum)
├── title: String
├── description: String
├── priority: Int
├── actionURL: String?
├── createdDate: Date
└── isRead: Bool

AppSettings
├── theme: String
├── notificationsEnabled: Bool
├── autoRefreshInterval: Int
└── privacySettings: Data
```

---

### Security Architecture

**Privacy First**:
- All personal data stays on-device
- No tracking or analytics server
- Uses local-only APIs
- No cloud upload of raw metrics
- Optional smart cloud backup of settings only

**Data Protection**:
- FileManager protection: Complete
- Core Data encryption: Enabled
- Keychain for sensitive data: Unused (no auth needed)
- Network: HTTPS only
- Code obfuscation: Release builds

**Permissions**:
- Require minimal system access
- Graceful degradation if permissions denied
- Users can see exactly what's being accessed

---

### Background Processing

**BGProcessingTask** for:
- Periodic battery health check (every 4 hours)
- Daily insight generation
- Storage analysis refresh
- Cache cleanup
- CloudKit sync

**Requirements**:
- Minimum processing time: 30 seconds
- Cannot exceed daily limit
- Essential to core functionality

---

### Analytics & Logging

**Local-only analytics** via:
- Structured logging
- No personally identifiable information
- Event tracking (funnel optimization)
- Crash reporting (SwiftError)

**Log Levels**:
- Debug: Verbose development info
- Info: General app flow
- Warning: Unexpected conditions
- Error: Recoverable failures
- Critical: Unrecoverable failures

---

### Testing Strategy

```
Unit Tests (Services, ViewModels, Models)
├── Mock services
├── Dependency injection
└── ~80% coverage target

UI Tests (Key user flows)
├── Dashboard navigation
├── Battery tab interactions
├── Settings changes
└── Multi-device switching

Integration Tests
├── CoreData operations
├── CloudKit sync
└── Service interactions
```

---

### Performance Targets

- App launch: < 1.5 seconds
- Dashboard load: < 800ms
- Tab switching: < 300ms
- List scrolling: 60 FPS
- Memory footprint: < 150MB
- Battery drain: < 2% per hour (backgrounded)

---

### Scalability Considerations

- Support 10+ devices without performance degradation
- Store 12 months of historical data
- Handle 1000+ performance snapshots
- Process 100+ concurrent background tasks
- Scale to 100k+ users with CloudKit

---

## Architecture Diagram: Data Flow Example

```
User views Dashboard
       ↓
DashboardView requests state
       ↓
DashboardViewModel.loadDevices()
       ↓
DeviceService.fetchDevices()
       ↓
DeviceRepository.getDevices()
       ↓
CoreDataManager.query()
       ↓
CoreData returns [Device]
       ↓
Repository aggregates health score
       ↓
Service transforms to ServiceModel
       ↓
ViewModel updates @Published var
       ↓
DashboardView observes change
       ↓
SwiftUI rerenders with new data
```

---

## Phase 3 Deliverable: Complete Folder Structure

(See next document)
