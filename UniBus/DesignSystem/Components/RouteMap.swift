//
//  RouteMap.swift
//  UniBus
//
//  Created by Super Charge 1 on 02/12/26.
//

import SwiftUI
import MapKit

struct StopMarker: View
{
    enum Role
    {
        case start;
        case middle;
        case end;
    }
    let role: Role;
            
    var body: some View
    {
        switch self.role {
        case .start:
            ZStack
            {
                Circle()
                    .fill(AppColor.primary)
                    .frame(width: 28, height: 28);
                Circle()
                    .fill(AppColor.surface)
                    .frame(width: 15, height: 15);
            }
        case .middle:
            ZStack
            {
                Circle()
                    .fill(AppColor.primary)
                    .frame(width: 18, height: 18);
                Circle()
                    .fill(AppColor.surface)
                    .frame(width: 9, height: 9);
            }
        case .end:
            ZStack
            {
                Circle()
                    .fill(AppColor.surface)
                    .frame(width: 30, height: 30)
                    .shadow(color: .black.opacity(0.12), radius: 4, y: 1);
                Circle()
                    .fill(AppColor.primary)
                    .frame(width: 21, height: 21);
            }
        }
    }
}

struct Marker: Identifiable
{
    let id: Int;
    let coordinate: CLLocationCoordinate2D;
    let role: StopMarker.Role;
}

struct RouteMap: View
{
    private let route: Route;
    private let stops: [Stop];
    private let height: CGFloat;
    private let isInteractive: Bool;
    private let markers: [Marker];
//    private var line: [CLLocationCoordinate2D] { self.lineCoordinates }
    
    var snapToRoad: Bool = true;
    
    @State
    private var position: MapCameraPosition;
    @State
    private var roadPath: [CLLocationCoordinate2D]? = nil;
    @State
    private var roadLookupFinished = false;
    
    static func storedLine(route: Route, stops: [Stop]) -> [CLLocationCoordinate2D]
    {
        if let polyline = route.polyline, 2 <= polyline.count
        {
            return polyline.map { $0.coordinate; }
        }
        
        return self.stopCoordinates(route: route, stops: stops);
    }
    
    private var lineCoordinates: [CLLocationCoordinate2D]
    {
        guard self.snapToRoad else
        {
            return Self.storedLine(route: self.route, stops: self.stops);
        }
        
        if let roadPath = self.roadPath { return roadPath; }
        
        // lookup failed
        return self.roadLookupFinished ? Self.stopCoordinates(route: self.route, stops: self.stops) : [];
    }
    
    static func stopCoordinates(route: Route, stops: [Stop]) -> [CLLocationCoordinate2D]
    {
        let byId = Dictionary(
            stops.map { ($0.id, $0) },
            uniquingKeysWith: { first, _ in first }
        );
        
        return route
            .stops
            .sorted { $0.sequence <  $1.sequence }
            .compactMap { byId[$0.stopId]?.location?.coordinate } // stops without location will skipped
    }
    
    
    static func fittingRect(coordinates: [CLLocationCoordinate2D]) -> MKMapRect
    {
        guard !coordinates.isEmpty else { return .world }
        
        var rect = MKMapRect.null;
        for coordinate in coordinates
        {
            let point = MKMapPoint(coordinate);
            rect = rect.union(
                MKMapRect(
                    origin: point,
                    size: MKMapSize(width: 0, height: 0)
                )
            )
        }
        
        let padX = max(rect.width * 0.06, 800);
        let padY = max(rect.height * 0.08, 800);
        
        return rect.insetBy(dx: -padX, dy: -padY);
    }
    
    static func markers(route: Route, stops: [Stop]) -> [Marker]
    {
        let points = Self.stopCoordinates(route: route, stops: stops);
        
        return points
            .enumerated()
            .map { (index, coordinate) -> Marker in
                let role: StopMarker.Role = (0 == index) ? .start : (points.count - 1 == index) ? .end : .middle;
                return Marker(id: index, coordinate: coordinate, role: role);
            }
    }
    
    init(route: Route, stops: [Stop], height: CGFloat = 220, isInteractive: Bool = false)
    {
        self.route = route;
        self.stops = stops;
        self.height = height;
        self.isInteractive = isInteractive;
        
        let points = Self.stopCoordinates(route: route, stops: stops);
        _position = State(initialValue: .rect(Self.fittingRect(coordinates: points)));
        
        self.markers = Self.markers(route: route, stops: stops);
    }
    
    private func loadRoadPath() async
    {
        guard snapToRoad else { return; }
        
        self.roadPath = nil;
        self.roadLookupFinished = false;
        
        let points = Self.stopCoordinates(route: self.route, stops: self.stops);
        let result = await RoadPathService.shared.path(points: points, cacheKey: self.route.id.description);
        
        if Task.isCancelled { return }
        self.roadPath = result;
        self.roadLookupFinished = true;
        
        if let result
        {
            withAnimation(.easeInOut(duration: 0.35))
            {
                self.position = .rect(Self.fittingRect(coordinates: result));
            }
        }
    }
    
    
    var body: some View
    {
        let line = self.lineCoordinates;
        
        VStack
        {
            Map(position: self.$position, interactionModes: self.isInteractive ? .all : [])
            {
                if 2 <= line.count
                {
                    MapPolyline(coordinates: line)
                        .stroke(
                            AppColor.primary,
                            style: StrokeStyle(
                                lineWidth: 2,
                                lineCap: .round,
                                lineJoin: .round
                            )
                        )
                }
                
                ForEach(self.markers)
                { marker in
                    Annotation("", coordinate: marker.coordinate, anchor: .center)
                    {
                        StopMarker(role: marker.role);
                    }
                }
            }

            .mapStyle(
                .standard(
                    elevation: .flat,
                    emphasis: .muted,
                    pointsOfInterest: .excludingAll,
                    showsTraffic: false
                )
            )
            .mapControlVisibility(.hidden)
            .saturation(0.25)
            .overlay
            {
                AppColor.primary
                    .opacity(0.16)
                    .allowsHitTesting(false)
            }
            .frame(height: self.height)
            .clipShape(
                RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
            )
            .task(id: self.route.id)
            {
                await self.loadRoadPath();
            }
        }
    }
}

#Preview
{
    RouteMap(route: MockData.route("R2"), stops: MockData.stops, isInteractive: true);
}
