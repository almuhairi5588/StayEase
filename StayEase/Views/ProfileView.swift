//
//  ProfileView.swift
//  StayEase
//
//  Created by Abdullah Almuhairi on 05/12/2026.
//

import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var hotels: [Hotel]
    @Query private var bookings: [Booking]
    @ObservedObject var locationManager: LocationManager

    @State private var userName = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var defaultGuests = 2
    @State private var preferredRoom = "Standard"
    @State private var mapStyle = "Standard"
    @State private var demoMode = false

    @State private var showSavedAlert = false
    @State private var savedMessage = ""
    @State private var showResetAlert = false

    let mapStyleNames = ["Standard", "Hybrid"]

    var body: some View {
        NavigationStack {
            Form {
                // Header, like the "Nesting Stack Views" example in Unit 2.1
                Section {
                    HStack(spacing: 16) {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.blue)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(userName.isEmpty ? "Welcome, traveller" : userName)
                                .font(.title3)
                                .bold()
                            Text("\(bookings.count) booking(s) · \(numberOfFavorites()) favourite(s)")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                }

                Section("Your details") {
                    TextField("Full name", text: $userName)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                    TextField("Mobile number", text: $phone)
                        .keyboardType(.phonePad)
                }

                Section("Preferences") {
                    Picker("Default guests", selection: $defaultGuests) {
                        ForEach(guestChoices, id: \.self) { number in
                            Text("\(number)")
                        }
                    }
                    Picker("Preferred room", selection: $preferredRoom) {
                        ForEach(roomTypes, id: \.self) { room in
                            Text(room)
                        }
                    }
                    Picker("Default map style", selection: $mapStyle) {
                        ForEach(mapStyleNames, id: \.self) { styleName in
                            Text(styleName)
                        }
                    }
                }

                Section("Notifications") {
                    Button("Allow notifications") {
                        requestNotificationPermission()
                    }
                    Toggle(isOn: $demoMode) {
                        Text("Demo mode (reminder 10 seconds after booking)")
                    }
                }

                Section("Location") {
                    DetailRow(title: "Permission", value: locationManager.permissionText)
                    if let location = locationManager.userLocation {
                        DetailRow(title: "My location",
                                  value: String(format: "%.4f, %.4f", location.coordinate.latitude, location.coordinate.longitude))
                    }
                    Button("Allow location") {
                        locationManager.requestPermission()
                    }
                }

                Section {
                    Button("Save profile") {
                        saveProfile()
                    }
                    .alert(isPresented: $showSavedAlert) {
                        Alert(title: Text("Profile"), message: Text(savedMessage), dismissButton: .default(Text("OK")))
                    }
                }

                Section("Data") {
                    Button("Reset sample data") {
                        showResetAlert = true
                    }
                    .foregroundColor(.red)
                    .alert(isPresented: $showResetAlert) {
                        // An alert with two buttons asks "Are you sure?"
                        Alert(title: Text("Reset all data?"),
                              message: Text("All bookings and hotels you added will be deleted. Your profile stays."),
                              primaryButton: .destructive(Text("Reset"), action: {
                                  resetData()
                              }),
                              secondaryButton: .cancel())
                    }
                }
            }
            .navigationTitle("Profile")
            .onAppear {
                loadProfile()
            }
        }
    }

    func loadProfile() {
        if let savedName = UserDefaults.standard.string(forKey: "userName") {
            userName = savedName
        }
        if let savedEmail = UserDefaults.standard.string(forKey: "userEmail") {
            email = savedEmail
        }
        if let savedPhone = UserDefaults.standard.string(forKey: "userPhone") {
            phone = savedPhone
        }
        let savedGuests = UserDefaults.standard.integer(forKey: "defaultGuests")
        if savedGuests > 0 {
            defaultGuests = savedGuests
        }
        if let savedRoom = UserDefaults.standard.string(forKey: "preferredRoom") {
            preferredRoom = savedRoom
        }
        if let savedStyle = UserDefaults.standard.string(forKey: "mapStyle") {
            mapStyle = savedStyle
        }
        demoMode = UserDefaults.standard.bool(forKey: "demoMode")
    }

    func saveProfile() {
        if !email.isEmpty && (!email.contains("@") || !email.contains(".")) {
            savedMessage = "Please enter a valid email, e.g. name@example.com."
            showSavedAlert = true
            return
        }
        if !phone.isEmpty && Int(phone) == nil {
            savedMessage = "Mobile number must contain numbers only."
            showSavedAlert = true
            return
        }

        UserDefaults.standard.set(userName, forKey: "userName")
        UserDefaults.standard.set(email, forKey: "userEmail")
        UserDefaults.standard.set(phone, forKey: "userPhone")
        UserDefaults.standard.set(defaultGuests, forKey: "defaultGuests")
        UserDefaults.standard.set(preferredRoom, forKey: "preferredRoom")
        UserDefaults.standard.set(mapStyle, forKey: "mapStyle")
        UserDefaults.standard.set(demoMode, forKey: "demoMode")

        savedMessage = "Your profile was saved on this iPhone."
        showSavedAlert = true
    }

    func numberOfFavorites() -> Int {
        var count = 0
        for hotel in hotels {
            if hotel.isFavorite {
                count += 1
            }
        }
        return count
    }
    func resetData() {
        cancelAllReminders()
        for booking in bookings {
            modelContext.delete(booking)
        }
        for hotel in hotels {
            modelContext.delete(hotel)
        }
        addSampleHotels(modelContext: modelContext)
    }
}
