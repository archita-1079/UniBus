//
//  Alert.swift
//  UniBus
//
//  Created by Super Charge 1 on 09/12/26.
//

import Foundation

// MARK: - Alerts
nonisolated enum AlertKind: String, Codable, Hashable, Sendable
{
    case danger;
    case primary;
    case warning;
    case success;
}

nonisolated struct Alert: Identifiable, Codable, Hashable, Sendable
{
    typealias ID = EntityID<Alert>;
    
    let id: ID;
    
    var kind: AlertKind;
    var title: String;
    var message: String;
    var createdAt: Date;
    var isUnread: Bool;
    
    var date: Date { self.createdAt; }
}
