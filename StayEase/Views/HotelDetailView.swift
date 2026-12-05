//
//  HotelDetailView.swift
//  StayEase
//
//  Created by Abdullah Almuhairi on 10/11/2026.
//
import SwiftUI
import SwiftData
import MapKit

struct HotelDetailView: View {
    let hotel: Hotel
    @ObservedObject var locationManager: LocationManager

    @Query(sort: \Booking.checkIn) private var bookings: [Booking]
    
    @State private var isPresentingEdit = false
    @State private var isPresentingBooking = false

    var body: some View {
        List {
            Section {
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(colorFromName(hotel.colorName))
                        .frame(height: 200)

                    VStack(spacing: 12) {
                        Image(systemName: hotel.iconName)
                            .font(.system(size: 70))
                            .foregroundColor(.white)
                        StarsView(stars: hotel.stars, color: .white)
                    }

                    if hotel.isFavorite {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "heart.fill")
                                    .foregroundColor(.pink)
                                    .padding(8)
                                    .background(Color.white)
                                    .clipShape(Circle())
                            }
                            Spacer()
                        }
                        .padding()
                    }
                }
                .onTapGesture(count: 2) {
                    hotel.isFavorite = !hotel.isFavorite   // Update
                }

                Text("Tip: double-tap the picture to add it to your favourites.")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Section("About") {
                if locationManager.distanceText(hotel: hotel) != "" {
                    HStack {
                        Image(systemName: "location")
                        Text(locationManager.distanceText(hotel: hotel))
                    }
                    .foregroundColor(.gray)
                }
                Text(hotel.name)
                    .font(.title2)
                    .bold()
                HStack {
                    Image(systemName: "mappin.and.ellipse")
                    Text(hotel.address + ", " + hotel.city)
                }
                .foregroundColor(.gray)
                HStack {
                    RatingBadgeView(rating: hotel.guestRating)
                    Text("Guest rating")
                        .foregroundColor(.gray)
                }
                Text(hotel.about)
            }

            Section("Amenities") {
                if hotel.hasWifi {
                    AmenityRow(icon: "wifi", name: "Free Wi-Fi")
                }
                if hotel.hasPool {
                    AmenityRow(icon: "figure.pool.swim", name: "Pool")
                }
                if hotel.hasSpa {
                    AmenityRow(icon: "leaf.fill", name: "Spa")
                }
                if hotel.hasGym {
                    AmenityRow(icon: "dumbbell.fill", name: "Gym")
                }
                if hotel.hasParking {
                    AmenityRow(icon: "car.fill", name: "Parking")
                }
                if hotel.hasBreakfast {
                    AmenityRow(icon: "cup.and.saucer.fill", name: "Breakfast")
                }
                if !hotel.hasWifi && !hotel.hasPool && !hotel.hasSpa && !hotel.hasGym && !hotel.hasParking && !hotel.hasBreakfast {
                    Text("No amenities listed.")
                        .foregroundColor(.gray)
                }
            }

            Section("Location") {
                Map(interactionModes: []) {
                    Marker(hotel.name, coordinate: hotel.coordinate)
                        .tint(colorFromName(hotel.colorName))
                }
                .frame(height: 200)
                .cornerRadius(12)
            }

            Section("Your bookings here") {
                if myBookings().isEmpty {
                    Text("You have no bookings at this hotel yet.")
                        .foregroundColor(.gray)
                }
                ForEach(myBookings()) { booking in
                    HStack {
                        Text(dateText(booking.checkIn) + " - " + dateText(booking.checkOut))
                        Spacer()
                        Text(booking.roomType)
                            .foregroundColor(.gray)
                    }
                    .font(.subheadline)
                }
            }

            Section {
                HStack {
                    VStack(alignment: .leading) {
                        Text(priceText(hotel.pricePerNight))
                            .font(.title3)
                            .bold()
                        Text("per night, Standard room")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Button {
                        isPresentingBooking = true
                    } label: {
                        Text("Book now")
                            .font(.headline)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                }
            }
        }
        .navigationTitle(hotel.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack {
                    Button {
                        hotel.isFavorite = !hotel.isFavorite
                    } label: {
                        Image(systemName: hotel.isFavorite ? "heart.fill" : "heart")
                            .foregroundColor(.pink)
                    }
                    Button("Edit") {
                        isPresentingEdit = true
                    }
                }
            }
        }
        .sheet(isPresented: $isPresentingEdit) {
            HotelFormView(hotelToEdit: hotel, locationManager: locationManager)
        }
        .sheet(isPresented: $isPresentingBooking) {
            BookingFormView(hotel: hotel, bookingToEdit: nil)
        }
    }

    func myBookings() -> [Booking] {
        var result: [Booking] = []
        for booking in bookings {
            if booking.hotel?.id == hotel.id {
                result.append(booking)
            }
        }
        return result
    }
}
