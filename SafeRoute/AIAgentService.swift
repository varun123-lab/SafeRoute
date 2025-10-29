import Foundation
import CoreLocation

// MARK: - AI Agent Service

class AIAgentService: ObservableObject {
    @Published var isLoading = false
    @Published var lastError: AIAgentError?
    
    private let baseURL: String
    private let session: URLSession
    private let decoder = JSONDecoder()
    
    // MARK: - Initialization
    
    init(baseURL: String = "http://localhost:5000", session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
        
        // Configure decoder
        decoder.dateDecodingStrategy = .iso8601
    }
    
    // MARK: - Public Methods
    
    /// Analyzes a route for safety
    func analyzeRoute(
        coordinates: [CLLocationCoordinate2D],
        routeName: String,
        completion: @escaping (Result<RouteAnalysis, AIAgentError>) -> Void
    ) {
        let endpoint = "\(baseURL)/analyze"
        
        guard let url = URL(string: endpoint) else {
            completion(.failure(.invalidURL))
            return
        }
        
        let request = RouteAnalysisRequest(
            coordinates: coordinates.map { RouteCoordinate(latitude: $0.latitude, longitude: $0.longitude) },
            routeName: routeName
        )
        
        performRequest(url: url, body: request, completion: completion)
    }
    
    /// Analyzes community reports for patterns
    func analyzeReports(
        reports: [CommunityReportData],
        completion: @escaping (Result<ReportAnalysis, AIAgentError>) -> Void
    ) {
        let endpoint = "\(baseURL)/analyze-reports"
        
        guard let url = URL(string: endpoint) else {
            completion(.failure(.invalidURL))
            return
        }
        
        let request = ReportAnalysisRequest(reports: reports)
        performRequest(url: url, body: request, completion: completion)
    }
    
    /// Gets safety recommendations for a location
    func getSafetyRecommendations(
        latitude: Double,
        longitude: Double,
        completion: @escaping (Result<SafetyRecommendations, AIAgentError>) -> Void
    ) {
        let endpoint = "\(baseURL)/recommendations?lat=\(latitude)&lon=\(longitude)"
        
        guard let url = URL(string: endpoint) else {
            completion(.failure(.invalidURL))
            return
        }
        
        performRequest(url: url, body: EmptyRequest(), completion: completion)
    }
    
    /// Gets real-time safety updates for an area
    func getAreaSafetyStatus(
        latitude: Double,
        longitude: Double,
        radiusMeters: Double = 500,
        completion: @escaping (Result<AreaSafetyStatus, AIAgentError>) -> Void
    ) {
        let endpoint = "\(baseURL)/area-status?lat=\(latitude)&lon=\(longitude)&radius=\(radiusMeters)"
        
        guard let url = URL(string: endpoint) else {
            completion(.failure(.invalidURL))
            return
        }
        
        performRequest(url: url, body: EmptyRequest(), completion: completion)
    }
    
    /// Submits feedback on a route analysis
    func submitRouteFeedback(
        routeId: String,
        accurate: Bool,
        feedback: String? = nil,
        completion: @escaping (Result<FeedbackResponse, AIAgentError>) -> Void
    ) {
        let endpoint = "\(baseURL)/feedback"
        
        guard let url = URL(string: endpoint) else {
            completion(.failure(.invalidURL))
            return
        }
        
        let request = FeedbackRequest(
            routeId: routeId,
            accurate: accurate,
            feedback: feedback
        )
        
        performRequest(url: url, body: request, completion: completion)
    }
    
    // MARK: - Private Methods
    
    private func performRequest<T: Decodable, U: Encodable>(
        url: URL,
        body: U,
        completion: @escaping (Result<T, AIAgentError>) -> Void
    ) {
        DispatchQueue.main.async {
            self.isLoading = true
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            request.httpBody = try encoder.encode(body)
        } catch {
            DispatchQueue.main.async {
                self.isLoading = false
                let error = AIAgentError.encodingError(error.localizedDescription)
                self.lastError = error
                completion(.failure(error))
            }
            return
        }
        
        session.dataTask(with: request) { [weak self] data, response, error in
            defer {
                DispatchQueue.main.async {
                    self?.isLoading = false
                }
            }
            
            // Handle network errors
            if let error = error {
                let aiError = AIAgentError.networkError(error.localizedDescription)
                DispatchQueue.main.async {
                    self?.lastError = aiError
                    completion(.failure(aiError))
                }
                return
            }
            
            // Validate response
            guard let httpResponse = response as? HTTPURLResponse else {
                let error = AIAgentError.invalidResponse
                DispatchQueue.main.async {
                    self?.lastError = error
                    completion(.failure(error))
                }
                return
            }
            
            // Check status code
            guard (200...299).contains(httpResponse.statusCode) else {
                let error = AIAgentError.httpError(
                    statusCode: httpResponse.statusCode,
                    message: HTTPURLResponse.localizedString(forStatusCode: httpResponse.statusCode)
                )
                DispatchQueue.main.async {
                    self?.lastError = error
                    completion(.failure(error))
                }
                return
            }
            
            // Decode response
            guard let data = data else {
                let error = AIAgentError.noData
                DispatchQueue.main.async {
                    self?.lastError = error
                    completion(.failure(error))
                }
                return
            }
            
            do {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                let result = try decoder.decode(T.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(result))
                }
            } catch {
                let aiError = AIAgentError.decodingError(error.localizedDescription)
                DispatchQueue.main.async {
                    self?.lastError = aiError
                    completion(.failure(aiError))
                }
            }
        }.resume()
    }
}

// MARK: - Error Types

enum AIAgentError: LocalizedError, Equatable {
    case invalidURL
    case networkError(String)
    case httpError(statusCode: Int, message: String)
    case noData
    case decodingError(String)
    case encodingError(String)
    case invalidResponse
    case timeout
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .networkError(let message):
            return "Network error: \(message)"
        case .httpError(let statusCode, let message):
            return "HTTP \(statusCode): \(message)"
        case .noData:
            return "No data received from server"
        case .decodingError(let message):
            return "Failed to decode response: \(message)"
        case .encodingError(let message):
            return "Failed to encode request: \(message)"
        case .invalidResponse:
            return "Invalid response from server"
        case .timeout:
            return "Request timeout"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .networkError:
            return "Please check your internet connection"
        case .timeout:
            return "The request took too long. Please try again"
        case .httpError(let statusCode, _) where statusCode >= 500:
            return "Server is temporarily unavailable. Please try again later"
        default:
            return "Please try again"
        }
    }
    
    static func == (lhs: AIAgentError, rhs: AIAgentError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL),
             (.noData, .noData),
             (.invalidResponse, .invalidResponse),
             (.timeout, .timeout):
            return true
        case (.networkError(let lhsMsg), .networkError(let rhsMsg)):
            return lhsMsg == rhsMsg
        case (.httpError(let lhsCode, _), .httpError(let rhsCode, _)):
            return lhsCode == rhsCode
        case (.decodingError(let lhsMsg), .decodingError(let rhsMsg)):
            return lhsMsg == rhsMsg
        case (.encodingError(let lhsMsg), .encodingError(let rhsMsg)):
            return lhsMsg == rhsMsg
        default:
            return false
        }
    }
}

// MARK: - Request Models

struct RouteAnalysisRequest: Codable {
    let coordinates: [RouteCoordinate]
    let routeName: String
}

struct RouteCoordinate: Codable {
    let latitude: Double
    let longitude: Double
}

struct ReportAnalysisRequest: Codable {
    let reports: [CommunityReportData]
}

struct CommunityReportData: Codable {
    let id: String
    let title: String
    let description: String
    let category: String
    let latitude: Double
    let longitude: Double
    let timestamp: String
}

struct FeedbackRequest: Codable {
    let routeId: String
    let accurate: Bool
    let feedback: String?
}

struct EmptyRequest: Codable {}

// MARK: - Response Models

struct RouteAnalysis: Codable {
    let routeId: String
    let safetyScore: Double
    let safetyLevel: SafetyLevelResponse
    let summary: String
    let hazards: [String]
    let recommendations: [String]
    let lightingScore: Double
    let trafficScore: Double
    let crimeScore: Double
    let timestamp: String
    
    enum CodingKeys: String, CodingKey {
        case routeId = "route_id"
        case safetyScore = "safety_score"
        case safetyLevel = "safety_level"
        case summary
        case hazards
        case recommendations
        case lightingScore = "lighting_score"
        case trafficScore = "traffic_score"
        case crimeScore = "crime_score"
        case timestamp
    }
}

enum SafetyLevelResponse: String, Codable {
    case safe, moderate, unsafe
    
    var toSafetyLevel: SafetyLevel {
        switch self {
        case .safe: return .safe
        case .moderate: return .moderate
        case .unsafe: return .unsafe
        }
    }
}

struct ReportAnalysis: Codable {
    let patternIdentified: Bool
    let patternType: String?
    let affectedArea: String
    let riskLevel: String
    let recommendations: [String]
    let reportCount: Int
    let timestamp: String
    
    enum CodingKeys: String, CodingKey {
        case patternIdentified = "pattern_identified"
        case patternType = "pattern_type"
        case affectedArea = "affected_area"
        case riskLevel = "risk_level"
        case recommendations
        case reportCount = "report_count"
        case timestamp
    }
}

struct SafetyRecommendations: Codable {
    let location: LocationInfo
    let safeRoutes: [RouteRecommendation]
    let avoidAreas: [AreaWarning]
    let bestTime: String
    let estimatedSafeScore: Double
    
    enum CodingKeys: String, CodingKey {
        case location
        case safeRoutes = "safe_routes"
        case avoidAreas = "avoid_areas"
        case bestTime = "best_time"
        case estimatedSafeScore = "estimated_safe_score"
    }
}

struct LocationInfo: Codable {
    let latitude: Double
    let longitude: Double
    let address: String?
    let neighborhood: String?
}

struct RouteRecommendation: Codable {
    let routeName: String
    let safetyScore: Double
    let distance: Double
    let duration: String
    let highlights: [String]
    
    enum CodingKeys: String, CodingKey {
        case routeName = "route_name"
        case safetyScore = "safety_score"
        case distance
        case duration
        case highlights
    }
}

struct AreaWarning: Codable {
    let areaName: String
    let riskLevel: String
    let reason: String
    let alternativeRoutes: [String]
    
    enum CodingKeys: String, CodingKey {
        case areaName = "area_name"
        case riskLevel = "risk_level"
        case reason
        case alternativeRoutes = "alternative_routes"
    }
}

struct AreaSafetyStatus: Codable {
    let latitude: Double
    let longitude: Double
    let radius: Double
    let safetyScore: Double
    let safetyLevel: SafetyLevelResponse
    let recentReports: [ReportSummary]
    let updateTimestamp: String
    
    enum CodingKeys: String, CodingKey {
        case latitude
        case longitude
        case radius
        case safetyScore = "safety_score"
        case safetyLevel = "safety_level"
        case recentReports = "recent_reports"
        case updateTimestamp = "update_timestamp"
    }
}

struct ReportSummary: Codable {
    let id: String
    let title: String
    let category: String
    let distanceMeters: Double
    let age: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case category
        case distanceMeters = "distance_meters"
        case age
    }
}

struct FeedbackResponse: Codable {
    let success: Bool
    let message: String
    let feedbackId: String
    
    enum CodingKeys: String, CodingKey {
        case success
        case message
        case feedbackId = "feedback_id"
    }
}

// MARK: - Mock Service for Testing

class MockAIAgentService: ObservableObject {
    @Published var isLoading = false
    @Published var lastError: AIAgentError?
    
    func analyzeRoute(
        coordinates: [CLLocationCoordinate2D],
        routeName: String,
        completion: @escaping (Result<RouteAnalysis, AIAgentError>) -> Void
    ) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.isLoading = false
            let analysis = RouteAnalysis(
                routeId: UUID().uuidString,
                safetyScore: 0.85,
                safetyLevel: .safe,
                summary: "This route is well-lit with moderate foot traffic",
                hazards: [],
                recommendations: ["Use main streets", "Avoid dark alleys"],
                lightingScore: 0.9,
                trafficScore: 0.8,
                crimeScore: 0.75,
                timestamp: ISO8601DateFormatter().string(from: Date())
            )
            completion(.success(analysis))
        }
    }
    
    func analyzeReports(
        reports: [CommunityReportData],
        completion: @escaping (Result<ReportAnalysis, AIAgentError>) -> Void
    ) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.isLoading = false
            let analysis = ReportAnalysis(
                patternIdentified: true,
                patternType: "poor_lighting",
                affectedArea: "Downtown",
                riskLevel: "moderate",
                recommendations: ["Install more street lights", "Increase patrols"],
                reportCount: reports.count,
                timestamp: ISO8601DateFormatter().string(from: Date())
            )
            completion(.success(analysis))
        }
    }
    
    func getSafetyRecommendations(
        latitude: Double,
        longitude: Double,
        completion: @escaping (Result<SafetyRecommendations, AIAgentError>) -> Void
    ) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.isLoading = false
            let recommendations = SafetyRecommendations(
                location: LocationInfo(
                    latitude: latitude,
                    longitude: longitude,
                    address: "123 Main St",
                    neighborhood: "Downtown"
                ),
                safeRoutes: [
                    RouteRecommendation(
                        routeName: "Park Ave Route",
                        safetyScore: 0.95,
                        distance: 2.3,
                        duration: "28 min",
                        highlights: ["Well-lit", "Popular area"]
                    )
                ],
                avoidAreas: [
                    AreaWarning(
                        areaName: "5th Street",
                        riskLevel: "high",
                        reason: "Poor lighting and low traffic",
                        alternativeRoutes: ["Main St", "Park Ave"]
                    )
                ],
                bestTime: "Morning (7am-9am)",
                estimatedSafeScore: 0.85
            )
            completion(.success(recommendations))
        }
    }
    
    func getAreaSafetyStatus(
        latitude: Double,
        longitude: Double,
        radiusMeters: Double = 500,
        completion: @escaping (Result<AreaSafetyStatus, AIAgentError>) -> Void
    ) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.isLoading = false
            let status = AreaSafetyStatus(
                latitude: latitude,
                longitude: longitude,
                radius: radiusMeters,
                safetyScore: 0.80,
                safetyLevel: .moderate,
                recentReports: [
                    ReportSummary(
                        id: "1",
                        title: "Poor Lighting",
                        category: "lighting",
                        distanceMeters: 150,
                        age: "2 hours ago"
                    )
                ],
                updateTimestamp: ISO8601DateFormatter().string(from: Date())
            )
            completion(.success(status))
        }
    }
    
    func submitRouteFeedback(
        routeId: String,
        accurate: Bool,
        feedback: String? = nil,
        completion: @escaping (Result<FeedbackResponse, AIAgentError>) -> Void
    ) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.isLoading = false
            let response = FeedbackResponse(
                success: true,
                message: "Feedback submitted successfully",
                feedbackId: UUID().uuidString
            )
            completion(.success(response))
        }
    }
}

