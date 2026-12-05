

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var hotels: [Hotel]
    let locationManager: LocationManager

    var body: some View {
        TabView {
            ExploreView(locationManager: locationManager)
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    Text("Explore")
                }

            MapScreenView(locationManager: locationManager)
                .tabItem {
                    Image(systemName: "map.fill")
                    Text("Map")
                }

            TripsView()
                .tabItem {
                    Image(systemName: "suitcase.fill")
                    Text("My Trips")
                }

            ProfileView(locationManager: locationManager)
                .tabItem {
                    Image(systemName: "person.crop.circle")
                    Text("Profile")
                }
        }
        .onAppear {
            addSampleHotelsFirstTime()
        }
    }

    // Adds the sample hotels when there are no hotels saved
    func addSampleHotelsFirstTime() {
        if hotels.isEmpty {
            addSampleHotels(modelContext: modelContext)
            try? modelContext.save()   // save straight away
        }
    }
}
