//
//  MeetingDetailView.swift
//  MeetingInsights
//
//  Detailed view of a single meeting
//

import SwiftUI

struct MeetingDetailView: View {
    let meetingId: Int
    @StateObject private var viewModel = MeetingDetailViewModel()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if viewModel.isLoading {
                    ProgressView("Loading meeting...")
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                } else if let meeting = viewModel.meeting {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(meeting.displayTitle)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text(meeting.formattedDate)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        
                        HStack {
                            StatusBadge(status: meeting.status)
                            if let sentiment = meeting.sentimentLabel {
                                SentimentBadge(label: sentiment, score: meeting.sentimentScore)
                            }
                        }
                    }
                    .padding()
                    
                    Divider()
                    
                    // Summary
                    if let summary = meeting.summary {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Summary")
                                .font(.headline)
                            Text(summary)
                                .font(.body)
                        }
                        .padding()
                    }
                    
                    // Action Items
                    if !meeting.actionItems.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Action Items")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            ForEach(meeting.actionItems) { item in
                                ActionItemRowView(item: item)
                            }
                        }
                        .padding(.vertical)
                    }
                    
                    // Decisions
                    if !meeting.decisions.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Decisions")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            ForEach(meeting.decisions) { decision in
                                DecisionRowView(decision: decision)
                            }
                        }
                        .padding(.vertical)
                    }
                } else if let error = viewModel.error {
                    Text("Error: \(error)")
                        .foregroundColor(.red)
                        .padding()
                }
            }
        }
        .navigationTitle("Meeting Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadMeeting(id: meetingId)
        }
    }
}

struct ActionItemRowView: View {
    let item: ActionItem
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "checkmark.circle")
                .foregroundColor(statusColor)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.description)
                    .font(.body)
                
                HStack {
                    Text(item.status.capitalized)
                        .font(.caption)
                        .foregroundColor(statusColor)
                    
                    if let priority = item.priority {
                        Text("• \(priority.capitalized)")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    if let dueDate = item.dueDate {
                        Text("• Due: \(formatDate(dueDate))")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
        .padding(.horizontal)
    }
    
    private var statusColor: Color {
        switch item.status.lowercased() {
        case "completed":
            return .green
        case "in_progress":
            return .blue
        case "cancelled":
            return .red
        default:
            return .orange
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let date = formatter.date(from: dateString) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateStyle = .medium
            return displayFormatter.string(from: date)
        }
        
        return dateString
    }
}

struct DecisionRowView: View {
    let decision: Decision
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "checkmark.seal.fill")
                .foregroundColor(.blue)
            
            Text(decision.description)
                .font(.body)
            
            Spacer()
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(8)
        .padding(.horizontal)
    }
}

@MainActor
class MeetingDetailViewModel: ObservableObject {
    @Published var meeting: Meeting?
    @Published var isLoading = false
    @Published var error: String?
    
    func loadMeeting(id: Int) async {
        isLoading = true
        error = nil
        
        do {
            meeting = try await APIClient.shared.getMeeting(id: id)
        } catch {
            self.error = error.localizedDescription
            print("Failed to load meeting: \(error)")
        }
        
        isLoading = false
    }
}

