//
//  ContentView.swift
//  Word_Scramble
//
//  Created by Tarun on 15/06/26.
//

import SwiftUI

struct ContentView: View {
    let people = ["Tarun", "Pavan", "Kumar", "Aman"]
    
    //actual app's variables
    @State private var usedWords = [String]()
    @State private var rootWord = ""
    @State private var newWord = ""
    
    @State private var errorTitle = ""
    @State private var errorMessage = ""
    @State private var showingError = false
    
    
    var body: some View {
        
        //Working with lists
        //MARK: Dynamic and static lists
//            List {
//                Section("Section 1"){
//                    Text("Static Data 1")
//                    Text("Static Data 2")
//                }
//                
//                Section("Section 2"){
//                    ForEach(0..<5){
//                        Text("Dynamic Row \($0)")
//                    }
//                }
//                
//                Section("Section 3"){
//                    Text("Static Data 3")
//                    Text("Static Data 4")
//                    Text("Static Data 5")
//                }
//            }.listStyle(.grouped)
            
            //MARK: Maintaining array into list
//            List(people, id: \.self){
//                Text($0)
//            }
        
        
        //MARK: Actual app now,
        NavigationStack{
            List{
                Section{
                    TextField("Enter a word", text: $newWord)
                        .onSubmit(addNewWord)
                }
                
                Section{
                    ForEach(usedWords, id: \.self){ word in
                        HStack{
                            Image(systemName: "\(word.count).circle")
                            Text(word)
                        }
                    }
                }
            }
            .navigationTitle(rootWord)
            .onAppear(perform: startGame)
            .alert(errorTitle, isPresented: $showingError){
                Button("OK") { }
            }message: {
                Text(errorMessage)
            }
        }
    }
    
    //MARK: Retrive data from files
//    func testBundles(){
//        if let fileURL = Bundle.main.url(forResource: "SampleData", withExtension: "txt"){
//            if let fileContent = try? String(contentsOf: fileURL){
//                //we found the contents
//            }
//        }
//    }
    
    
    //MARK: How to split the strings into parts
//    func testStrings(){
//        let inputString = "a b c"
////        let inputStringMultiLine = """
////            a
////            b
////            c
////            """
//        
//        let letters = inputString.components(separatedBy: " ")
////        let letters = inputStringMultiLine.components(separatedBy: "\n") //for multiLine Strings.
//    }
    
    //MARK: textValidations
//    func textValidation(){
//        let word = "swift"
//        let checker = UITextChecker()
//        
//        let range = NSRange(location: 0, length: word.utf16.count)
//        let misspelledRange = checker.rangeOfMisspelledWord(in: word, range: range, startingAt: 0, wrap: false, language: "en")
//        
//       let allGood = misspelledRange.location == NSNotFound
//    }
    
    //MARK: Actual app's validations
    func addNewWord(){
        let answer = newWord.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard answer.count > 0 else { return }
        
        guard isOriginal(word: answer) else {
            wordError(title: "Word already used", message: "Be more original!")
            return
        }
        
        guard isPossible(word: answer) else {
            wordError(title: "Word is not possible", message: "You can't spell that word from \(rootWord) !")
            return
        }
        
        guard isReal(word: answer) else {
            wordError(title: "Word not recognized", message: "You cant make them up!, you know")
            return
        }
        
        withAnimation{
            usedWords.insert(answer, at: 0)
        }
        newWord = ""
    }
    
    func startGame(){
        if let startWordsURL = Bundle.main.url(forResource: "start", withExtension: "txt"){
            if let startWord = try? String(contentsOf: startWordsURL){
                let allWords = startWord.components(separatedBy: "\n")
                rootWord = allWords.randomElement() ?? "silkworm"
                return
            }
        }
        
        //handling crashes.
        fatalError("Could not found the file in app bundle.")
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
    
    func isReal(word: String) -> Bool {
        let checker = UITextChecker()
        let range = NSRange(location: 0, length: word.utf16.count)
        let misspelledRange = checker.rangeOfMisspelledWord(in: word, range: range, startingAt: 0, wrap: false, language: "en")
        
        return misspelledRange.location == NSNotFound
    }
    
    func wordError(title: String, message: String){
        errorTitle = title
        errorMessage = message
        showingError = true
    }
}

#Preview {
    ContentView()
}
