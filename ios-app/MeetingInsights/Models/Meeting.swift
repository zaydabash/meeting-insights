//
//  Meeting.swift
//  MeetingInsights
//
//  Meeting model matching backend schema
//

import Foundation

struct Meeting: Codable, Identifiable {
    let id: Int
    let orgId: Int
    let ownerUserId: Int
    let title: String?
    let summary: String?
    let sentimentLabel: String?
    let sentimentScore: Double?
    let status: String
    let createdAt: String
    let processedAt: String?
    let actionItems: [ActionItem]
    let decisions: [Decision]
    
    enum CodingKeys: String, CodingKey {
        case id
        case orgId = "org_id"
        case ownerUserId = "owner_user_id"
        case title
        case summary
        case sentimentLabel = "sentiment_label"
        case sentimentScore = "sentiment_score"
        case status
        case createdAt = "created_at"
        case processedAt = "processed_at"
        case actionItems = "action_items"
        case decisions
    }
    
    var displayTitle: String {
        title ?? "Meeting \(formatDate(createdAt))"
    }
    
    var formattedDate: String {
        formatDate(createdAt)
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let date = formatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateStyle = .medium
            displayFormatter.timeStyle = .short
            return displayFormatter.string(from: date)
        }
        
        return dateString
    }
}

struct ActionItem: Codable, Identifiable {
    let id: Int
    let meetingId: Int
    let description: String
    let assigneeUserId: Int?
    let status: String
    let dueDate: String?
    let priority: String?
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case meetingId = "meeting_id"
        case description
        case assigneeUserId = "assignee_user_id"
        case status
        case dueDate = "due_date"
        case priority
        case createdAt = "created_at"
    }
}

struct Decision: Codable, Identifiable {
    let id: Int
    let meetingId: Int
    let description: String
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case meetingId = "meeting_id"
        case description
        case createdAt = "created_at"
    }
}

struct MeetingListResponse: Codable {
    let meetings: [Meeting]
    let total: Int
    let page: Int
    let pageSize: Int
    
    enum CodingKeys: String, CodingKey {
        case meetings
        case total
        case page
        case pageSize = "page_size"
    }
}

struct MeetingCreateRequest: Codable {
    let title: String?
    let transcriptText: String?
    
    enum CodingKeys: String, CodingKey {
        case title
        case transcriptText = "transcript_text"
    }
}

