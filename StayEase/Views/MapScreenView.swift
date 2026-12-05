//
//  MapScreenView.swift
//  StayEase
//
//  Created by Abdullah Almuhairi on 05/12/2026.
//

import SwiftUI
import SwiftData
import MapKit

struct MapScreenView: View {
    @Query(sort: \Hotel.name) private var hotels: [Hotel]
    @ObservedObject var locationManager: LocationManager

    @State private var position: MapCameraPosition = .automatic
    @State private var selectedHotel: Hotel?
    @State private var mapStyleName = "Standard"

    let mapStyleNames = ["Standard", "Hybrid"]

    var body: some View {
        NavigationStack {
            ZStack {
                Map(position: $position, interactionModes: .all) {
                    UserAnnotation()

                    ForEach(hotels) { hotel in
                        Annotation(hotel.name, coordinate: hotel.coordinate, anchor: .bottom) {
                            HotelPinView(hotel: hotel, isSelected: selectedHotel?.id == hotel.id)
                                .onTapGesture {
                                    selectedHotel = hotel
                                }
                        }
                    }
                }
                .mapStyle(chosenMapStyle())
                .mapControls {
                    MapPitchToggle()
                    MapUserLocationButton()
                    MapCompass()
                }

                VStack {
                    Picker("Map style", selection: $mapStyleName) {
                        ForEach(mapStyleNames, id: \.self) { styleName in
                            Text(styleName)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(8)
                    .background(Color(UIColor.systemBackground))
                    .cornerRadius(10)
                    .padding(.leading)
                    .padding(.trailing, 70)
                    .padding(.top, 8)

                    Spacer()
                    
                    if let hotel = selectedHotel {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(alignment: .top, spacing: 12) {
                                HotelPictureView(hotel: hotel, size: 56)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(hotel.name)
                                        .font(.headline)
                                    StarsView(stars: hotel.stars)
                                    Text(priceText(hotel.pricePerNight) + " / night")
                                        .font(.subheadline)
                                }
                                Spacer()
                                Button {
                                    selectedHotel = nil
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.gray)
                                }
                            }

                            HStack {
                                Image(systemName: "mappin.and.ellipse")
                                Text(hotel.address + ", " + hotel.city)
                            }
                            .font(.subheadline)
                            .foregroundColor(.gray)

                            if locationManager.distanceText(hotel: hotel) != "" {
                                HStack {
                                    Image(systemName: "location")
                                    Text(locationManager.distanceText(hotel: hotel))
                                }
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            }

                            NavigationLink(destination: HotelDetailView(hotel: hotel, locationManager: locationManager)) {
                                Text("View details")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                            }
                        }
                        .padding()
                        .background(Color(UIColor.systemBackground))
                        .cornerRadius(20)
                        .shadow(radius: 5)
                        .padding()
                    }
                }
            }
            .navigationTitle("Map")
            .onAppear {
                locationManager.requestPermission()

                if let savedStyle = UserDefaults.standard.string(forKey: "mapStyle") {
                    mapStyleName = savedStyle
                }
            }
        }
    }

    func chosenMapStyle() -> MapStyle {
        if mapStyleName == "Hybrid" {
            return .hybrid(elevation: .realistic)
        } else {
            return .standard(elevation: .realistic)
        }
    }
}

struct HotelPinView: View {
    let hotel: Hotel
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 2) {
            ZStack {
                Circle()
                    .fill(colorFromName(hotel.colorName))
                    .frame(width: isSelected ? 48 : 36, height: isSelected ? 48 : 36)
                    .shadow(radius: 3)
                Image(systemName: hotel.isFavorite ? "heart.fill" : "bed.double.fill")
                    .font(isSelected ? .title3 : .footnote)
                    .foregroundColor(.white)
            }

            Text(priceText(hotel.pricePerNight))
                .font(.caption2)
                .bold()
                .foregroundColor(.black)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.white)
                .cornerRadius(8)
        }
    }
}
