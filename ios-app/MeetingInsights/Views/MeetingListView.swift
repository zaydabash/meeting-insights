//
//  MeetingListView.swift
//  MeetingInsights
//
//  List of meetings view
//

import SwiftUI

struct MeetingListView: View {
    @StateObject private var viewModel = MeetingListViewModel()
    @Binding var isAuthenticated: Bool
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading && viewModel.meetings.isEmpty {
                    ProgressView("Loading meetings...")
                } else if viewModel.meetings.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "mic.slash")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No meetings yet")
                            .font(.headline)
                            .foregroundColor(.gray)
                        Text("Record your first meeting to get started")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                } else {
                    List(viewModel.meetings) { meeting in
                        NavigationLink(destination: MeetingDetailView(meetingId: meeting.id)) {
                            MeetingRowView(meeting: meeting)
                        }
                    }
                    .refreshable {
                        await viewModel.loadMeetings()
                    }
                }
            }
            .navigationTitle("Meetings")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Logout") {
                        APIClient.shared.logout()
                        isAuthenticated = false
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink(destination: RecordMeetingView()) {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .task {
                await viewModel.loadMeetings()
            }
        }
    }
}

struct MeetingRowView: View {
    let meeting: Meeting
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(meeting.displayTitle)
                    .font(.headline)
                Spacer()
                StatusBadge(status: meeting.status)
            }
            
            Text(meeting.formattedDate)
                .font(.caption)
                .foregroundColor(.gray)
            
            if let summary = meeting.summary {
                Text(summary)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            if let sentiment = meeting.sentimentLabel {
                HStack {
                    SentimentBadge(label: sentiment, score: meeting.sentimentScore)
                    if !meeting.actionItems.isEmpty {
                        Text("\(meeting.actionItems.count) action items")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct StatusBadge: View {
    let status: String
    
    var body: some View {
        Text(status.capitalized)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor.opacity(0.2))
            .foregroundColor(statusColor)
            .cornerRadius(8)
    }
    
    private var statusColor: Color {
        switch status.lowercased() {
        case "completed":
            return .green
        case "processing":
            return .blue
        case "failed":
            return .red
        default:
            return .orange
        }
    }
}

struct SentimentBadge: View {
    let label: String
    let score: Double?
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: sentimentIcon)
            Text(label.capitalized)
            if let score = score {
                Text(String(format: "%.1f", score))
                    .font(.caption2)
            }
        }
        .font(.caption)
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(sentimentColor.opacity(0.2))
        .foregroundColor(sentimentColor)
        .cornerRadius(6)
    }
    
    private var sentimentIcon: String {
        switch label.lowercased() {
        case "positive":
            return "arrow.up.circle.fill"
        case "negative":
            return "arrow.down.circle.fill"
        default:
            return "minus.circle.fill"
        }
    }
    
    private var sentimentColor: Color {
        switch label.lowercased() {
        case "positive":
            return .green
        case "negative":
            return .red
        default:
            return .gray
        }
    }
}

@MainActor
class MeetingListViewModel: ObservableObject {
    @Published var meetings: [Meeting] = []
    @Published var isLoading = false
    @Published var error: String?
    
    func loadMeetings() async {
        isLoading = true
        error = nil
        
        do {
            let response = try await APIClient.shared.getMeetings()
            meetings = response.meetings
        } catch {
            self.error = error.localizedDescription
            print("Failed to load meetings: \(error)")
        }
        
        isLoading = false
    }
}

