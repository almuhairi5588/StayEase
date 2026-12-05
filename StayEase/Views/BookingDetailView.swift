//
//  BookingDetailView.swift
//  StayEase
//
//  Created by Abdullah Almuhairi on 02/12/2026.
//

import SwiftUI

struct BookingDetailView: View {
    let booking: Booking

    @State private var isPresentingEdit = false

    var body: some View {
        List {
            if let hotel = booking.hotel {
                Section {
                    HStack(spacing: 12) {
                        HotelPictureView(hotel: hotel)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(hotel.name)
                                .font(.headline)
                            Text(hotel.city)
                                .foregroundColor(.gray)
                            StarsView(stars: hotel.stars)
                        }
                    }
                }
            }

            Section("Stay") {
                DetailRow(title: "Check-in", value: dateText(booking.checkIn))
                DetailRow(title: "Check-out", value: dateText(booking.checkOut))
                DetailRow(title: "Nights", value: "\(numberOfNights(checkIn: booking.checkIn, checkOut: booking.checkOut))")
                DetailRow(title: "Room", value: booking.roomType)
                DetailRow(title: "Guests", value: "\(booking.guests)")
            }

            Section("Guest") {
                DetailRow(title: "Name", value: booking.guestName)
                DetailRow(title: "Email", value: booking.email)
                DetailRow(title: "Mobile", value: booking.phone)
                if !booking.specialRequests.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Special requests")
                        Text(booking.specialRequests)
                            .foregroundColor(.gray)
                    }
                }
            }

            Section("Payment") {
                DetailRow(title: "Total (pay at hotel)", value: priceText(booking.totalPrice))
                HStack {
                    Image(systemName: booking.remindMe ? "bell.fill" : "bell.slash")
                    Text(booking.remindMe ? "Check-in reminder is on" : "No reminder")
                }
                .foregroundColor(booking.remindMe ? Color.orange : Color.gray)
            }

            Section {
                Text("To cancel this booking, go back to My Trips and swipe left on it.")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .navigationTitle("Booking")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") {
                    isPresentingEdit = true
                }
                .disabled(booking.hotel == nil)
            }
        }
        .sheet(isPresented: $isPresentingEdit) {
            if let hotel = booking.hotel {
                BookingFormView(hotel: hotel, bookingToEdit: booking)
            }
        }
    }
}
