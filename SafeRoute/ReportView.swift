import SwiftUI
import MapKit
import CoreLocation

struct ReportView: View {
    @State private var reportTitle = ""
    @State private var reportDescription = ""
    @State private var selectedCategory: ReportCategory = .unsafe
    @State private var selectedLocation: CLLocationCoordinate2D?
    @State private var showLocationPicker = false
    @State private var isSubmitting = false
    @State private var showSuccessMessage = false
    @State private var successMessage = ""
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var useCurrentLocation = true
    
    @StateObject private var locationManager = LocationManager()
    @Environment(\.dismiss) var dismiss
    
    var isFormValid: Bool {
        !reportTitle.trimmingCharacters(in: .whitespaces).isEmpty &&
        !reportDescription.trimmingCharacters(in: .whitespaces).isEmpty &&
        selectedLocation != nil
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.97, green: 0.99, blue: 0.97),
                        Color(red: 0.93, green: 0.98, blue: 0.94)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        headerSection
                        
                        // Form Content
                        VStack(spacing: 24) {
                            // Category Selection
                            categorySelectionSection
                            
                            // Title Input
                            titleInputSection
                            
                            // Description Input
                            descriptionInputSection
                            
                            // Location Section
                            locationSection
                            
                            // Divider
                            Divider()
                                .padding(.vertical, 8)
                            
                            // Additional Info
                            additionalInfoSection
                            
                            // Submit Button
                            submitButtonSection
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(16)
                        .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 20)
                }
                
                // Success Overlay
                if showSuccessMessage {
                    successOverlay
                }
                
                // Error Toast
                if showError {
                    errorToast
                }
            }
            .navigationTitle("Report Unsafe Area")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: { dismiss() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                        .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                    }
                }
            }
            .sheet(isPresented: $showLocationPicker) {
                LocationPickerView(selectedLocation: $selectedLocation)
            }
        }
        .onAppear {
            if useCurrentLocation, let location = locationManager.userLocation?.coordinate {
                selectedLocation = location
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(Color(red: 1.0, green: 0.2, blue: 0.2))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Help Keep Your Community Safe")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text("Report unsafe areas or hazards in your neighborhood")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding(16)
            .background(Color(red: 1.0, green: 0.2, blue: 0.2).opacity(0.08))
            .cornerRadius(12)
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
    }
    
    // MARK: - Category Selection
    private var categorySelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What's the Issue?")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            VStack(spacing: 8) {
                ForEach(ReportCategory.allCases, id: \.self) { category in
                    categoryButton(for: category)
                }
            }
        }
    }
    
    private func categoryButton(for category: ReportCategory) -> some View {
        Button(action: { selectedCategory = category }) {
            HStack(spacing: 12) {
                Image(systemName: category.iconName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(category.color)
                    .frame(width: 32, height: 32)
                    .background(category.color.opacity(0.1))
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(category.displayName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text(category.description)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if selectedCategory == category {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(category.color)
                }
            }
            .padding(12)
            .background(selectedCategory == category ? category.color.opacity(0.08) : Color.gray.opacity(0.05))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        selectedCategory == category ? category.color.opacity(0.3) : Color.gray.opacity(0.1),
                        lineWidth: 1.5
                    )
            )
        }
    }
    
    // MARK: - Title Input
    private var titleInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                Text("Title")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("*")
                    .foregroundColor(Color(red: 1.0, green: 0.2, blue: 0.2))
            }
            
            TextField("e.g., Broken streetlight on 5th Ave", text: $reportTitle)
                .font(.subheadline)
                .padding(12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.15), lineWidth: 1)
                )
            
            Text("\(reportTitle.count)/50")
                .font(.caption2)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
    
    // MARK: - Description Input
    private var descriptionInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                Text("Description")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("*")
                    .foregroundColor(Color(red: 1.0, green: 0.2, blue: 0.2))
            }
            
            TextEditor(text: $reportDescription)
                .font(.subheadline)
                .frame(height: 100)
                .padding(12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.15), lineWidth: 1)
                )
                .scrollContentBackground(.hidden)
            
            Text("\(reportDescription.count)/500")
                .font(.caption2)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
    
    // MARK: - Location Section
    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 4) {
                Text("Location")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("*")
                    .foregroundColor(Color(red: 1.0, green: 0.2, blue: 0.2))
            }
            
            VStack(spacing: 10) {
                // Use Current Location Toggle
                HStack(spacing: 12) {
                    Toggle("Use Current Location", isOn: $useCurrentLocation)
                        .onChange(of: useCurrentLocation) { _, newValue in
                            if newValue, let location = locationManager.userLocation?.coordinate {
                                selectedLocation = location
                            }
                        }
                }
                .font(.subheadline)
                .padding(12)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                
                // Selected Location Display
                if let location = selectedLocation {
                    HStack(spacing: 12) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 16))
                            .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Latitude: \(String(format: "%.4f", location.latitude))")
                                .font(.caption2)
                                .foregroundColor(.primary)
                            
                            Text("Longitude: \(String(format: "%.4f", location.longitude))")
                                .font(.caption2)
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                    }
                    .padding(12)
                    .background(Color(red: 0.2, green: 0.7, blue: 0.3).opacity(0.08))
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(red: 0.2, green: 0.7, blue: 0.3).opacity(0.2), lineWidth: 1)
                    )
                }
                
                // Pick Location Button
                Button(action: { showLocationPicker = true }) {
                    HStack(spacing: 8) {
                        Image(systemName: "map.fill")
                        Text("Pick Location on Map")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(Color.gray.opacity(0.1))
                    .foregroundColor(.primary)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
                }
            }
        }
    }
    
    // MARK: - Additional Info Section
    private var additionalInfoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Additional Information")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            VStack(spacing: 8) {
                HStack(spacing: 12) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Color(red: 0.0, green: 0.5, blue: 1.0))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Your report is anonymous")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("Community members won't see your personal information")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("AI-verified reports get more visibility")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("Detailed reports help others stay safe")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(12)
            .background(Color.gray.opacity(0.05))
            .cornerRadius(10)
        }
    }
    
    // MARK: - Submit Button Section
    private var submitButtonSection: some View {
        VStack(spacing: 12) {
            Button(action: submitReport) {
                if isSubmitting {
                    HStack(spacing: 8) {
                        ProgressView()
                            .tint(.white)
                        Text("Submitting...")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background(Color(red: 0.2, green: 0.7, blue: 0.3).opacity(0.6))
                    .foregroundColor(.white)
                    .cornerRadius(12)
                } else {
                    HStack(spacing: 8) {
                        Image(systemName: "paperplane.fill")
                        Text("Submit Report")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.2, green: 0.7, blue: 0.3),
                                Color(red: 0.1, green: 0.6, blue: 0.2)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            }
            .disabled(!isFormValid || isSubmitting)
            .opacity(isFormValid ? 1.0 : 0.6)
            
            Text("By submitting, you agree to our Community Guidelines and Privacy Policy")
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    // MARK: - Success Overlay
    private var successOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                VStack(spacing: 16) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                    
                    VStack(spacing: 8) {
                        Text("Thank You!")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("Thanks for helping make your community safer!")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Text(successMessage)
                            .font(.caption)
                            .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                            .padding(8)
                            .background(Color(red: 0.2, green: 0.7, blue: 0.3).opacity(0.1))
                            .cornerRadius(6)
                    }
                }
                .padding(24)
                .background(Color.white)
                .cornerRadius(16)
                
                VStack(spacing: 10) {
                    Button(action: {
                        showSuccessMessage = false
                        dismiss()
                    }) {
                        Text("Done")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color(red: 0.2, green: 0.7, blue: 0.3))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    
                    Button(action: {
                        // Reset form for another report
                        reportTitle = ""
                        reportDescription = ""
                        selectedCategory = .unsafe
                        showSuccessMessage = false
                    }) {
                        Text("Report Another Issue")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.white)
                            .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color(red: 0.2, green: 0.7, blue: 0.3), lineWidth: 1.5)
                            )
                    }
                }
            }
            .padding(24)
        }
    }
    
    // MARK: - Error Toast
    private var errorToast: some View {
        VStack {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundColor(.white)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Error")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Text(errorMessage)
                        .font(.caption2)
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Button(action: { showError = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.white)
                }
            }
            .padding(12)
            .background(Color(red: 1.0, green: 0.2, blue: 0.2))
            .cornerRadius(10)
            .padding(16)
            
            Spacer()
        }
    }
    
    // MARK: - Actions
    private func submitReport() {
        guard isFormValid else { return }
        
        isSubmitting = true
        
        // Create report data
        let report = SafetyReport(
            id: UUID().uuidString,
            title: reportTitle,
            description: reportDescription,
            category: selectedCategory,
            latitude: selectedLocation?.latitude ?? 0,
            longitude: selectedLocation?.longitude ?? 0,
            timestamp: ISO8601DateFormatter().string(from: Date()),
            status: "submitted"
        )
        
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            isSubmitting = false
            
            // Show success message
            successMessage = "Report #\(report.id.prefix(8)) submitted successfully"
            showSuccessMessage = true
            
            // In production, you would:
            // 1. Send to Firebase using FirebaseFirestore
            // 2. Send to backend Flask API
            // Example:
            // FirestoreService.submitReport(report) { result in
            //     handleResult(result)
            // }
        }
    }
}

// MARK: - Location Picker View
struct LocationPickerView: View {
    @Binding var selectedLocation: CLLocationCoordinate2D?
    @State private var position: MapCameraPosition = .automatic
    @State private var tapLocation: CLLocationCoordinate2D?
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Map(position: $position) {
                    if let location = selectedLocation {
                        Annotation("Selected Location", coordinate: location) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                        }
                    }
                }
                .mapStyle(.standard)
                .ignoresSafeArea()
                .onTapGesture { position in
                    // Note: MapKit's tap gesture requires converting screen coordinates
                    // For production, use MapKit's region tap detection
                }
                
                VStack {
                    HStack {
                        Text("Tap to Select Location")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.black.opacity(0.6))
                            .cornerRadius(8)
                            .padding(16)
                        
                        Spacer()
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 10) {
                        if let location = selectedLocation {
                            HStack {
                                Image(systemName: "location.fill")
                                    .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                                
                                Text("Lat: \(String(format: "%.4f", location.latitude)), Lon: \(String(format: "%.4f", location.longitude))")
                                    .font(.caption2)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                            }
                            .padding(12)
                            .background(Color.white)
                            .cornerRadius(10)
                            .padding(16)
                        }
                        
                        HStack(spacing: 12) {
                            Button(action: { dismiss() }) {
                                Text("Cancel")
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding(12)
                                    .background(Color.gray.opacity(0.3))
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                            
                            Button(action: {
                                dismiss()
                            }) {
                                Text("Confirm")
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding(12)
                                    .background(Color(red: 0.2, green: 0.7, blue: 0.3))
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                            .disabled(selectedLocation == nil)
                        }
                        .padding(16)
                    }
                    .background(Color.white)
                    .cornerRadius(16)
                    .padding(16)
                }
            }
            .navigationTitle("Select Location")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Models

enum ReportCategory: String, CaseIterable, Codable {
    case unsafe
    case hazard
    case lighting
    case construction
    case animals
    case other
    
    var displayName: String {
        switch self {
        case .unsafe: return "Unsafe Area"
        case .hazard: return "Hazard"
        case .lighting: return "Poor Lighting"
        case .construction: return "Construction"
        case .animals: return "Stray Animals"
        case .other: return "Other"
        }
    }
    
    var description: String {
        switch self {
        case .unsafe: return "Dangerous location or intersection"
        case .hazard: return "Obstacle or hazard on path"
        case .lighting: return "Broken or inadequate street lights"
        case .construction: return "Road or sidewalk construction"
        case .animals: return "Stray or loose animals"
        case .other: return "Something else"
        }
    }
    
    var iconName: String {
        switch self {
        case .unsafe: return "exclamationmark.circle.fill"
        case .hazard: return "triangle.fill"
        case .lighting: return "lightbulb.fill"
        case .construction: return "hammer.fill"
        case .animals: return "pawprint.fill"
        case .other: return "questionmark.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .unsafe: return Color(red: 1.0, green: 0.2, blue: 0.2)
        case .hazard: return Color(red: 1.0, green: 0.6, blue: 0.0)
        case .lighting: return Color(red: 1.0, green: 0.8, blue: 0.0)
        case .construction: return Color(red: 0.5, green: 0.5, blue: 0.5)
        case .animals: return Color(red: 0.8, green: 0.4, blue: 0.0)
        case .other: return Color(red: 0.5, green: 0.5, blue: 0.5)
        }
    }
}

struct SafetyReport: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let category: ReportCategory
    let latitude: Double
    let longitude: Double
    let timestamp: String
    let status: String
}

// MARK: - Location Manager (Reuse from MapView)
@MainActor
class ReportLocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var userLocation: CLLocation?
    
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
    }
}

#Preview {
    ReportView()
}
