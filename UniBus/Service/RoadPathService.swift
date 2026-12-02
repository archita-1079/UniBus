//
//  RoadPathService.swift
//  UniBus
//
//  Created by Super Charge 1 on 02/12/26.
//

import SwiftUI
import MapKit

actor RoadPathService
{
    static let shared = RoadPathService();
    
    private var cache: [String: [CLLocationCoordinate2D]] = [:];
    
    func path(points: [CLLocationCoordinate2D], cacheKey: String) async -> [CLLocationCoordinate2D]?
    {
        if let cached = self.cache[cacheKey] { return cached; }
        guard 2 <= points.count else { return nil; }
        
        var full: [CLLocationCoordinate2D] = [];
        
        for index in 0..<(points.count - 1)
        {
            if Task.isCancelled { return nil; } // Not returning half-finished path if some error occured
            
            let start = points[index];
            let end = points[index + 1];
            let leg = await self.drive(from: start, to: end) ?? [start, end];
            
            // skipping the duplicate point
            full.append(contentsOf: full.isEmpty ? leg : Array(leg.dropFirst()));
        }
        
        self.cache[cacheKey] = full;
        
        return full;
    }
    
    private static func mapItem(_ coordinate: CLLocationCoordinate2D) -> MKMapItem
    {
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude);
        if #available(iOS 26.0, *)
        {
            return MKMapItem(location: location, address: nil);
        }
        else
        {
            return MKMapItem(placemark: MKPlacemark(coordinate: coordinate));
        }
    }
    
    private func drive(from start: CLLocationCoordinate2D, to end: CLLocationCoordinate2D) async -> [CLLocationCoordinate2D]?
    {
        let request = MKDirections.Request();
        request.source = Self.mapItem(start);
        request.destination = Self.mapItem(end);
        request.transportType = .automobile;
        request.requestsAlternateRoutes = false;
        
        do
        {
            let response = try await MKDirections(request: request).calculate();
            guard let polyline = response.routes.first?.polyline, polyline.pointCount > 1 else { return nil; }
            
            var coordinates = [CLLocationCoordinate2D](repeating: kCLLocationCoordinate2DInvalid, count: polyline.pointCount);
            polyline.getCoordinates(&coordinates, range: NSRange(location: 0, length: polyline.pointCount));
            
            return coordinates;
        }
        catch
        {
            return nil;
        }
    }
}
