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
                            selectedVehicleID: $selectedVehicleID,
                            fareEstimates: mapViewModel.fareEstimates,
                            isFetchingFares: mapViewModel.isFetchingFares,
                            onConfirm: {
                                router.navigate(to: .driverFound)
                            },
                            onCancel: {
                                mapViewModel.clearRoute()
                                selectedVehicleID = "bike"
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
    @Binding var selectedVehicleID: String
    let fareEstimates: [String: FareBreakdown]
    let isFetchingFares: Bool
    let onConfirm: () -> Void
    let onCancel: () -> Void

    private let vehicles = VehicleOption.all

    private var selectedVehicle: VehicleOption? {
        vehicles.first { $0.id == selectedVehicleID }
    }

    private var fare: FareBreakdown? {
        fareEstimates[selectedVehicleID] ?? FareBreakdown.local(for: selectedVehicleID)
    }

    private var confirmTitle: String {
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
                    ForEach(vehicles) { vehicle in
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

            // Confirm button
            Button(confirmTitle, action: onConfirm)
                .buttonStyle(RyduuPrimaryButtonStyle(background: Color.Ryduu.darkGreen))
                .disabled(isFetchingFares)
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

        // Sync destination annotation
        let destinationAnnotations = mapView.annotations.filter { !($0 is MKUserLocation) }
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
