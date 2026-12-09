//
//  AuthService.swift
//  UniBus
//
//  Created by Super Charge 1 on 09/12/26.
//

import Foundation
import Supabase

nonisolated extension KeyedDecodingContainer
{
    func decodeOneOrFirst<T: Decodable>(_ type: T.Type, forKey key: Key) -> T?
    {
        if let one = try? self.decode(T.self, forKey: key) { return one; }
        if let many = try? self.decode([T].self, forKey: key) { return many.first; }
        
        return nil;
    }
}

enum AuthError: LocalizedError
{
    case unknownUniversity;
    case invalidCode;
    case invalidCredentials;
    case weakPassword;
    case wrongRole;
    case profileMissing;
    
    case message(String);
    
    var errorDescription: String?
    {
        switch self
        {
        case .unknownUniversity:
            return "That email isn't linked to a university on UniBus.";
        case .invalidCode:
            return "The code isn't right or has expired.";
        case .invalidCredentials:
            return "Incorrect username or password";
        case .weakPassword:
            return "Password must be 8+ characters with letters, numbers, and symbols";
        case .wrongRole:
            return "This account can't sign in here";
        case .profileMissing:
            return "Profile not found";
        case .message(let text):
            return text;
        }
    }
}

/// Result of admin creating a manager
struct CreatedManager: Hashable, Sendable
{
    let loginId: String;
    let temporaryPassword: String;
}

// MARK: - AuthService
@MainActor
protocol AuthService
{
    /// which university does this e-mail belon to
    func university(email: String) async -> University?;
    func requestOTP(email: String) async throws;
    func verifyOTP(email: String, code: String) async throws -> User;
    
    func managerLogin(username: String, password: String) async throws -> User;
    /// current is nil on first login
    func updatePassword(current: String?, new: String) async throws;
    
    /// Returns the signed-in user if a valid session is stored on device
    func restoreSession() async -> User?;
    
    func signOut() async;
    
    /// Admin only: calls the create-manager Edge function
    func createManager(name: String, email: String, username: String) async throws -> CreatedManager;
}

// MARK: - DTOs
nonisolated private struct UserRecord: Decodable, Sendable
{
    let id: User.ID;
    let universityId: University.ID;
    
    let name: String;
    let email: String;
    let role: UserRole;
    let isActive: Bool;
    let createdAt: Date;
    
    let studentProfile: StudentProfile?;
    let managerProfile: ManagerProfile?;
    
    private enum CodingKeys: String, CodingKey
    {
        case id;
        case universityId;
        case name;
        case email;
        case role;
        case isActive;
        case createdAt;
        case studentProfiles;
        case managerProfiles;
    }
    
    init(from decoder: Decoder) throws
    {
        let c = try decoder.container(keyedBy: Self.CodingKeys.self);
        
        self.id = try c.decode(User.ID.self, forKey: .id);
        self.universityId = try c.decode(University.ID.self, forKey: .universityId);
        self.name = try c.decode(String.self, forKey: .name);
        self.email = try c.decode(String.self, forKey: .email);
        self.role = try c.decode(UserRole.self, forKey: .role);
        self.isActive = try c.decode(Bool.self, forKey: .isActive);
        self.createdAt = try c.decode(Date.self, forKey: .createdAt);
        self.studentProfile = c.decodeOneOrFirst(StudentProfile.self, forKey: .studentProfiles);
        self.managerProfile = c.decodeOneOrFirst(ManagerProfile.self, forKey: .managerProfiles);
    }
    
    var user: User?
    {
        let profile: Profile;
        
        switch self.role {
        case .student:
            guard let studentProfiles = self.studentProfile else { return nil; }
            profile = .student(studentProfiles);
            
        case .manager:
            guard let managerProfiles = self.managerProfile else { return nil; }
            profile = .manager(managerProfiles);
        }
        
        return User(
            id: self.id,
            university: self.universityId,
            name: self.name,
            email: self.email,
            profile: profile,
            createdAt: self.createdAt,
            isActive: self.isActive
        );
    }
}

nonisolated private struct CreateManagerRequest: Encodable, Sendable
{
    let name: String;
    let email: String;
    let loginId: String;
    
    private enum CodingKeys: String, CodingKey
    {
        case name;
        case email;
        case loginId = "login_id";
    }
}

nonisolated private struct CreateManagerResponse: Decodable, Sendable
{
    let loginId: String;
    let temporaryPassword: String;
    
    private enum CodingKeys: String, CodingKey
    {
        case loginId = "login_id";
        case temporaryPassword = "temporary_password";
    }
}

nonisolated private struct FunctionErrorBody: Decodable, Sendable
{
    let error: String?;
}

// MARK: - Supabase implementation
@MainActor
final class SupabaseAuthService: AuthService
{
    private let client: SupabaseClient;
    private let session: SessionContext;
    
    init(client: SupabaseClient, session: SessionContext)
    {
        self.client = client;
        self.session = session;
    }
    
    /// Helper
    private func loadCurrentUser() async throws -> User
    {
        let uid = try await self.session.userId();
        let record: UserRecord = try await self.client
            .from("profiles")
            .select("*, student_profiles(*), manager_profiles(*)")
            .eq("id", value: uid)
            .single()
            .execute()
            .value;
        
        guard record.isActive else
        {
            await self.signOut();
            throw AuthError.message("Account Disabled");
        }
        
        guard let user = record.user else { throw AuthError.profileMissing; }
        return user;
    }
    
    /// Student: (e-mail + OTP)
    
    func university(email: String) async -> University?
    {
        guard Validator.isValidEmail(email) else { return nil; }
        let rows: [University]? = try? await client
            .rpc("university_for_email", params: ["p_email": email])
            .execute()
            .value;
        
        return rows?.first;
    }
    
    func requestOTP(email: String) async throws
    {
        guard await nil != self.university(email: email) else { throw AuthError.unknownUniversity; }
        
        do
        {
            try await self.client.auth.signInWithOTP(email: email, shouldCreateUser: true);
        } catch {
            let text = error.localizedDescription;
            if text.localizedCaseInsensitiveContains("database error") { throw AuthError.unknownUniversity; }
            throw AuthError.message(text);
        }
    }
    
    func verifyOTP(email: String, code: String) async throws -> User
    {
        do
        {
            try await self.client.auth.verifyOTP(email: email, token: code, type: .email)
        } catch {
            throw AuthError.invalidCode;
        }
        
        let user = try await self.loadCurrentUser();
        guard .student == user.role else
        {
            await self.signOut();
            throw AuthError.wrongRole;
        }
        
        return user;
    }
    
    /// Manager: (username + password)
    
    func managerLogin(username: String, password: String) async throws -> User
    {
        let identifier = username.trimmingCharacters(in: .whitespacesAndNewlines);
        var email = identifier;
        if !Validator.isValidEmail(identifier)
        {
            let resolved: String? = try? await self.client
                .rpc("manager_login_email", params: ["p_login_id": identifier])
                .execute()
                .value;
            
            guard let resolved else { throw AuthError.invalidCredentials; }
            email = resolved;
        }
        
        do
        {
            try await self.client.auth.signIn(email: email, password: password);
        } catch {
            throw AuthError.invalidCredentials;
        }
        
        let user = try await self.loadCurrentUser();
        guard .manager == user.role else
        {
            await self.signOut();
            throw AuthError.invalidCredentials;
        }
        
        return user;
    }
    
    func updatePassword(current: String?, new: String) async throws
    {
        guard Validator.isValidPassword(new) else { throw AuthError.weakPassword; }
        let authSession = try await self.client.auth.session;
        
        if let current, !current.isEmpty, let email = authSession.user.email
        {
            do
            {
                try await self.client.auth.signIn(email: email, password: current);
            } catch {
                throw AuthError.invalidCredentials;
            }
        }
        
        do
        {
            try await self.client.auth.update(user: UserAttributes(password: new));
            try await client.rpc("complete_password_change").execute();
        } catch {
            throw AuthError.message(error.localizedDescription);
        }
    }
    
    /// Session
    func signOut() async
    {
        try? await self.client.auth.signOut();
        self.session.reset()
    }
    
    func restoreSession() async -> User? {
        guard nil != (try? await self.client.auth.session) else { return nil; }
        return try? await self.loadCurrentUser();
    }
    
    /// Admin
    func createManager(name: String, email: String, username: String) async throws -> CreatedManager
    {
        do
        {
            let res: CreateManagerResponse = try await self.client.functions.invoke(
                "create_manager",
                options: FunctionInvokeOptions(
                    body: CreateManagerRequest(
                        name: name,
                        email: email,
                        loginId: username
                    )
                )
            );
            return CreatedManager(loginId: res.loginId, temporaryPassword: res.temporaryPassword);
        } catch let FunctionsError.httpError(_, data) {
            let body = try? JSONDecoder().decode(FunctionErrorBody.self, from: data);
            throw AuthError.message(body?.error ?? "Couldn't create the manager.");
        } catch {
            throw AuthError.message(error.localizedDescription);
        }
    }
}
