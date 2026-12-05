//
//  BookingFormView.swift
//  StayEase
//
//  Created by Abdullah Almuhairi on 01/12/2026.
//

import SwiftUI
import SwiftData

struct BookingFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss

    let hotel: Hotel
    let bookingToEdit: Booking?

    @State private var guestName = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var guests = 2
    @State private var roomType = "Standard"
    @State private var checkIn = Date()
    @State private var checkOut = Date().addingTimeInterval(24 * 60 * 60)
    @State private var specialRequests = ""
    @State private var remindMe = true

    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var bookingSaved = false
    @State private var didLoad = false

    var nights: Int {
        numberOfNights(checkIn: checkIn, checkOut: checkOut)
    }

    var pricePerNight: Double {
        hotel.pricePerNight * roomMultiplier(roomType: roomType)
    }

    var totalPrice: Double {
        pricePerNight * Double(nights)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 12) {
                        HotelPictureView(hotel: hotel, size: 50)
                        VStack(alignment: .leading) {
                            Text(hotel.name)
                                .font(.headline)
                            Text(hotel.city)
                                .foregroundColor(.gray)
                        }
                    }
                }

                Section("Stay") {
                    DatePicker("Check-in", selection: $checkIn, displayedComponents: .date)
                    DatePicker("Check-out", selection: $checkOut, displayedComponents: .date)

                    Picker("Room", selection: $roomType) {
                        ForEach(roomTypes, id: \.self) { room in
                            Text(room)
                        }
                    }

                    Picker("Guests", selection: $guests) {
                        ForEach(guestChoices, id: \.self) { number in
                            Text("\(number)")
                        }
                    }

                    Text("A \(roomType) room fits up to \(maxGuests(roomType: roomType)) guests.")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Section("Guest details") {
                    TextField("Full name", text: $guestName)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                    TextField("Mobile number, e.g. 0501234567", text: $phone)
                        .keyboardType(.phonePad)
                }

                Section("Special requests") {
                    TextEditor(text: $specialRequests)
                        .frame(height: 80)
                }

                Section("Reminder") {
                    Toggle(isOn: $remindMe) {
                        Text("Remind me the day before check-in")
                    }
                }

                Section("Price") {
                    DetailRow(title: "Price per night (\(roomType))", value: priceText(pricePerNight))
                    DetailRow(title: "Nights", value: "\(nights)")
                    HStack {
                        Text("Total")
                            .font(.headline)
                        Spacer()
                        Text(priceText(totalPrice))
                            .font(.headline)
                    }
                }
            }
            .navigationTitle(bookingToEdit == nil ? "Book Your Stay" : "Edit Booking")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(bookingToEdit == nil ? "Confirm" : "Save") {
                        handleBooking()
                    }
                    .disabled(guestName.isEmpty)
                }
            }
            .alert(isPresented: $showAlert) {
                Alert(title: Text(alertTitle),
                      message: Text(alertMessage),
                      dismissButton: .default(Text("OK"), action: {
                          if bookingSaved {
                              dismiss()
                          }
                      }))
            }
            .onAppear {
                loadValues()
            }
        }
    }

    func loadValues() {
        if didLoad {
            return
        }
        didLoad = true

        if let booking = bookingToEdit {
            guestName = booking.guestName
            email = booking.email
            phone = booking.phone
            guests = booking.guests
            roomType = booking.roomType
            checkIn = booking.checkIn
            checkOut = booking.checkOut
            specialRequests = booking.specialRequests
            remindMe = booking.remindMe
        } else {
            if let savedName = UserDefaults.standard.string(forKey: "userName") {
                guestName = savedName
            }
            if let savedEmail = UserDefaults.standard.string(forKey: "userEmail") {
                email = savedEmail
            }
            if let savedPhone = UserDefaults.standard.string(forKey: "userPhone") {
                phone = savedPhone
            }
            let savedGuests = UserDefaults.standard.integer(forKey: "defaultGuests")
            if savedGuests > 0 {
                guests = savedGuests
            }
            if let savedRoom = UserDefaults.standard.string(forKey: "preferredRoom") {
                roomType = savedRoom
            }
        }
    }

    func showError(_ message: String) {
        alertTitle = "Check your details"
        alertMessage = message
        bookingSaved = false
        showAlert = true
    }

    func handleBooking() {
        if guestName.count < 3 {
            showError("Name must be at least 3 characters.")
            return
        }
        if !email.contains("@") || !email.contains(".") {
            showError("Please enter a valid email, e.g. name@example.com.")
            return
        }
        if Int(phone) == nil || phone.count < 9 || phone.count > 15 {
            showError("Mobile number must be 9 to 15 digits, numbers only.")
            return
        }
        if numberOfNights(checkIn: Date(), checkOut: checkIn) < 0 {
            showError("Check-in can't be in the past.")
            return
        }
        if nights < 1 {
            showError("Check-out must be at least one day after check-in.")
            return
        }
        if guests > maxGuests(roomType: roomType) {
            showError("A \(roomType) room fits up to \(maxGuests(roomType: roomType)) guests. Choose a bigger room or fewer guests.")
            return
        }

        if let booking = bookingToEdit {
            booking.guestName = guestName
            booking.email = email
            booking.phone = phone
            booking.guests = guests
            booking.roomType = roomType
            booking.checkIn = checkIn
            booking.checkOut = checkOut
            booking.specialRequests = specialRequests
            booking.remindMe = remindMe
            booking.totalPrice = totalPrice
            updateReminder(booking: booking)
            alertTitle = "Booking updated"
        } else {
            let newBooking = Booking(guestName: guestName, email: email, phone: phone,
                                     guests: guests, roomType: roomType,
                                     checkIn: checkIn, checkOut: checkOut,
                                     specialRequests: specialRequests,
                                     remindMe: remindMe, totalPrice: totalPrice)
            modelContext.insert(newBooking)
            newBooking.hotel = hotel
            updateReminder(booking: newBooking)
            alertTitle = "Booking confirmed"
        }

        saveDetailsFirstTime()

        alertMessage = "\(hotel.name)\n\(dateText(checkIn)) to \(dateText(checkOut))\n\(nights) night(s), total \(priceText(totalPrice))"
        if remindMe {
            alertMessage = alertMessage + "\nWe will remind you the day before check-in."
        }
        bookingSaved = true
        showAlert = true
    }

    func updateReminder(booking: Booking) {
        if booking.remindMe {
            scheduleCheckInReminder(bookingID: booking.id.uuidString, hotelName: hotel.name, checkIn: booking.checkIn)
        } else {
            cancelReminder(bookingID: booking.id.uuidString)
        }
    }

    func saveDetailsFirstTime() {
        let savedName = UserDefaults.standard.string(forKey: "userName")
        if savedName == nil || savedName == "" {
            UserDefaults.standard.set(guestName, forKey: "userName")
            UserDefaults.standard.set(email, forKey: "userEmail")
            UserDefaults.standard.set(phone, forKey: "userPhone")
        }
    }
}
