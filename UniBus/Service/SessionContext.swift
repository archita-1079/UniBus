//
//  SessionContext.swift
//  UniBus
//
//  Created by Super Charge 1 on 09/12/26.
//

import Foundation
import Supabase

nonisolated private struct UniversityIdRow: Decodable, Sendable
{
    let universityId: University.ID;
}

/// To get the signed in client and which university they belong to
@MainActor
final class SessionContext
{
    private let client: SupabaseClient;
    private var cachedUniversity: University.ID? = nil;
    
    init(client: SupabaseClient)
    {
        self.client = client;
    }
    
    func userId() async throws -> UUID
    {
        return try await self.client.auth.session.user.id;
    }
    
    func universityID() async throws -> University.ID
    {
        if let cached = self.cachedUniversity { return cached; }
        
        let uid = try await self.userId();
        let row: UniversityIdRow = try await self.client
            .from("profiles")
            .select("university_id")
            .eq("id", value: uid)
            .single()
            .execute()
            .value;
        self.cachedUniversity = row.universityId;
        return row.universityId;
    }
    
    func reset()
    {
        self.cachedUniversity = nil;
    }
}
