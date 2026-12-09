//
//  RouteMap.swift
//  UniBus
//
//  Created by Super Charge 1 on 02/12/26.
//

import MapKit
import SwiftUI

struct StopMarker: View {
    enum Role {
        case start
        case middle
        case end
    }
    let role: Role

    var isSelected: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(role == .middle ? AppColor.surface : AppColor.primary)
                .frame(
                    width: role == .middle ? 15 : 30,
                    height: role == .middle ? 15 : 30
                );

            if .middle != self.role
            {
                Image(systemName: .start == role ? "location.fill" : "mappin")
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.surface);
            }
            else
            {
                Circle()
                    .fill(AppColor.primary)
                    .frame(width: 7, height: 7);
            }
        }
        .overlay
        {
            Circle()
                .stroke(AppColor.primary, lineWidth: self.isSelected ? 3 : 0)
                .padding(-Spacing.xs);
        }
        .shadow(color: .black.opacity(0.2), radius: 3, y: 2)
        .scaleEffect(self.isSelected ? 1.15 : 1)
        .animation(.spring(response: 0.3), value: self.isSelected);
    }
}

struct Marker: Identifiable {
    let id: Int;
    
    let name: String;
    let coordinate: CLLocationCoordinate2D;
    let role: StopMarker.Role;
}

struct RouteMap: View {
    @State
    private var selectedMarker: Int?;
    @State
    private var roadCoordinates: [CLLocationCoordinate2D] = [];
    
    let route: Route;
    
    var height: CGFloat = 220;
    var isInteractive: Bool = false;
    var snapToRoad = true;
    
    private var markers: [Marker]
    {
        let stops = MockData.stopById;
        let points = self.route
            .stops
            .sorted { $0.sequence < $1.sequence; }
            .compactMap { stops[$0.stopId]; }
            .compactMap
            { stop -> (String, CLLocationCoordinate2D)? in
                guard let coordinate = stop.location?.coordinate else { return nil; }
                return (stop.name, coordinate);
            }
        
        return points.enumerated().map
        { index, point in
            Marker(
                id: index,
                name: point.0,
                coordinate: point.1,
                role: 0 == index ? .start : points.count - 1 == index ? .end : .middle
            );
        }
    }
    
    var body: some View
    {
        Map(interactionModes: self.isInteractive ? .all : [])
        {
            if (1 < self.roadCoordinates.count)
            {
                MapPolyline(coordinates: self.roadCoordinates)
                    .stroke(AppColor.primary, lineWidth: 2);
            }
            
            ForEach(self.markers)
            { marker in
                Annotation("", coordinate: marker.coordinate, anchor: .bottom)
                {
                    Button
                    {
                        self.selectedMarker = marker.id == selectedMarker ? nil : marker.id;
                    } label: {
                        let isSelected: Bool = (marker.id == self.selectedMarker)

                        VStack(spacing: Spacing.sm) {
                            if isSelected {
                                InfoBubble(title: marker.name, subtitle: subtitleText(for: marker.role))
                            }

                            StopMarker(role: marker.role, isSelected: isSelected)
                        }
                    }
                }
            }
        }
        .mapControlVisibility(.hidden)
        .frame(height: height)
        .clipShape(
            RoundedRectangle(cornerRadius: Radius.lg)
        )
        .task
        {
            guard self.snapToRoad, 1 < self.markers.count else
            {
                self.roadCoordinates = [];
                return;
            }
            
            self.roadCoordinates = await RoadPathService.shared.path(
                points: markers.map(\.coordinate),
                cacheKey: String(describing: route.id)
            ) ?? [];
        }
    }

    private func subtitleText(for role: StopMarker.Role) -> String {
        switch role {
        case .start: return "START"
        case .end: return "DESTINATION"
        case .middle: return "STOP"
        }
    }

    private struct InfoBubble: View {
        let title: String
        let subtitle: String

        var body: some View {
            VStack(spacing: Spacing.xs) {
                Text(title)
                    .font(AppFont.captionStrong)

                Text(subtitle)
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.primary)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(AppColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: Radius.sm))
            .shadow(radius: 2)
        }
    }
}

#Preview {
    RouteMap(route: MockData.route("R2"), isInteractive: true)
}

