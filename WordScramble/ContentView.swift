//
//  ContentView.swift
//  Scramble AI Prototype
//
//  Created by Sam Mcfarland on 4/29/25.
//

import SwiftUI

struct ContentView: View {
    @State private var usedWords = [String]()
    @State private var rootWord = ""
    @State private var newWord = ""
    @State private var errorTitle = ""
    @State private var errorMessage = ""
    @State private var showingError = false
    @State private var gameStartTime = Date()
    @State private var completionTime: TimeInterval = 0
    @State private var isGameComplete = false
    @State private var currentElapsedTime: TimeInterval = 0
    @State private var wordCount = 0
    @State private var wordPercent = 0
    @State private var maxWords = 10
    @State private var totalLetters = 0
    @State private var hintWord = ""
    @State private var hintLettersRevealed = 0
    @State private var hintTimer: Timer?
    @State private var clockTimer: Timer?
    @FocusState private var isInputActive: Bool
    @State private var gameStarted = false
    @State private var allWords = [String]()
    @State private var threeLetters = [String]()
    @State private var fourLetters = [String]()
    @State private var fiveLetters = [String]()
    @State private var sixLetters = [String]()
    @State private var sevenLetters = [String]()
    @State private var timeBonus: Int = 0
    @State private var showTimeBonus = false
    @State private var isThreeLettersExpanded = false
    @State private var isFourLettersExpanded = false
    @State private var isFiveLettersExpanded = false
    @State private var isSixLettersExpanded = false
    @State private var isSevenLettersExpanded = false
    @State private var colorCycleTimer: Timer?
    @State private var showSectionColors = false
    @State private var bounceScale: CGFloat = 1.0
    @State private var showThreeColors = false
    @State private var showFourColors = false
    @State private var showFiveColors = false
    @State private var showSixColors = false
    @State private var showSevenColors = false
    @State private var threeBounceScale: CGFloat = 1.0
    @State private var fourBounceScale: CGFloat = 1.0
    @State private var fiveBounceScale: CGFloat = 1.0
    @State private var sixBounceScale: CGFloat = 1.0
    @State private var sevenBounceScale: CGFloat = 1.0
    @State private var showCompletionAlert = false
    @State private var selectedTab = 0
    
    private let defaults = UserDefaults.standard
    private let completionTimeKey = "completionTime"
    private let wordCountKey = "wordCount"
    private let wordPercentKey = "wordPercent"
    private let totalLettersKey = "totalLetters"
    private let usedWordsKey = "usedWords"
    private let dictionary: Set<String>
    
    init() {
        var tempDictionary = Set<String>()
        if let dictionaryURL = Bundle.main.url(forResource: "DictionaryFiltered", withExtension: "txt") {
            if let dictionaryContent = try? String(contentsOf: dictionaryURL, encoding: .utf8) {
                tempDictionary = Set(dictionaryContent.components(separatedBy: .newlines))
            }
        }
        self.dictionary = tempDictionary
    }
    
    var body: some View {
        let gaugeColor = switch wordPercent {
            //Switch out secondary, add special custom color for 80 to 100
        case 0..<20: Color.secondary
        case 40..<60: Color.green
        case 60..<80: Color.blue
        case 80..<100: Color.purple
        default: Color.primary
        }
        
        TabView(selection: $selectedTab) {
            NavigationStack {
                    List {
                        Section {
                            TextField("Enter your new word", text: $newWord)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                                .focused($isInputActive)
                                .disabled(isGameComplete)
                                .toolbar {
                                    ToolbarItemGroup(placement: .keyboard) {
                                        Spacer()
                                        Button("Done") {
                                            isInputActive = false
                                        }
                                    }
                                }
                        } header: {
                            Gauge(value: Double(wordPercent), in: 0...100) {
                                EmptyView()
                            }
                            .tint(gaugeColor)
                            .scaleEffect(1.095)
                            .padding(.bottom, 6)
                        }
                        
                        
                        
                        Section("Time") {
                            HStack {
                                if isGameComplete {
                                    Text(formatTime(completionTime))
                                        .foregroundStyle(timeColor(for: completionTime))
                                        .bold()
                                } else {
                                    Text(formatTime(currentElapsedTime))
                                        .foregroundStyle(timeColor(for: currentElapsedTime))
                                }
                                
                                if showTimeBonus && timeBonus > 0 {
                                    Text("-\(timeBonus)")
                                        .foregroundStyle(.yellow)
                                        .bold()
                                        .transition(.asymmetric(
                                            insertion: .scale.combined(with: .opacity),
                                            removal: .opacity
                                        ))
                                        .animation(.easeInOut(duration: 0.5), value: showTimeBonus)
                                }
                            }
                        }
                        
                        if !hintWord.isEmpty {
                            Section("Hint") {
                                HStack {
                                    Text("Try: ")
                                        .foregroundStyle(.secondary)
                                    Text(displayHintWord())
                                        .foregroundStyle(.orange)
                                        .bold()
                                }
                            }
                        }
                        
                        
                        DisclosureGroup {
                            ForEach(allWords.filter { $0.count == 3 }
                                .sorted { word1, word2 in
                                    let word1Discovered = usedWords.contains(word1)
                                    let word2Discovered = usedWords.contains(word2)
                                    if word1Discovered == word2Discovered {
                                        return word1 < word2
                                    }
                                    return word1Discovered
                                }, id: \.self) { word in
                                if usedWords.contains(word) {
                                    HStack {
                                        Image(systemName: "\(word.count).circle")
                                            .foregroundStyle(wordColor(word.count))
                                        Text(word)
                                    }
                                } else {
                                    HStack {
                                        Image(systemName: "\(word.count).circle")
                                            .foregroundStyle(wordColor(word.count))
                                        Text(shouldShowHint(for: word) ? displayWordHint(word) : " ")
                                            .foregroundStyle(.orange.opacity(0.7))
                                    }
                                }
                            }
                        } label: {
                            Text("Three Letters")
                                .foregroundStyle(showThreeColors ? .secondary : .primary)
                                .scaleEffect(threeBounceScale)
                                .animation(.easeInOut(duration: 0.6), value: showThreeColors)
                                .animation(.spring(response: 0.6, dampingFraction: 0.6), value: threeBounceScale)
                        }
                        
                        DisclosureGroup(isExpanded: $isFourLettersExpanded) {
                            ForEach(allWords.filter { $0.count == 4 }
                                .sorted { word1, word2 in
                                    let word1Discovered = usedWords.contains(word1)
                                    let word2Discovered = usedWords.contains(word2)
                                    if word1Discovered == word2Discovered {
                                        return word1 < word2
                                    }
                                    return word1Discovered
                                }, id: \.self) { word in
                                if usedWords.contains(word) {
                                    HStack {
                                        Image(systemName: "\(word.count).circle")
                                            .foregroundStyle(wordColor(word.count))
                                        Text(word)
                                    }
                                } else {
                                    HStack {
                                        Image(systemName: "\(word.count).circle")
                                            .foregroundStyle(wordColor(word.count))
                                        Text(shouldShowHint(for: word) ? displayWordHint(word) : " ")
                                            .foregroundStyle(.orange.opacity(0.7))
                                    }
                                }
                            }
                        } label: {
                            Text("Four Letters")
                                .foregroundStyle(showFourColors ? .primary : .primary)
                                .scaleEffect(fourBounceScale)
                                .animation(.easeInOut(duration: 0.6), value: showFourColors)
                                .animation(.spring(response: 0.6, dampingFraction: 0.6), value: fourBounceScale)
                        }
                        
                        DisclosureGroup(isExpanded: $isFiveLettersExpanded) {
                            ForEach(allWords.filter { $0.count == 5 }
                                .sorted { word1, word2 in
                                    let word1Discovered = usedWords.contains(word1)
                                    let word2Discovered = usedWords.contains(word2)
                                    if word1Discovered == word2Discovered {
                                        return word1 < word2
                                    }
                                    return word1Discovered
                                }, id: \.self) { word in
                                if usedWords.contains(word) {
                                    HStack {
                                        Image(systemName: "\(word.count).circle")
                                            .foregroundStyle(wordColor(word.count))
                                        Text(word)
                                    }
                                } else {
                                    HStack {
                                        Image(systemName: "\(word.count).circle")
                                            .foregroundStyle(wordColor(word.count))
                                        Text(shouldShowHint(for: word) ? displayWordHint(word) : " ")
                                            .foregroundStyle(.orange.opacity(0.7))
                                    }
                                }
                            }
                        } label: {
                            Text("Five Letters")
                                .foregroundStyle(showFiveColors ? .green : .primary)
                                .scaleEffect(fiveBounceScale)
                                .animation(.easeInOut(duration: 0.6), value: showFiveColors)
                                .animation(.spring(response: 0.6, dampingFraction: 0.6), value: fiveBounceScale)
                        }
                        
                        DisclosureGroup(isExpanded: $isSixLettersExpanded) {
                            ForEach(allWords.filter { $0.count == 6 }
                                .sorted { word1, word2 in
                                    let word1Discovered = usedWords.contains(word1)
                                    let word2Discovered = usedWords.contains(word2)
                                    if word1Discovered == word2Discovered {
                                        return word1 < word2
                                    }
                                    return word1Discovered
                                }, id: \.self) { word in
                                if usedWords.contains(word) {
                                    HStack {
                                        Image(systemName: "\(word.count).circle")
                                            .foregroundStyle(wordColor(word.count))
                                        Text(word)
                                    }
                                } else {
                                    HStack {
                                        Image(systemName: "\(word.count).circle")
                                            .foregroundStyle(wordColor(word.count))
                                        Text(shouldShowHint(for: word) ? displayWordHint(word) : " ")
                                            .foregroundStyle(.orange.opacity(0.7))
                                    }
                                }
                            }
                        } label: {
                            Text("Six Letters")
                                .foregroundStyle(showSixColors ? .blue : .primary)
                                .scaleEffect(sixBounceScale)
                                .animation(.easeInOut(duration: 0.6), value: showSixColors)
                                .animation(.spring(response: 0.6, dampingFraction: 0.6), value: sixBounceScale)
                        }
                        
                        DisclosureGroup(isExpanded: $isSevenLettersExpanded) {
                            ForEach(allWords.filter { $0.count == 7 }
                                .sorted { word1, word2 in
                                    let word1Discovered = usedWords.contains(word1)
                                    let word2Discovered = usedWords.contains(word2)
                                    if word1Discovered == word2Discovered {
                                        return word1 < word2
                                    }
                                    return word1Discovered
                                }, id: \.self) { word in
                                if usedWords.contains(word) {
                                    HStack {
                                        Image(systemName: "\(word.count).circle")
                                            .foregroundStyle(wordColor(word.count))
                                        Text(word)
                                    }
                                } else {
                                    HStack {
                                        Image(systemName: "\(word.count).circle")
                                            .foregroundStyle(wordColor(word.count))
                                        Text(shouldShowHint(for: word) ? displayWordHint(word) : " ")
                                            .foregroundStyle(.orange.opacity(0.7))
                                    }
                                }
                            }
                        } label: {
                            Text("Seven Letters")
                                .foregroundStyle(showSevenColors ? .purple : .primary)
                                .scaleEffect(sevenBounceScale)
                                .animation(.easeInOut(duration: 0.6), value: showSevenColors)
                                .animation(.spring(response: 0.6, dampingFraction: 0.6), value: sevenBounceScale)
                        }
                        Section("Max Words") {
                            Text("\(maxWords)")
                        }
                    }
                    .listSectionSpacing(20)
                    .navigationTitle(rootWord)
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
                                Text("Today's Scramble:")
                                    .font(.caption)
                                    .foregroundStyle(.gray)
                            }
                            .padding(.leading, 5.0)
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            VStack {
                                Text("Streak ")
                                    .font(.caption)
                                    .foregroundStyle(.orange)
                            }
                        }
                        
                    }
                    .onSubmit(addNewWord)
                    .alert(errorTitle, isPresented: $showingError) {
                        Button("OK") { isInputActive = true }
                    } message: {
                        Text(errorMessage)
                    }
                    .alert("Congratulations on completing today's Scramble!", isPresented: $showCompletionAlert) {
                        Button("See Rankings") {
                            selectedTab = 1
                        }
                    } message: {
                        Text("Your time: \(formatTime(completionTime))")
                    }
            }
            .tabItem {
                Label("Play", systemImage: "gamecontroller")
            }
            .tag(0)
            
            if isGameComplete {
                RankView()
                    .tabItem {
                        Label("Rankings", systemImage: "trophy")
                    }
                    .tag(1)
            }
        }
        .onAppear(perform: startGame)
    }
    
    func addNewWord() {
        let answer = newWord.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard checkWord(answer) else {
            return
        }
        
        withAnimation() {
            usedWords.insert(answer, at: 0)
            
            // Sort the word into appropriate letter count array
            switch answer.count {
            case 3:
                if !threeLetters.contains(answer) {
                    threeLetters.append(answer)
                }
            case 4:
                if !fourLetters.contains(answer) {
                    fourLetters.append(answer)
                }
            case 5:
                if !fiveLetters.contains(answer) {
                    fiveLetters.append(answer)
                }
            case 6:
                if !sixLetters.contains(answer) {
                    sixLetters.append(answer)
                }
            case 7:
                if !sevenLetters.contains(answer) {
                    sevenLetters.append(answer)
                }
            default:
                break
            }
        }
        // Apply time bonus based on current elapsed time color
        applyTimeBonusOnDiscovery()
        newWord = ""
        
        wordCount += 1
        totalLetters += answer.count
        wordPercent = 100 * wordCount / maxWords
        
        // Check if game is complete
        if wordCount >= maxWords && !isGameComplete {
            completionTime = currentElapsedTime
            isGameComplete = true
            hintTimer?.invalidate()
            hintTimer = nil
            clockTimer?.invalidate()
            clockTimer = nil
            colorCycleTimer?.invalidate()
            colorCycleTimer = nil
            showCompletionAlert = true
        }
        
        // Update hint if the discovered word was the current hint
        if answer == hintWord {
            hintWord = ""
            hintLettersRevealed = 0
            startHintTimer()
        }
        
        saveStats()
        isInputActive = true
        hapticSuccess()
    }
    
    func startGame() {
        if let startWordsURL = Bundle.main.url(forResource: "start", withExtension: "txt") {
            if let startWords = try? String(contentsOf: startWordsURL, encoding: .utf8) {
                let allWords = startWords.components(separatedBy: "\n")
                rootWord = allWords.randomElement()?.lowercased() ?? "silkworm"
                usedWords.removeAll()
                threeLetters.removeAll()
                fourLetters.removeAll()
                fiveLetters.removeAll()
                sixLetters.removeAll()
                sevenLetters.removeAll()
                //Commented out while testing, change to track day
                //loadSavedStats()
                gameStartTime = Date()
                completionTime = 0
                isGameComplete = false
                currentElapsedTime = 0
                wordPercent = 0
                wordCount = 0
                hintWord = ""
                hintLettersRevealed = 0
                hintTimer?.invalidate()
                clockTimer?.invalidate()
                self.allWords.removeAll()
                timeBonus = 0
                showTimeBonus = false
                isThreeLettersExpanded = false
                isFourLettersExpanded = false
                isFiveLettersExpanded = false
                isSixLettersExpanded = false
                isSevenLettersExpanded = false
                calculateWordTotal()
                startHintTimer()
                startClockTimer()
                startColorCycleTimer()
                return
            }
        }
        fatalError("Could not load start.txt from bundle.")
    }
    
    func calculateWordTotal() {
        var wordTotal = 0
        for (index, letter) in rootWord.enumerated() {
            var word = "\(letter)"
            for (index2, letter2) in rootWord.enumerated() {
                word = "\(letter)"
                if index != index2 {
                    word += "\(letter2)"
                    for (index3, letter3) in rootWord.enumerated() {
                        word = "\(letter)\(letter2)"
                        if index3 != index && index3 != index2 {
                            word += "\(letter3)"
                            if checkWord(word) {
                                if !allWords.contains(word) {
                                    wordTotal += 1
                                    allWords.append(word)
                                }
                            }
                            for (index4, letter4) in rootWord.enumerated() {
                                word = "\(letter)\(letter2)\(letter3)"
                                if index4 != index && index4 != index2 && index4 != index3 {
                                    word += "\(letter4)"
                                    if checkWord(word) {
                                        if !allWords.contains(word) {
                                            wordTotal += 1
                                            allWords.append(word)
                                        }
                                    }
                                    for (index5, letter5) in rootWord.enumerated() {
                                        word = "\(letter)\(letter2)\(letter3)\(letter4)"
                                        if index5 != index && index5 != index2 && index5 != index3 && index5 != index4 {
                                            word += "\(letter5)"
                                            if checkWord(word) {
                                                if !allWords.contains(word) {
                                                    wordTotal += 1
                                                    allWords.append(word)
                                                }
                                            }
                                            for (index6, letter6) in rootWord.enumerated() {
                                                word = "\(letter)\(letter2)\(letter3)\(letter4)\(letter5)"
                                                if index6 != index && index6 != index2 && index6 != index3 && index6 != index4 && index6 != index5 {
                                                    word += "\(letter6)"
                                                    if checkWord(word) {
                                                        if !allWords.contains(word) {
                                                            wordTotal += 1
                                                            allWords.append(word)
                                                        }
                                                    }
                                                    for (index7, letter7) in rootWord.enumerated() {
                                                        word = "\(letter)\(letter2)\(letter3)\(letter4)\(letter5)\(letter6)"
                                                        if index7 != index && index7 != index2 && index7 != index3 && index7 != index4 && index7 != index5 && index7 != index6 {
                                                            word += "\(letter7)"
                                                            if checkWord(word) {
                                                                if !allWords.contains(word) {
                                                                    wordTotal += 1
                                                                    allWords.append(word)
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        
        maxWords = wordTotal
        gameStarted = true
    }
    
    func checkWord(_ answer: String) -> Bool {
        guard answer != rootWord else {
            if gameStarted {
                wordError(title: "Same as starting word", message: "You can't just repeat what we gave you!")
            }
            return false
        }
        
        guard answer.count > 2 else {
            wordError(title: "Word under 3 letters", message: "Try something a bit longer")
            return false
        }
        
        guard isOriginal(word: answer) else {
            if gameStarted {
                wordError(title: "Word used already", message: "Be more original")
            }
            return false
        }
        
        guard isPossible(word: answer) else {
            if gameStarted {
                wordError(title: "Word not possible", message: "You can't spell that word from \(rootWord)!")
            }
            return false
        }
        
        guard isRealWord(word: answer) else {
            if gameStarted {
                wordError(title: "Word not recognized", message: "You can't just make them up, you know!")
            }
            return false
        }
        return true
    }
    
    func isOriginal(word: String) -> Bool {
        !usedWords.contains(word)
    }
    
    func isPossible(word: String) -> Bool {
        var tempWord = rootWord
        
        for letter in word {
            if let pos = tempWord.firstIndex(of: letter) {
                tempWord.remove(at: pos)
            } else {
                return false
            }
        }
        
        return true
    }
    
    func isRealWord(word: String) -> Bool {
        return dictionary.contains(word.lowercased())
    }
    
    func wordError(title: String, message: String) {
        errorTitle = title
        errorMessage = message
        showingError = true
        hapticError()
    }
    func formatTime(_ timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    func timeColor(for time: TimeInterval) -> Color {
        if time <= 60 { return .purple }
        if time <= 120 { return .blue }
        if time <= 180 { return .green }
        if time <= 300 { return .yellow }
        return .red
    }
    
    func applyTimeBonusOnDiscovery() {
        let elapsed = currentElapsedTime
        var bonus: TimeInterval = 0
        if elapsed <= 60 {
            bonus = 5
        } else if elapsed <= 120 {
            bonus = 3
        } else if elapsed <= 180 {
            bonus = 2
        } else if elapsed <= 300 {
            bonus = 1
        } else {
            bonus = 0
        }
        let appliedBonus = min(bonus, max(0, elapsed))
        if appliedBonus > 0 {
            // Set the bonus for display
            timeBonus = Int(appliedBonus)
            showTimeBonus = true
            
            // Move the start time forward to effectively subtract elapsed time
            gameStartTime = gameStartTime.addingTimeInterval(appliedBonus)
            currentElapsedTime = Date().timeIntervalSince(gameStartTime)
            
            // Hide the bonus after animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeOut(duration: 0.3)) {
                    showTimeBonus = false
                }
            }
        }
    }
    
    func startClockTimer() {
        clockTimer?.invalidate()
        clockTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if !isGameComplete {
                currentElapsedTime = Date().timeIntervalSince(gameStartTime)
            }
        }
    }
    
    func startColorCycleTimer() {
        colorCycleTimer?.invalidate()
        colorCycleTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { _ in
            // Staggered animation - each section triggers 0.1 seconds after the previous
            animateSection(showThreeColors: $showThreeColors, bounceScale: $threeBounceScale, delay: 0.0)
            animateSection(showThreeColors: $showFourColors, bounceScale: $fourBounceScale, delay: 0.1)
            animateSection(showThreeColors: $showFiveColors, bounceScale: $fiveBounceScale, delay: 0.2)
            animateSection(showThreeColors: $showSixColors, bounceScale: $sixBounceScale, delay: 0.3)
            animateSection(showThreeColors: $showSevenColors, bounceScale: $sevenBounceScale, delay: 0.4)
        }
    }
    
    func animateSection(showThreeColors: Binding<Bool>, bounceScale: Binding<CGFloat>, delay: Double) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            // Flash colors and bounce
            withAnimation(.easeInOut(duration: 0.3)) {
                showThreeColors.wrappedValue = true
            }
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                bounceScale.wrappedValue = 1.1
            }
            
            // Reset after 0.3 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showThreeColors.wrappedValue = false
                }
                
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    bounceScale.wrappedValue = 1.0
                }
            }
        }
    }
    
    func startHintTimer() {
        hintTimer?.invalidate()
        hintTimer = Timer.scheduledTimer(withTimeInterval: 20.0, repeats: true) { _ in
            revealNextLetter()
        }
    }
    
    func selectNextHint() {
        // Find the shortest undiscovered word
        let undiscoveredWords = allWords.filter { !usedWords.contains($0) }
        guard !undiscoveredWords.isEmpty else { return }
        
        // Sort by length first, then alphabetically
        let sortedWords = undiscoveredWords.sorted { word1, word2 in
            if word1.count != word2.count {
                return word1.count < word2.count
            }
            return word1 < word2
        }
        
        hintWord = sortedWords.first ?? ""
        hintLettersRevealed = 0
    }
    
    func revealNextLetter() {
        // If no hint word is selected, select one
        if hintWord.isEmpty {
            selectNextHint()
        }
        
        // If we've revealed all letters of current hint, select a new one
        if hintLettersRevealed >= hintWord.count {
            selectNextHint()
        }
        
        // Reveal the next letter
        if !hintWord.isEmpty && hintLettersRevealed < hintWord.count {
            hintLettersRevealed += 1
        }
    }
    
    func displayHintWord() -> String {
        guard !hintWord.isEmpty else { return "" }
        
        let revealedPart = String(hintWord.prefix(hintLettersRevealed))
        let hiddenPart = String(repeating: "_ ", count: hintWord.count - hintLettersRevealed)
        return revealedPart + hiddenPart
    }
    
    func shouldShowHint(for word: String) -> Bool {
        return word == hintWord && !usedWords.contains(word)
    }
    
    func displayWordHint(_ word: String) -> String {
        return displayHintWord()
    }
    func wordColor(_ letterCount: Int) -> Color {
        switch letterCount {
        case 3: return .secondary
        case 4: return .primary
        case 5: return .green
        case 6: return .blue
        case 7: return .purple
        default: return .primary
        }
    }
    
    func saveStats() {
        defaults.set(completionTime, forKey: completionTimeKey)
        defaults.set(wordCount, forKey: wordCountKey)
        defaults.set(wordPercent, forKey: wordPercentKey)
        defaults.set(totalLetters, forKey: totalLettersKey)
        defaults.set(usedWords, forKey: usedWordsKey)
    }
    
    func loadSavedStats() {
        if defaults.stringArray(forKey: usedWordsKey) != nil {
            completionTime = defaults.double(forKey: completionTimeKey)
            wordCount = defaults.integer(forKey: wordCountKey)
            wordPercent = defaults.integer(forKey: wordPercentKey)
            totalLetters = defaults.integer(forKey: totalLettersKey)
            usedWords = defaults.stringArray(forKey: usedWordsKey)!
        }
    }
    
    func hapticSuccess() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    func hapticError() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }
    
}

#Preview {
    ContentView()
}
