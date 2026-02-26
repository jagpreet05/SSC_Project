import SwiftUI
import MapKit

struct DiscoveryView: View {
    @StateObject private var locationManager = LocationManager()
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090),
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )
    @State private var selectedGuide: Guide?
    @State private var selectedCategory: String = "All"
    
    let categories = ["All", "Food", "History", "Art", "Architecture"]
    
    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                // Map Layer
                Map(coordinateRegion: $region, showsUserLocation: true, annotationItems: filteredGuides) { guide in
                    MapAnnotation(coordinate: guide.coordinate) {
                        GuideAnnotationView(guide: guide)
                            .onTapGesture {
                                withAnimation(.spring()) {
                                    selectedGuide = guide
                                }
                            }
                    }
                }
                .ignoresSafeArea(edges: .top)
                
                // Interaction Layer: Filter Bar (at top)
                VStack {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(categories, id: \.self) { category in
                                CategoryFilterBtn(title: category, isSelected: selectedCategory == category) {
                                    selectedCategory = category
                                }
                            }
                        }
                        .padding()
                    }
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    Spacer()
                    
                    // Guide Preview Card (at bottom)
                    if let guide = selectedGuide {
                        GuidePreviewCard(guide: guide) {
                            // Show full detail via sheet
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("Find Your Guide")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                locationManager.requestPermission()
            }
        }
    }
    
    var filteredGuides: [Guide] {
        if selectedCategory == "All" {
            return Guide.mockGuides
        } else {
            return Guide.mockGuides.filter { $0.specialties.contains(selectedCategory) }
        }
    }
}

struct GuidePreviewCard: View {
    let guide: Guide
    let action: () -> Void
    @State private var showingSheet = false
    
    var body: some View {
        Button(action: { showingSheet = true }) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Theme.mainGradient)
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "person.fill")
                        .foregroundColor(.white)
                        .font(.title2)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(guide.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.caption)
                        Text("\(guide.rating, specifier: "%.1f")")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("•")
                        Text(guide.specialties.first ?? "")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            .padding(.horizontal)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingSheet) {
            GuideDetailView(guide: guide)
        }
    }
}

struct CategoryFilterBtn: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color.white.opacity(0.8))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
    }
}

struct GuideAnnotationView: View {
    let guide: Guide
    
    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(.white)
                    .frame(width: 44, height: 44)
                    .shadow(radius: 4)
                
                Image(systemName: "person.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(.blue)
            }
            .overlay(
                Circle()
                    .stroke(Color.blue, lineWidth: 2)
            )
            
            Text(guide.name)
                .font(.system(size: 10, weight: .bold))
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(.ultraThinMaterial)
                .cornerRadius(8)
        }
    }
}
