import SwiftUI
import MapKit
import CoreLocation

struct MapView: View {
    @State private var position: MapCameraPosition = .automatic
    @State private var selectedRoute: Route?
    @State private var showSafetyLegend = true
    @State private var mapStyleMode: MapStyleMode = .standard
    @State private var isLoading = false
    @State private var userLocation: CLLocationCoordinate2D?
    @State private var safetyRoutes: [Route] = []
    @State private var communityReports: [CommunityReport] = []
    
    @StateObject private var locationManager = LocationManager()
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Map
                mapContent
                
                // Overlays
                VStack(alignment: .leading, spacing: 0) {
                    // Header
                    mapHeaderSection
                    
                    Spacer()
                    
                    // Bottom Controls
                    HStack(spacing: 12) {
                        // Safety Legend
                        if showSafetyLegend {
                            safetyLegendPanel
                        }
                        
                        Spacer()
                        
                        // Control Buttons
                        mapControlButtons
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Safe Routes Map")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showSafetyLegend.toggle() }) {
                        Image(systemName: "info.circle")
                            .foregroundColor(.primary)
                    }
                }
            }
        }
        .onAppear {
            loadMapData()
        }
        .onChange(of: locationManager.userLocation) { _, newLocation in
            if let location = newLocation {
                userLocation = location.coordinate
                position = .region(MKCoordinateRegion(
                    center: location.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                ))
            }
        }
    }
    
    // MARK: - Map Content
    private var mapContent: some View {
        Map(position: $position) {
            // User Location
            if let userLocation = userLocation {
                Annotation("Your Location", coordinate: userLocation) {
                    VStack {
                        Circle()
                            .fill(Color(red: 0.2, green: 0.7, blue: 0.3))
                            .frame(width: 16, height: 16)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 3)
                            )
                    }
                }
            }
            
            // Safe Routes
            ForEach(safetyRoutes.filter { $0.safetyLevel == .safe }, id: \.id) { route in
                MapPolyline(coordinates: route.coordinates)
                    .stroke(Color(red: 0.2, green: 0.7, blue: 0.3), lineWidth: 4)
            }
            
            // Moderate Routes
            ForEach(safetyRoutes.filter { $0.safetyLevel == .moderate }, id: \.id) { route in
                MapPolyline(coordinates: route.coordinates)
                    .stroke(Color(red: 1.0, green: 0.6, blue: 0.0), lineWidth: 4)
            }
            
            // Unsafe Routes
            ForEach(safetyRoutes.filter { $0.safetyLevel == .unsafe }, id: \.id) { route in
                MapPolyline(coordinates: route.coordinates)
                    .stroke(Color(red: 1.0, green: 0.2, blue: 0.2), lineWidth: 4)
            }
            
            // Community Reports
            ForEach(communityReports, id: \.id) { report in
                Annotation(report.title, coordinate: report.coordinate) {
                    ReportMarker(report: report)
                }
            }
        }
        .mapStyle(.standard)
        .ignoresSafeArea()
        .overlay(alignment: .topLeading) {
            if isLoading {
                ProgressView()
                    .padding(16)
                    .background(Color.white)
                    .cornerRadius(10)
                    .padding(16)
            }
        }
        .sheet(item: $selectedRoute) { route in
            RouteDetailSheet(route: route)
                .presentationDetents([.medium, .large])
        }
    }
    
    // MARK: - Header Section
    private var mapHeaderSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "location.fill")
                    .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Current Area")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(locationManager.currentCity ?? "Loading...")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                NavigationLink(destination: Text("Filters coming soon!")) {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                        .foregroundColor(.primary)
                        .padding(8)
                        .background(Color.white)
                        .cornerRadius(8)
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.95))
            .cornerRadius(12)
            .padding(16)
        }
    }
    
    // MARK: - Safety Legend Panel
    private var safetyLegendPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Safety Levels")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(red: 0.2, green: 0.7, blue: 0.3))
                        .frame(width: 12, height: 12)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Safe")
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("1,820 routes")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(red: 1.0, green: 0.6, blue: 0.0))
                        .frame(width: 12, height: 12)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Moderate")
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("700 routes")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color(red: 1.0, green: 0.2, blue: 0.2))
                        .frame(width: 12, height: 12)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Unsafe")
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("280 routes")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.95))
        .cornerRadius(10)
    }
    
    // MARK: - Map Control Buttons
    private var mapControlButtons: some View {
        VStack(spacing: 8) {
            // Center Map Button
            Button(action: centerMapOnUser) {
                Image(systemName: "location.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color(red: 0.2, green: 0.7, blue: 0.3))
                    .cornerRadius(10)
            }
            
            // Map Style Toggle
            Menu {
                Button(action: { mapStyleMode = .standard }) {
                    HStack {
                        Image(systemName: "map.fill")
                        Text("Standard")
                    }
                }
                
                Button(action: { mapStyleMode = .hybrid }) {
                    HStack {
                        Image(systemName: "globe.americas.fill")
                        Text("Satellite")
                    }
                }
            } label: {
                Image(systemName: "square.stack.3d.up")
                    .font(.system(size: 18))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.gray.opacity(0.7))
                    .cornerRadius(10)
            }
        }
    }
    
    // MARK: - Actions
    private func loadMapData() {
        isLoading = true
        
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            safetyRoutes = mockRoutes
            communityReports = mockReports
            isLoading = false
        }
    }
    
    private func centerMapOnUser() {
        if let userLocation = userLocation {
            withAnimation {
                position = .region(MKCoordinateRegion(
                    center: userLocation,
                    span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                ))
            }
        }
    }
}

// MARK: - Map Style Enum
enum MapStyleMode {
    case standard
    case hybrid
}

// MARK: - Supporting Views

struct ReportMarker: View {
    let report: CommunityReport
    
    var body: some View {
        VStack {
            Image(systemName: report.iconName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 36, height: 36)
                .background(report.color)
                .cornerRadius(8)
        }
    }
}

struct RouteDetailSheet: View {
    let route: Route
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Route Title
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(route.safetyLevel.color)
                                    .frame(width: 12, height: 12)
                                
                                Text(route.name)
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                            }
                            
                            Spacer()
                            
                            Text(route.safetyLevel.label)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(route.safetyLevel.color)
                                .cornerRadius(6)
                        }
                        
                        Text(route.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Divider()
                    
                    // Route Stats
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Route Details")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        RouteStatRow(
                            icon: "location.fill",
                            label: "Distance",
                            value: route.distance
                        )
                        
                        RouteStatRow(
                            icon: "clock.fill",
                            label: "Estimated Time",
                            value: route.estimatedTime
                        )
                        
                        RouteStatRow(
                            icon: "person.fill",
                            label: "Verified by",
                            value: "\(route.verifications) Community Members"
                        )
                        
                        RouteStatRow(
                            icon: "star.fill",
                            label: "Rating",
                            value: String(format: "%.1f/5.0", route.rating)
                        )
                    }
                    
                    Divider()
                    
                    // Safety Features
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Safety Features")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        VStack(spacing: 8) {
                            ForEach(route.safetyFeatures, id: \.self) { feature in
                                HStack(spacing: 10) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 14))
                                        .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                                    
                                    Text(feature)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    
                    Divider()
                    
                    // Action Buttons
                    VStack(spacing: 10) {
                        Button(action: {}) {
                            HStack {
                                Image(systemName: "map.fill")
                                Text("Navigate")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color(red: 0.2, green: 0.7, blue: 0.3))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        
                        Button(action: {}) {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share Route")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.gray.opacity(0.2))
                            .foregroundColor(.primary)
                            .cornerRadius(10)
                        }
                    }
                }
                .padding(16)
            }
            .navigationTitle("Route Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
}

struct RouteStatRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
        .padding(10)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
}

// MARK: - Models

enum SafetyLevel: String, Codable {
    case safe, moderate, unsafe
    
    var label: String {
        switch self {
        case .safe: return "Safe"
        case .moderate: return "Moderate Risk"
        case .unsafe: return "Unsafe"
        }
    }
    
    var color: Color {
        switch self {
        case .safe: return Color(red: 0.2, green: 0.7, blue: 0.3)
        case .moderate: return Color(red: 1.0, green: 0.6, blue: 0.0)
        case .unsafe: return Color(red: 1.0, green: 0.2, blue: 0.2)
        }
    }
}

struct RouteCoordinate: Codable {
    let latitude: Double
    let longitude: Double
    
    func toCLLocationCoordinate2D() -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct Route: Identifiable, Codable {
    let id: String
    let name: String
    let description: String
    let coordinatesData: [RouteCoordinate]
    let safetyLevel: SafetyLevel
    let distance: String
    let estimatedTime: String
    let verifications: Int
    let rating: Double
    let safetyFeatures: [String]
    
    var coordinates: [CLLocationCoordinate2D] {
        coordinatesData.map { $0.toCLLocationCoordinate2D() }
    }
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, coordinatesData = "coordinates"
        case safetyLevel, distance, estimatedTime, verifications, rating, safetyFeatures
    }
}

struct CommunityReport: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let latitude: Double
    let longitude: Double
    let type: ReportType
    let timestamp: String
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var iconName: String {
        switch type {
        case .unsafe: return "exclamationmark.circle.fill"
        case .hazard: return "triangle.fill"
        case .lighting: return "lightbulb.fill"
        case .construction: return "hammer.fill"
        }
    }
    
    var color: Color {
        switch type {
        case .unsafe: return Color(red: 1.0, green: 0.2, blue: 0.2)
        case .hazard: return Color(red: 1.0, green: 0.6, blue: 0.0)
        case .lighting: return Color(red: 1.0, green: 0.8, blue: 0.0)
        case .construction: return Color(red: 0.5, green: 0.5, blue: 0.5)
        }
    }
}

enum ReportType: String, Codable {
    case unsafe, hazard, lighting, construction
}

// MARK: - Mock Data

let mockRoutes: [Route] = [
    Route(
        id: "1",
        name: "Park Ave Route",
        description: "Well-lit route through downtown",
        coordinatesData: [
            RouteCoordinate(latitude: 37.7749, longitude: -122.4194),
            RouteCoordinate(latitude: 37.7750, longitude: -122.4180)
        ],
        safetyLevel: .safe,
        distance: "2.3 km",
        estimatedTime: "28 min",
        verifications: 156,
        rating: 4.8,
        safetyFeatures: ["Well-lit streets", "High foot traffic", "Near police station", "Accessible sidewalks"]
    ),
    Route(
        id: "2",
        name: "Main Street Path",
        description: "Moderate traffic, some low lighting",
        coordinatesData: [
            RouteCoordinate(latitude: 37.7755, longitude: -122.4190),
            RouteCoordinate(latitude: 37.7760, longitude: -122.4185)
        ],
        safetyLevel: .moderate,
        distance: "1.8 km",
        estimatedTime: "22 min",
        verifications: 89,
        rating: 3.5,
        safetyFeatures: ["Mixed foot traffic", "Some street lights", "Crossings available"]
    )
]

let mockReports: [CommunityReport] = [
    CommunityReport(
        id: "r1",
        title: "Poor Lighting",
        description: "5th Street has broken street lights",
        latitude: 37.7748,
        longitude: -122.4200,
        type: .lighting,
        timestamp: "2 hours ago"
    ),
    CommunityReport(
        id: "r2",
        title: "Construction",
        description: "Road construction on Main St",
        latitude: 37.7756,
        longitude: -122.4188,
        type: .construction,
        timestamp: "30 min ago"
    )
]

// MARK: - LocationManager

@MainActor
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var userLocation: CLLocation?
    @Published var currentCity: String?
    
    private let locationManager = CLLocationManager()
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        userLocation = location
        geocodeLocation(location)
    }
    
    private func geocodeLocation(_ location: CLLocation) {
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            guard let placemark = placemarks?.first else { return }
            self?.currentCity = placemark.locality ?? "Unknown"
        }
    }
}

#Preview {
    MapView()
}
