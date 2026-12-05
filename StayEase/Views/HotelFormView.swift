//
//  HotelFormView.swift
//  StayEase
//
//  Created by Abdullah Almuhairi on 25/11/2026.
//
import SwiftUI
import SwiftData

struct HotelFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    let hotelToEdit: Hotel?
    @ObservedObject var locationManager: LocationManager

    @State private var name = ""
    @State private var city = ""
    @State private var address = ""
    @State private var about = ""
    @State private var price = ""
    @State private var stars = 4
    @State private var guestRating = "4.0"
    @State private var latitude = ""
    @State private var longitude = ""
    @State private var iconName = "building.2.fill"
    @State private var colorName = "Blue"
    @State private var hasWifi = true
    @State private var hasPool = false
    @State private var hasSpa = false
    @State private var hasGym = false
    @State private var hasParking = false
    @State private var hasBreakfast = false

    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var didLoad = false

    let starChoices = [1, 2, 3, 4, 5]

    var body: some View {
        NavigationStack {
            Form {
                Section("Hotel") {
                    TextField("Hotel name", text: $name)
                    TextField("City", text: $city)
                    TextField("Street address", text: $address)

                    Picker("Icon", selection: $iconName) {
                        ForEach(hotelIcons, id: \.self) { icon in
                            Image(systemName: icon)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())

                    Picker("Colour", selection: $colorName) {
                        ForEach(colorNames, id: \.self) { color in
                            Text(color)
                        }
                    }
                }

                Section("Price and rating") {
                    TextField("Price per night (AED)", text: $price)
                        .keyboardType(.decimalPad)

                    Picker("Stars", selection: $stars) {
                        ForEach(starChoices, id: \.self) { number in
                            Text("\(number) ★")
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())

                    TextField("Guest rating from 1 to 5, e.g. 4.5", text: $guestRating)
                        .keyboardType(.decimalPad)
                }

                Section("Amenities") {
                    Toggle(isOn: $hasWifi) { Text("Free Wi-Fi") }
                    Toggle(isOn: $hasPool) { Text("Pool") }
                    Toggle(isOn: $hasSpa) { Text("Spa") }
                    Toggle(isOn: $hasGym) { Text("Gym") }
                    Toggle(isOn: $hasParking) { Text("Parking") }
                    Toggle(isOn: $hasBreakfast) { Text("Breakfast") }
                }

                Section("Description") {
                    TextEditor(text: $about)
                        .frame(height: 100)
                }

                Section("Location") {
                    TextField("Latitude, e.g. 25.2048", text: $latitude)
                        .keyboardType(.decimalPad)
                    TextField("Longitude, e.g. 55.2708", text: $longitude)
                        .keyboardType(.decimalPad)
                    Button("Use my current location") {
                        useMyLocation()
                    }
                }
            }
            .navigationTitle(hotelToEdit == nil ? "New Hotel" : "Edit Hotel")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveHotel()
                    }
                    .disabled(name.isEmpty)
                }
            }
            .alert(isPresented: $showAlert) {
                Alert(title: Text("Check your details"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
            }
            .onAppear {
                loadHotel()
            }
        }
    }

    func loadHotel() {
        if didLoad {
            return
        }
        didLoad = true

        if let hotel = hotelToEdit {
            name = hotel.name
            city = hotel.city
            address = hotel.address
            about = hotel.about
            price = "\(Int(hotel.pricePerNight))"
            stars = hotel.stars
            guestRating = "\(hotel.guestRating)"
            latitude = String(hotel.latitude)
            longitude = String(hotel.longitude)
            iconName = hotel.iconName
            colorName = hotel.colorName
            hasWifi = hotel.hasWifi
            hasPool = hotel.hasPool
            hasSpa = hotel.hasSpa
            hasGym = hotel.hasGym
            hasParking = hotel.hasParking
            hasBreakfast = hotel.hasBreakfast
        }
    }
    func useMyLocation() {
        if let location = locationManager.userLocation {
            latitude = String(format: "%.4f", location.coordinate.latitude)
            longitude = String(format: "%.4f", location.coordinate.longitude)
        } else {
            locationManager.requestPermission()
            alertMessage = "Your location is not ready yet. Allow location access, wait a moment and try again."
            showAlert = true
        }
    }

    func saveHotel() {
        if name.count < 3 {
            alertMessage = "Hotel name must be at least 3 characters."
            showAlert = true
            return
        }
        if city.isEmpty {
            alertMessage = "Please enter the city."
            showAlert = true
            return
        }

        var priceValue = 0.0
        if let number = Double(price) {
            priceValue = number
        }
        if priceValue <= 0 {
            alertMessage = "Price must be a number greater than 0."
            showAlert = true
            return
        }

        var ratingValue = 0.0
        if let number = Double(guestRating) {
            ratingValue = number
        }
        if ratingValue < 1 || ratingValue > 5 {
            alertMessage = "Guest rating must be a number from 1 to 5."
            showAlert = true
            return
        }

        var latitudeValue = 0.0
        if let number = Double(latitude) {
            latitudeValue = number
        } else {
            alertMessage = "Latitude must be a number, e.g. 25.2048."
            showAlert = true
            return
        }

        var longitudeValue = 0.0
        if let number = Double(longitude) {
            longitudeValue = number
        } else {
            alertMessage = "Longitude must be a number, e.g. 55.2708."
            showAlert = true
            return
        }

        if latitudeValue < -90 || latitudeValue > 90 || longitudeValue < -180 || longitudeValue > 180 {
            alertMessage = "Latitude must be between -90 and 90, and longitude between -180 and 180."
            showAlert = true
            return
        }

        var description = about
        if description.isEmpty {
            description = "A new hotel added by you."
        }

        if let hotel = hotelToEdit {
            hotel.name = name
            hotel.city = city
            hotel.address = address
            hotel.about = description
            hotel.pricePerNight = priceValue
            hotel.stars = stars
            hotel.guestRating = ratingValue
            hotel.latitude = latitudeValue
            hotel.longitude = longitudeValue
            hotel.iconName = iconName
            hotel.colorName = colorName
            hotel.hasWifi = hasWifi
            hotel.hasPool = hasPool
            hotel.hasSpa = hasSpa
            hotel.hasGym = hasGym
            hotel.hasParking = hasParking
            hotel.hasBreakfast = hasBreakfast
        } else {
            let newHotel = Hotel(name: name, city: city, address: address, about: description,
                                 pricePerNight: priceValue, stars: stars, guestRating: ratingValue,
                                 latitude: latitudeValue, longitude: longitudeValue,
                                 iconName: iconName, colorName: colorName,
                                 hasWifi: hasWifi, hasPool: hasPool, hasSpa: hasSpa,
                                 hasGym: hasGym, hasParking: hasParking, hasBreakfast: hasBreakfast)
            modelContext.insert(newHotel)
        }

        dismiss()
    }
}
