import SwiftUI
import MapKit

struct LocationSearchView: View {
    @EnvironmentObject var router: AppRouter
    @StateObject private var mapViewModel = HomeMapViewModel()
    @State private var searchText: String = ""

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
                .animation(.easeInOut(duration: 0.2), value: mapViewModel.isFollowingUser)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .onAppear { mapViewModel.onAppear() }
    }

    // MARK: - Sub-views

    private var searchBar: some View {
        Button {
            router.navigate(to: .driverFound)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.Ryduu.gray2)

                Text(searchText.isEmpty ? "Where are you going?" : searchText)
                    .font(.system(size: 15))
                    .foregroundStyle(searchText.isEmpty ? Color.Ryduu.gray2 : Color.primary)

                Spacer()

                Image(systemName: "mic.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(Color.Ryduu.green)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
        }
    }

    private var recenterButton: some View {
        Button { mapViewModel.recenter() } label: {
            Image(systemName: "location.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color.Ryduu.green)
                .padding(12)
                .background(.regularMaterial, in: Circle())
                .shadow(color: .black.opacity(0.18), radius: 6)
        }
    }
}

// MARK: - HomeMapView (MKMapView UIViewRepresentable)

struct HomeMapView: UIViewRepresentable {
    @ObservedObject var viewModel: HomeMapViewModel

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate              = context.coordinator
        map.showsUserLocation     = true
        map.showsCompass          = false
        map.showsScale            = false
        map.mapType               = .standard
        map.userTrackingMode      = .follow
        map.isRotateEnabled       = true
        map.isPitchEnabled        = false
        return map
    }

    func updateUIView(_ mapView: MKMapView, context: Context) {
        if viewModel.isFollowingUser, mapView.userTrackingMode != .follow {
            mapView.setUserTrackingMode(.follow, animated: true)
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

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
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
            outer.insertSubview(pulse, at: 0)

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
