import SwiftUI
import MapKit

struct LocationSearchView: View {
    @EnvironmentObject var router: AppRouter
    @StateObject private var mapViewModel = HomeMapViewModel()
    @State private var selectedVehicleID: String = "bike"
    @State private var showSearch: Bool = false

    var body: some View {
        ZStack(alignment: .top) {
            HomeMapView(viewModel: mapViewModel)
                .ignoresSafeArea()

            GeometryReader { geo in
                VStack(spacing: 0) {
                    searchBar
                        .padding(.horizontal, 16)
                        .padding(.top, geo.safeAreaInsets.top + 12)

                    Spacer()

                    if mapViewModel.destinationItem != nil {
                        VehicleBottomSheet(
                            destination: mapViewModel.destinationItem,
                            vehicleOptions: mapViewModel.vehicleOptions,
                            selectedVehicleID: $selectedVehicleID,
                            fareEstimates: mapViewModel.fareEstimates,
                            isFetchingFares: mapViewModel.isFetchingFares,
                            isBooking: mapViewModel.isBooking,
                            bookingError: mapViewModel.bookingError,
                            onConfirm: {
                                Task {
                                    await mapViewModel.bookTrip(vehicleID: selectedVehicleID, router: router)
                                }
                            },
                            onCancel: {
                                mapViewModel.clearRoute()
                                selectedVehicleID = mapViewModel.vehicleOptions.first?.id ?? "bike"
                            }
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    } else {
                        VStack(spacing: 0) {
                            if !mapViewModel.isFollowingUser {
                                HStack {
                                    Spacer()
                                    recenterButton
                                        .padding(.trailing, 16)
                                        .padding(.bottom, 12)
                                }
                                .transition(.scale(scale: 0.8).combined(with: .opacity))
                            }
                            RyduuTabBar()
                        }
                    }
                }
                .animation(.easeInOut(duration: 0.3), value: mapViewModel.destinationItem != nil)
                .animation(.easeInOut(duration: 0.2), value: mapViewModel.isFollowingUser)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .onAppear { mapViewModel.onAppear() }
        .onChange(of: mapViewModel.destinationItem != nil) { hasDestination in
            guard hasDestination else { return }
            Task { await mapViewModel.fetchFareForVehicle(selectedVehicleID) }
        }
        .onChange(of: selectedVehicleID) { vehicleID in
            guard mapViewModel.destinationItem != nil else { return }
            Task { await mapViewModel.fetchFareForVehicle(vehicleID) }
        }
        .fullScreenCover(isPresented: $showSearch) {
            DestinationSearchView(
                onSelect: { item in
                    showSearch = false
                    Task {
                        // Wait briefly for location if not yet available
                        var attempts = 0
                        while mapViewModel.currentCoordinate == nil, attempts < 10 {
                            try? await Task.sleep(for: .milliseconds(300))
                            attempts += 1
                        }
                        guard let origin = mapViewModel.currentCoordinate else { return }
                        await mapViewModel.calculateRoute(to: item, from: origin)
                    }
                },
                onBack: { showSearch = false }
            )
        }
    }

    // MARK: - Search bar

    private var searchBar: some View {
        Button {
            showSearch = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color.Ryduu.gray2)

                Text("Where are you going?")
                    .font(.system(size: 15))
                    .foregroundColor(Color.Ryduu.gray2)

                Spacer()

                Image(systemName: "mic.fill")
                    .font(.system(size: 15))
                    .foregroundColor(Color.Ryduu.green)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
        }
    }

    // MARK: - Recenter button

    private var recenterButton: some View {
        Button { mapViewModel.recenter() } label: {
            Image(systemName: "location.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color.Ryduu.green)
                .padding(12)
                .background(.regularMaterial, in: Circle())
                .shadow(color: .black.opacity(0.18), radius: 6)
        }
    }
}

// MARK: - Vehicle Bottom Sheet

private struct VehicleBottomSheet: View {
    let destination: MKMapItem?
    let vehicleOptions: [VehicleOption]
    @Binding var selectedVehicleID: String
    let fareEstimates: [String: FareBreakdown]
    let isFetchingFares: Bool
    let isBooking: Bool
    let bookingError: String?
    let onConfirm: () -> Void
    let onCancel: () -> Void

    private var selectedVehicle: VehicleOption? {
        vehicleOptions.first { $0.id == selectedVehicleID }
    }

    private var fare: FareBreakdown? {
        fareEstimates[selectedVehicleID] ?? FareBreakdown.local(for: selectedVehicleID)
    }

    private var confirmTitle: String {
        if isBooking      { return "Booking..." }
        if isFetchingFares { return "Calculating fare..." }
        if let f = fare, f.estimatedFare > 0 { return "Confirm Ride - \(f.formattedFare)" }
        return "Confirm Ride"
    }

    var body: some View {
        VStack(spacing: 0) {
            // Drag handle
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 40, height: 4)
                .padding(.top, 12)
                .padding(.bottom, 16)

            // Header
            HStack {
                Text("Vehicle Selection")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
                Spacer()
                Button(action: onCancel) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.Ryduu.gray1)
                        .padding(8)
                        .background(Color.gray.opacity(0.12), in: Circle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)

            // Vehicle scroll
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(vehicleOptions) { vehicle in
                        VehicleCard(
                            vehicle: vehicle,
                            fare: fareEstimates[vehicle.id],
                            isSelected: selectedVehicleID == vehicle.id
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedVehicleID = vehicle.id
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }

            // Fares Breakdown
            if isFetchingFares {
                HStack {
                    ProgressView()
                        .scaleEffect(0.9)
                    Text("Calculating fares...")
                        .font(.system(size: 13))
                        .foregroundColor(Color.Ryduu.gray2)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            } else if let fare = fare {
                fareCard(fare)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
            }

            // Booking error
            if let error = bookingError {
                Text(error)
                    .font(.system(size: 13))
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
            }

            // Confirm button
            Button(confirmTitle, action: onConfirm)
                .buttonStyle(RyduuPrimaryButtonStyle(background: Color.Ryduu.darkGreen))
                .disabled(isFetchingFares || isBooking)
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
        }
        .background(
            Color.white
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .shadow(color: .black.opacity(0.12), radius: 16, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private func fareCard(_ fare: FareBreakdown) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text("Fares Breakdown")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color.Ryduu.gray2)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 10)

            Divider().padding(.horizontal, 16)

            fareRow("Distance",       fare.formattedDistance)
            fareRow("ETA",            fare.formattedETA)
            fareRow("Total",          fare.formattedFare)

            Spacer().frame(height: 6)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.18), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }

    private func fareRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(Color.Ryduu.gray1)
            Spacer()
            Text(value)
                .font(.system(size: 13))
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 7)
    }
}

private struct VehicleCard: View {
    let vehicle: VehicleOption
    let fare: FareBreakdown?
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Image(vehicle.assetName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 50)
                    .padding(.horizontal, 8)
                    .padding(.top, 6)

                Text(vehicle.name)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.primary)

                Text(fare?.formattedETA ?? vehicle.formattedETA)
                    .font(.system(size: 12))
                    .foregroundColor(Color.Ryduu.gray2)

                if let fare = fare {
                    Text(fare.formattedFare)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.Ryduu.green)
                } else if let price = vehicle.priceRupees {
                    Text("₹\(price)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.Ryduu.green)
                }
            }
            .frame(width: 125, height: 123)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isSelected ? Color.Ryduu.green : Color.gray.opacity(0.2),
                        lineWidth: isSelected ? 2.5 : 1
                    )
            )
            .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Driver Annotation

final class DriverAnnotation: NSObject, MKAnnotation {
    @objc dynamic var coordinate: CLLocationCoordinate2D
    let driverID: String
    let vehicleType: String

    init(driver: NearbyDriverInfo) {
        self.coordinate  = CLLocationCoordinate2D(latitude: driver.lat, longitude: driver.lng)
        self.driverID    = driver.driverId
        self.vehicleType = driver.vehicleType
    }
}

// MARK: - HomeMapView (MKMapView UIViewRepresentable)

struct HomeMapView: UIViewRepresentable {
    @ObservedObject var viewModel: HomeMapViewModel

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate          = context.coordinator
        map.showsUserLocation = true
        map.showsCompass      = false
        map.showsScale        = false
        map.mapType           = .standard
        map.userTrackingMode  = .follow
        map.isRotateEnabled   = true
        map.isPitchEnabled    = false
        return map
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        // User tracking
        if viewModel.isFollowingUser, mapView.userTrackingMode != .follow {
            mapView.setUserTrackingMode(.follow, animated: true)
        }

        // Sync route overlay
        let currentPolylines = mapView.overlays.compactMap { $0 as? MKPolyline }
        if let route = viewModel.route {
            let newPolyline = route.polyline
            if currentPolylines.isEmpty || currentPolylines.first?.pointCount != newPolyline.pointCount {
                mapView.removeOverlays(mapView.overlays)
                mapView.addOverlay(newPolyline, level: .aboveRoads)
                let padding = UIEdgeInsets(top: 80, left: 40, bottom: 320, right: 40)
                mapView.setVisibleMapRect(newPolyline.boundingMapRect,
                                          edgePadding: padding,
                                          animated: true)
            }
        } else if !currentPolylines.isEmpty {
            mapView.removeOverlays(mapView.overlays)
        }

        // Sync driver annotations
        let existingDriverAnnotations = mapView.annotations.compactMap { $0 as? DriverAnnotation }
        let newDriverIDs = Set(viewModel.nearbyDrivers.map { $0.driverId })
        let existingDriverIDs = Set(existingDriverAnnotations.map { $0.driverID })

        let toRemove = existingDriverAnnotations.filter { !newDriverIDs.contains($0.driverID) }
        if !toRemove.isEmpty { mapView.removeAnnotations(toRemove) }

        let toAdd = viewModel.nearbyDrivers
            .filter { !existingDriverIDs.contains($0.driverId) }
            .map { DriverAnnotation(driver: $0) }
        if !toAdd.isEmpty { mapView.addAnnotations(toAdd) }

        // Sync destination annotation
        let destinationAnnotations = mapView.annotations.filter {
            !($0 is MKUserLocation) && !($0 is DriverAnnotation)
        }
        if let item = viewModel.destinationItem {
            let coord = item.placemark.coordinate
            if destinationAnnotations.isEmpty {
                let pin = MKPointAnnotation()
                pin.coordinate = coord
                pin.title = item.name
                mapView.addAnnotation(pin)
            }
        } else if !destinationAnnotations.isEmpty {
            mapView.removeAnnotations(destinationAnnotations)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(viewModel: viewModel) }

    // MARK: Coordinator

    final class Coordinator: NSObject, MKMapViewDelegate {
        private let viewModel: HomeMapViewModel

        init(viewModel: HomeMapViewModel) {
            self.viewModel = viewModel
        }

        func mapView(_ mapView: MKMapView, didChange mode: MKUserTrackingMode, animated: Bool) {
            guard mode == .none else { return }
            Task { @MainActor in self.viewModel.isFollowingUser = false }
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = UIColor(Color.Ryduu.green)
                renderer.lineWidth   = 5
                renderer.lineCap     = .round
                renderer.lineJoin    = .round
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            // Driver vehicle icon
            if let driverAnnotation = annotation as? DriverAnnotation {
                let id = "DriverIcon"
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: id)
                    ?? MKAnnotationView(annotation: annotation, reuseIdentifier: id)
                view.annotation = annotation

                let assetName = VehicleOption.from(apiType: driverAnnotation.vehicleType).assetName
                let vehicleImage = UIImage(named: assetName)

                view.subviews.forEach { $0.removeFromSuperview() }

                if let vehicleImage {
                    let pinW: CGFloat = 44
                    let pinH: CGFloat = 32

                    let pill = UIView(frame: CGRect(x: 0, y: 0, width: pinW, height: pinH))
                    pill.backgroundColor     = .white
                    pill.layer.cornerRadius  = pinH / 2
                    pill.layer.shadowColor   = UIColor.black.cgColor
                    pill.layer.shadowOpacity = 0.2
                    pill.layer.shadowRadius  = 4
                    pill.layer.shadowOffset  = CGSize(width: 0, height: 2)

                    let imgSize: CGFloat = 24
                    let imgView = UIImageView(frame: CGRect(
                        x: (pinW - imgSize) / 2, y: (pinH - imgSize) / 2,
                        width: imgSize, height: imgSize
                    ))
                    imgView.image = vehicleImage
                    imgView.contentMode = .scaleAspectFit

                    pill.addSubview(imgView)
                    view.addSubview(pill)
                    view.frame = CGRect(x: 0, y: 0, width: pinW, height: pinH)
                } else {
                    let size: CGFloat = 22
                    let bubble = UIView(frame: CGRect(x: 0, y: 0, width: size, height: size))
                    bubble.backgroundColor   = UIColor(Color.Ryduu.green)
                    bubble.layer.cornerRadius = size / 2
                    bubble.layer.borderWidth  = 2.5
                    bubble.layer.borderColor  = UIColor.white.cgColor
                    bubble.layer.shadowColor  = UIColor.black.cgColor
                    bubble.layer.shadowOpacity = 0.2
                    bubble.layer.shadowRadius  = 3

                    view.addSubview(bubble)
                    view.frame = CGRect(x: 0, y: 0, width: size, height: size)
                }

                view.centerOffset = .zero
                return view
            }

            // Destination pin
            if annotation is MKPointAnnotation {
                let id = "DestPin"
                let view = mapView.dequeueReusableAnnotationView(withIdentifier: id)
                    ?? MKAnnotationView(annotation: annotation, reuseIdentifier: id)
                view.annotation = annotation

                let size: CGFloat = 20
                let dot = UIView(frame: CGRect(x: 0, y: 0, width: size, height: size))
                dot.backgroundColor = UIColor(Color.Ryduu.orange)
                dot.layer.cornerRadius = size / 2
                dot.layer.borderWidth  = 3
                dot.layer.borderColor  = UIColor.white.cgColor
                dot.layer.shadowColor  = UIColor.black.cgColor
                dot.layer.shadowOpacity = 0.3
                dot.layer.shadowRadius  = 4

                view.subviews.forEach { $0.removeFromSuperview() }
                view.addSubview(dot)
                view.frame = CGRect(x: 0, y: 0, width: size, height: size)
                view.centerOffset = .zero
                return view
            }

            // User location dot
            guard annotation is MKUserLocation else { return nil }
            let id = "UserDot"
            let view = mapView.dequeueReusableAnnotationView(withIdentifier: id)
                ?? MKAnnotationView(annotation: annotation, reuseIdentifier: id)
            view.annotation = annotation

            let size: CGFloat = 22
            let outer = UIView(frame: CGRect(x: 0, y: 0, width: size, height: size))
            outer.backgroundColor = UIColor(Color.Ryduu.green)
            outer.layer.cornerRadius = size / 2
            outer.layer.borderWidth  = 3
            outer.layer.borderColor  = UIColor.white.cgColor
            outer.layer.shadowColor  = UIColor.black.cgColor
            outer.layer.shadowOpacity = 0.3
            outer.layer.shadowRadius  = 4

            let pulse = UIView(frame: CGRect(x: -10, y: -10, width: size + 20, height: size + 20))
            pulse.backgroundColor = UIColor(Color.Ryduu.green).withAlphaComponent(0.2)
            pulse.layer.cornerRadius = (size + 20) / 2

            view.subviews.forEach { $0.removeFromSuperview() }
            view.addSubview(pulse)
            view.addSubview(outer)
            view.frame = CGRect(x: 0, y: 0, width: size + 20, height: size + 20)
            view.centerOffset = .zero
            return view
        }
    }
}

#Preview {
    LocationSearchView().environmentObject(AppRouter())
}
