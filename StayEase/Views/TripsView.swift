//
//  TripsView.swift
//  StayEase
//
//  Created by Abdullah Almuhairi on 02/12/2026.
//

import SwiftUI
import SwiftData

struct TripsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Booking.checkIn) private var bookings: [Booking]

    @State private var filter = "Upcoming"
    let filters = ["Upcoming", "Past"]

    var body: some View {
        NavigationStack {
            List {
                Picker("Show", selection: $filter) {
                    ForEach(filters, id: \.self) { choice in
                        Text(choice)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())

                if shownBookings().isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "suitcase")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        Text(filter == "Upcoming" ? "No upcoming trips" : "No past trips")
                            .font(.headline)
                        Text("Find a hotel in Explore and book your next stay.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }

                ForEach(shownBookings()) { booking in
                    NavigationLink(destination: BookingDetailView(booking: booking)) {
                        BookingRowView(booking: booking)
                    }
                }
                .onDelete(perform: cancelBookings)

                if !shownBookings().isEmpty {
                    DetailRow(title: "Total", value: priceText(totalOfShownBookings()))
                    Text("Swipe left on a trip to cancel it.")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .navigationTitle("My Trips")
        }
    }
    func shownBookings() -> [Booking] {
        var result: [Booking] = []
        for booking in bookings {
            let daysLeft = numberOfNights(checkIn: Date(), checkOut: booking.checkOut)
            let isUpcoming = daysLeft >= 0
            if filter == "Upcoming" && isUpcoming {
                result.append(booking)
            } else if filter == "Past" && !isUpcoming {
                result.append(booking)
            }
        }
        return result
    }

    func totalOfShownBookings() -> Double {
        var total = 0.0
        for booking in shownBookings() {
            total += booking.totalPrice
        }
        return total
    }
    func cancelBookings(offsets: IndexSet) {
        let list = shownBookings()
        for index in offsets {
            let booking = list[index]
            cancelReminder(bookingID: booking.id.uuidString)
            modelContext.delete(booking)
        }
    }
}
struct BookingRowView: View {
    let booking: Booking

    var body: some View {
        HStack(spacing: 12) {
            if let hotel = booking.hotel {
                HotelPictureView(hotel: hotel, size: 50)
            }

            VStack(alignment: .leading, spacing: 4) {
                if let hotel = booking.hotel {
                    Text(hotel.name)
                        .font(.headline)
                } else {
                    Text("Hotel removed")
                        .font(.headline)
                }
                Text(dateText(booking.checkIn) + " - " + dateText(booking.checkOut))
                    .font(.subheadline)
                Text("\(numberOfNights(checkIn: booking.checkIn, checkOut: booking.checkOut)) night(s) · \(booking.roomType) · \(booking.guests) guest(s)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(priceText(booking.totalPrice))
                    .font(.subheadline)
                    .bold()
                if booking.remindMe {
                    Image(systemName: "bell.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
        }
    }
}
