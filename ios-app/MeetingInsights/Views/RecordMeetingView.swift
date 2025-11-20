//
//  RecordMeetingView.swift
//  MeetingInsights
//
//  View for recording or uploading meeting audio
//

import SwiftUI

struct RecordMeetingView: View {
    @StateObject private var audioRecorder = AudioRecorder()
    @StateObject private var viewModel = RecordMeetingViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 32) {
            Text("Record Meeting")
                .font(.title)
                .fontWeight(.bold)
                .padding(.top)
            
            // Recording controls
            VStack(spacing: 24) {
                if audioRecorder.isRecording {
                    VStack(spacing: 16) {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.red)
                        
                        Text(formatDuration(audioRecorder.recordingDuration))
                            .font(.system(size: 48, weight: .bold, design: .monospaced))
                            .foregroundColor(.primary)
                    }
                    .padding()
                } else {
                    Image(systemName: "mic.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.gray)
                }
                
                HStack(spacing: 24) {
                    if audioRecorder.isRecording {
                        Button(action: {
                            audioRecorder.stopRecording()
                        }) {
                            VStack {
                                Image(systemName: "stop.circle.fill")
                                    .font(.system(size: 50))
                                Text("Stop")
                                    .font(.caption)
                            }
                            .foregroundColor(.red)
                        }
                    } else {
                        Button(action: {
                            audioRecorder.startRecording()
                        }) {
                            VStack {
                                Image(systemName: "record.circle.fill")
                                    .font(.system(size: 50))
                                Text("Record")
                                    .font(.caption)
                            }
                            .foregroundColor(.red)
                        }
                    }
                }
            }
            
            // Upload section
            if let recordingURL = audioRecorder.recordingURL, !audioRecorder.isRecording {
                VStack(spacing: 16) {
                    Text("Ready to upload")
                        .font(.headline)
                    
                    TextField("Meeting title (optional)", text: $viewModel.title)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.horizontal)
                    
                    if viewModel.isUploading {
                        ProgressView("Uploading and processing...")
                            .padding()
                    } else {
                        Button(action: {
                            Task {
                                await viewModel.uploadRecording(
                                    audioData: audioRecorder.getRecordingData(),
                                    fileName: audioRecorder.getFileName() ?? "recording.m4a"
                                )
                                if viewModel.uploadSuccess {
                                    dismiss()
                                }
                            }
                        }) {
                            Text("Save & Analyze")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal)
                    }
                    
                    if let error = viewModel.error {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                            .padding(.horizontal)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .navigationTitle("New Meeting")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

@MainActor
class RecordMeetingViewModel: ObservableObject {
    @Published var title = ""
    @Published var isUploading = false
    @Published var uploadSuccess = false
    @Published var error: String?
    
    func uploadRecording(audioData: Data?, fileName: String) async {
        guard let audioData = audioData else {
            error = "No recording data available"
            return
        }
        
        isUploading = true
        error = nil
        uploadSuccess = false
        
        print("Starting upload: \(fileName), size: \(audioData.count) bytes")
        
        do {
            let meeting = try await APIClient.shared.createMeeting(
                audioData: audioData,
                fileName: fileName,
                transcriptText: nil,
                title: title.isEmpty ? nil : title
            )
            
            print("Upload successful: Meeting ID \(meeting.id)")
            uploadSuccess = true
        } catch {
            print("Upload failed: \(error)")
            self.error = error.localizedDescription
        }
        
        isUploading = false
    }
}

