#if os(iOS)
import SwiftUI
import MapKit
import CaseEngine

/// The phone's map: a real, explorable map (pinch, pan, double tap, rotate, scale) with the places
/// of the case as pins, a route drawn when a track is open, and "me" as a blue dot. Places the
/// player has not come across yet stay off the map (`Investigation.knownPlaces`).
/// Built on MapKit (the system map), dark, without the real city's shops and points of interest.
struct CaseMap: View {
    struct Marker: Identifiable {
        let id: String
        let name: String
        let kind: Place.Kind
        let coordinate: CLLocationCoordinate2D
        /// Numbered stop on an open route.
        let step: Int?
        /// Where the case happened: the red pin.
        var isScene = false
    }

    let markers: [Marker]
    /// The route of an open track, in time order.
    let route: [CLLocationCoordinate2D]
    /// The phone's last known position.
    let me: CLLocationCoordinate2D?
    @State private var position: MapCameraPosition

    init(markers: [Marker], route: [CLLocationCoordinate2D] = [], me: CLLocationCoordinate2D? = nil) {
        self.markers = markers
        self.route = route
        self.me = me
        _position = State(initialValue: Self.framing(markers.map(\.coordinate) + route))
    }

    /// Every pin in view, with room above them: a pin stands on its place, and the labels are at the top.
    private static func framing(_ points: [CLLocationCoordinate2D]) -> MapCameraPosition {
        guard let south = points.map(\.latitude).min(), let north = points.map(\.latitude).max(),
              let west = points.map(\.longitude).min(), let east = points.map(\.longitude).max() else { return .automatic }
        let height = max(north - south, 0.012), width = max(east - west, 0.012)
        return .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: (north + south) / 2 + height * 0.3, longitude: (west + east) / 2),
            span: MKCoordinateSpan(latitudeDelta: height * 2, longitudeDelta: width * 1.35)))
    }

    var body: some View {
        Map(position: $position, interactionModes: .all) {
            if route.count > 1 {
                MapPolyline(coordinates: route)
                    .stroke(Theme.Colors.info, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round, dash: [9, 7]))
            }
            ForEach(markers) { marker in
                Annotation(marker.name, coordinate: marker.coordinate, anchor: .bottom) {
                    PlacePin(kind: marker.kind, step: marker.step, isScene: marker.isScene)
                        .accessibilityElement()
                        .accessibilityLabel(Text(marker.isScene ? L10n.f("map.scene", marker.name) : marker.name))
                        .accessibilityIdentifier("map.pin.\(marker.id)")
                }
            }
            if let me {
                Annotation(L10n.t("location.me"), coordinate: me, anchor: .center) {
                    MeDot().accessibilityIdentifier("map.me")
                }
            }
        }
        .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll, showsTraffic: false))
        .mapControls {
            MapCompass()
            MapScaleView()
        }
        .accessibilityIdentifier("location.map")
    }

    /// Markers for the given places (those with coordinates), numbered along a route if given.
    /// The place of the case is always there, in red, even before the player has come across it: it is
    /// in the briefing.
    static func markers(for places: [Place], route: [TrackPoint] = [], scene: DossierInfo? = nil) -> [Marker] {
        var markers: [Marker] = places.compactMap { place in
            guard let lat = place.latitude, let lon = place.longitude else { return nil }
            let step = route.firstIndex { $0.place == place.id }.map { $0 + 1 }
            return Marker(id: place.id, name: place.name, kind: place.kind,
                          coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon), step: step,
                          isScene: scene.map { place.isScene(of: $0) } ?? false)
        }
        if let scene, let lat = scene.latitude, let lon = scene.longitude, !markers.contains(where: \.isScene) {
            markers.append(Marker(id: "scene", name: scene.place, kind: .street,
                                  coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon), step: nil, isScene: true))
        }
        return markers
    }

    static func coordinate(of placeID: String, in places: [Place]) -> CLLocationCoordinate2D? {
        guard let place = places.first(where: { $0.id == placeID }), let lat = place.latitude, let lon = place.longitude else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }
}

extension Place {
    /// This place is where the case happened (same point as the case file's).
    func isScene(of info: DossierInfo) -> Bool {
        guard let latitude, let longitude, let lat = info.latitude, let lon = info.longitude else { return false }
        return abs(latitude - lat) < 0.00005 && abs(longitude - lon) < 0.00005
    }
}

/// A map pin: a white disc with the kind of place, a blue one with the stop number on a route; the
/// place of the case is larger and the only red one.
struct PlacePin: View {
    let kind: Place.Kind
    var step: Int? = nil
    var isScene = false

    private var tint: Color { isScene ? Trace.Colors.red : step == nil ? Theme.Colors.bgBase : Theme.Colors.info }
    private var ink: Color { isScene ? .white : Theme.Colors.textPrimary }
    private var size: CGFloat { isScene ? 40 : 32 }

    var body: some View {
        VStack(spacing: -3) {
            ZStack {
                Circle().fill(tint)
                Circle().strokeBorder(Theme.Colors.textPrimary, lineWidth: 2)
                if let step {
                    Text("\(step)").font(Theme.font(Theme.FontName.monoBold, 13)).foregroundStyle(ink)
                } else {
                    Image(systemName: isScene ? "exclamationmark" : Self.symbol(kind)).font(.system(size: isScene ? 17 : 13, weight: .bold)).foregroundStyle(ink)
                }
            }
            .frame(width: size, height: size)
            Image(systemName: "arrowtriangle.down.fill")
                .font(.system(size: 10))
                .foregroundStyle(isScene || step != nil ? tint : Theme.Colors.textPrimary)
        }
        .shadow(color: .black.opacity(0.45), radius: 4, y: 2)
    }

    static func symbol(_ kind: Place.Kind) -> String {
        switch kind {
        case .home: "house.fill"
        case .bar: "wineglass.fill"
        case .work: "briefcase.fill"
        case .parking: "parkingsign"
        case .street: "signpost.right.fill"
        case .district: "building.2.fill"
        case .road: "road.lanes"
        case .industrial: "shippingbox.fill"
        case .park: "tree.fill"
        case .station: "tram.fill"
        case .shop: "storefront.fill"
        }
    }
}

/// "Me": a blue dot with a soft halo, like any phone's map.
struct MeDot: View {
    var body: some View {
        ZStack {
            Circle().fill(Theme.Colors.info.opacity(0.22)).frame(width: 44, height: 44)
            Circle().fill(Theme.Colors.textPrimary).frame(width: 20, height: 20)
            Circle().fill(Theme.Colors.info).frame(width: 14, height: 14)
        }
        .accessibilityLabel(Text(L10n.t("location.me")))
    }
}
#endif
