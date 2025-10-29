import SwiftUI

struct HomeView: View {
    @State private var isAnimated = false
    @State private var showBuildInfo = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Trust & Safety Background Gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.95, green: 0.99, blue: 0.95),
                        Color(red: 0.90, green: 0.98, blue: 0.92)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 28) {
                        // Header with Build Info Button
                        headerSection
                        
                        // Hero Section
                        heroSection
                        
                        // Community Stats
                        communityStatsSection
                        
                        // Safety Visualization Preview
                        safetyLevelsSection
                        
                        // Main Action Buttons
                        mainActionsSection
                        
                        // AI Features
                        aiFeatureSection
                        
                        // Community Contributions
                        communityContributionsSection
                        
                        // Trust & Safety
                        trustAndSafetySection
                        
                        // Bottom CTA
                        bottomCTASection
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 24)
                }
            }
            .navigationTitle("SafeRoute")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button(action: { showBuildInfo = true }) {
                            Label("Build Info", systemImage: "info.circle")
                        }
                        
                        NavigationLink(destination: Text("Settings coming soon!")) {
                            Label("Settings", systemImage: "gear")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.primary)
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                isAnimated = true
            }
        }
        .sheet(isPresented: $showBuildInfo) {
            BuildInfoSheet()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome Back")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                Text("Stay Safe Today")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Image(systemName: "location.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(Color(red: 0.2, green: 0.7, blue: 0.3))
                    .cornerRadius(8)
                
                Text("Downtown")
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
        }
    }
    
    // MARK: - Hero Section
    private var heroSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("SafeRoute")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text("Community-powered safe walking routes for families & students")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(3)
                }
                
                Spacer()
                
                Image(systemName: "shield.lefthalf.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
                    .foregroundStyle(.linearGradient(
                        colors: [Color(red: 0.2, green: 0.7, blue: 0.3), Color(red: 0.1, green: 0.6, blue: 0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .scaleEffect(isAnimated ? 1.0 : 0.9)
                    .opacity(isAnimated ? 1.0 : 0.7)
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color(red: 0.2, green: 0.7, blue: 0.3).opacity(0.15), lineWidth: 1)
            )
        }
    }
    
    // MARK: - Quick Stats Section
    private var communityStatsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Community Impact")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            HStack(spacing: 12) {
                StatCard(
                    icon: "checkmark.circle.fill",
                    label: "Safe Routes",
                    value: "2.8K",
                    color: Color(red: 0.2, green: 0.7, blue: 0.3),
                    trend: "+12%"
                )
                
                StatCard(
                    icon: "exclamationmark.circle.fill",
                    label: "Active Reports",
                    value: "156",
                    color: Color(red: 1.0, green: 0.6, blue: 0.0),
                    trend: "+5%"
                )
                
                StatCard(
                    icon: "person.2.fill",
                    label: "Contributors",
                    value: "5.2K",
                    color: Color(red: 0.0, green: 0.5, blue: 1.0),
                    trend: "+28%"
                )
            }
        }
    }
    
    // MARK: - Safety Map Preview
    private var safetyLevelsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Route Safety Levels")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            VStack(spacing: 8) {
                SafetyLevelBar(
                    color: Color(red: 0.2, green: 0.7, blue: 0.3),
                    label: "Safe Routes",
                    percentage: 65,
                    count: "1,820 routes"
                )
                
                SafetyLevelBar(
                    color: Color(red: 1.0, green: 0.6, blue: 0.0),
                    label: "Moderate Risk",
                    percentage: 25,
                    count: "700 routes"
                )
                
                SafetyLevelBar(
                    color: Color(red: 1.0, green: 0.2, blue: 0.2),
                    label: "Unsafe Areas",
                    percentage: 10,
                    count: "280 routes"
                )
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.gray.opacity(0.1), lineWidth: 1)
            )
        }
    }
    
    // MARK: - Primary Actions Section
    private var mainActionsSection: some View {
        VStack(spacing: 12) {
            NavigationLink(destination: Text("MapView coming soon!")) {
                HStack(spacing: 12) {
                    Image(systemName: "map.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(Color(red: 0.2, green: 0.7, blue: 0.3))
                        .cornerRadius(10)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("View Safe Routes")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("Explore verified safe paths in your area")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(red: 0.2, green: 0.7, blue: 0.3).opacity(0.15), lineWidth: 1)
                )
            }
            
            NavigationLink(destination: Text("ReportView coming soon!")) {
                HStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(Color(red: 1.0, green: 0.2, blue: 0.2))
                        .cornerRadius(10)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Report Unsafe Area")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("Help keep your community informed")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(red: 1.0, green: 0.2, blue: 0.2).opacity(0.15), lineWidth: 1)
                )
            }
        }
    }
    
    // MARK: - AI Features Section
    private var aiFeatureSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                
                Text("AI Safety Analysis")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            
            VStack(spacing: 10) {
                AIFeatureItem(
                    icon: "brain.head.profile",
                    title: "Smart Recommendations",
                    description: "AI suggests optimal routes based on real-time data"
                )
                
                AIFeatureItem(
                    icon: "bell.and.waveform.fill",
                    title: "Instant Notifications",
                    description: "Get alerts about hazards on your preferred routes"
                )
                
                AIFeatureItem(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Safety Trends",
                    description: "Track neighborhood improvements over time"
                )
            }
            .padding(14)
            .background(Color(red: 0.2, green: 0.7, blue: 0.3).opacity(0.06))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(red: 0.2, green: 0.7, blue: 0.3).opacity(0.1), lineWidth: 1)
            )
        }
    }
    
    // MARK: - Community Contributions Section
    private var communityContributionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Community Activity")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            VStack(spacing: 8) {
                CommunityContributionCard(
                    userName: "Sarah M.",
                    timeAgo: "2 hours ago",
                    icon: "checkmark.circle.fill",
                    message: "Park Ave route now safe with new street lights",
                    color: Color(red: 0.2, green: 0.7, blue: 0.3),
                    type: "positive"
                )
                
                CommunityContributionCard(
                    userName: "Community Alert",
                    timeAgo: "1 hour ago",
                    icon: "exclamationmark.circle.fill",
                    message: "Construction on Main St causing temporary detours",
                    color: Color(red: 1.0, green: 0.6, blue: 0.0),
                    type: "warning"
                )
                
                CommunityContributionCard(
                    userName: "James T.",
                    timeAgo: "30 min ago",
                    icon: "checkmark.circle.fill",
                    message: "Downtown route verified - well-lit and maintained",
                    color: Color(red: 0.0, green: 0.5, blue: 1.0),
                    type: "positive"
                )
            }
        }
    }
    
    // MARK: - Trust & Safety Section
    private var trustAndSafetySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Why Trust SafeRoute?")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            VStack(spacing: 10) {
                TrustPillar(
                    number: "1",
                    icon: "person.3.sequence.fill",
                    title: "Community-Driven",
                    description: "Real reports from verified community members"
                )
                
                TrustPillar(
                    number: "2",
                    icon: "brain.fill",
                    title: "AI-Enhanced Analysis",
                    description: "Advanced algorithms verify and validate data"
                )
                
                TrustPillar(
                    number: "3",
                    icon: "clock.fill",
                    title: "Real-Time Updates",
                    description: "Live information for current conditions"
                )
                
                TrustPillar(
                    number: "4",
                    icon: "lock.fill",
                    title: "Privacy Protected",
                    description: "Your data stays private and secure"
                )
            }
        }
    }
    
    // MARK: - Bottom CTA Section
    private var bottomCTASection: some View {
        VStack(spacing: 12) {
            NavigationLink(destination: MapView()) {
                HStack(spacing: 10) {
                    Image(systemName: "arrowshape.up.circle.fill")
                    Text("Start Exploring Safe Routes")
                        .font(.subheadline)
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
            
            Text("Access 2,800+ verified safe routes and join 5,200+ community members")
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: - Build Info Sheet
struct BuildInfoSheet: View {
    @Environment(\.dismiss) var dismiss
    let buildInfo = AppBuildInfo.current
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    InfoRow(label: "App Version", value: buildInfo.displayVersion)
                    InfoRow(label: "Build Date", value: buildInfo.buildDate)
                    InfoRow(label: "Build Time", value: buildInfo.buildTime)
                    InfoRow(label: "Time Zone", value: buildInfo.buildTimeZone)
                    InfoRow(label: "Current User", value: buildInfo.currentUser)
                    InfoRow(label: "Last Updated", value: buildInfo.lastUpdated)
                }
                .padding(16)
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
                
                Spacer()
            }
            .padding(16)
            .navigationTitle("Build Information")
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

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
        .padding(10)
        .background(Color.white)
        .cornerRadius(8)
    }
}

// MARK: - Supporting Views
struct StatCard: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    let trend: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
                
                Spacer()
                
                HStack(spacing: 2) {
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .bold))
                    Text(trend)
                        .font(.caption2)
                        .fontWeight(.semibold)
                }
                .foregroundColor(color)
            }
            
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(color.opacity(0.08))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.15), lineWidth: 1)
        )
    }
}

struct SafetyLevelBar: View {
    let color: Color
    let label: String
    let percentage: Int
    let count: String
    
    var body: some View {
        VStack(spacing: 6) {
            HStack {
                HStack(spacing: 8) {
                    Circle()
                        .fill(color)
                        .frame(width: 10, height: 10)
                    
                    Text(label)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(percentage)%")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(color)
                    
                    Text(count)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.gray.opacity(0.15))
                    
                    RoundedRectangle(cornerRadius: 3)
                        .fill(color)
                        .frame(width: geometry.size.width * CGFloat(percentage) / 100)
                }
            }
            .frame(height: 5)
        }
    }
}

struct AIFeatureItem: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
                .frame(width: 32, height: 32)
                .background(Color(red: 0.2, green: 0.7, blue: 0.3).opacity(0.1))
                .cornerRadius(6)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

struct CommunityContributionCard: View {
    let userName: String
    let timeAgo: String
    let icon: String
    let message: String
    let color: Color
    let type: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(.white)
                .frame(width: 36, height: 36)
                .background(color)
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(userName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Text(timeAgo)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Text(message)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(color.opacity(0.1), lineWidth: 1)
        )
    }
}

struct TrustPillar: View {
    let number: String
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.2, green: 0.7, blue: 0.3).opacity(0.15))
                
                Text(number)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.2, green: 0.7, blue: 0.3))
            }
            .frame(width: 40, height: 40)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.1), lineWidth: 1)
        )
    }
}

#Preview {
    HomeView()
}
