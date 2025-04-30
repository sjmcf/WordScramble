//
//  RankView.swift
//  WordScramble
//
//  Created by Sam Mcfarland on 5/7/25.
//
import SwiftUI


struct RankView: View {
    @State private var friendsViewShown = false
    @State private var sortedScores: [String: Int] = ["Sam": 1000, "Brooke": 2]
    
    var body: some View {
        NavigationStack {
            List {
                Section("Top Scores") {
                    if sortedScores.isEmpty {
                        Text("You haven't added any friends yet!")
                        Button("Add Friends") {
                            friendsViewShown.toggle()
                        }
                    }
                    ForEach(sortedScores.sorted(by: { $0.value > $1.value }), id: \ .key) { entry in
                        HStack {
                            Text(entry.key)
                                .fontWeight(.semibold)
                            Spacer()
                            Text("\(entry.value)")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Today's Rankings")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    VStack {
                        HStack {
                            Text(Date.now.formatted(date: .numeric, time: .omitted))
                                .font(.caption)
                                .foregroundStyle(.gray)
                            Spacer()
                        }
                        .padding(.bottom, 1.0)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Friends", systemImage: "person.crop.circle.badge.fill") {
                        friendsViewShown = true
                    }
                }
            }
            .sheet(isPresented: $friendsViewShown) {
                FriendsView()
            }
        }
    }
}



#Preview {
    RankView()
}
