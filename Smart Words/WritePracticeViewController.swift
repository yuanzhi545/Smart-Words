//
//  WritePracticeViewController.swift
//  Smart Words
//
//  Created by 袁智 on 2025/8/2.
//

import SQLite3
import UIKit
import AVFoundation

class WritePracticeViewController: UIViewController {

    public var mode: SmartMode = SmartMode()
    public var currentWord: Word = Word()
    public var currentIndex: Int = 0
    public var words: Array<Word> = []
    let synthesizer = AVSpeechSynthesizer()
    var db :SQLiteConnect? = nil

    let sqliteURL: URL = {
        do {
            return try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true).appendingPathComponent("db.sqlite")
        } catch {
            fatalError("Error getting file URL from document directory.")
        }
    }()
    
    private let wordChineseLabel: UITextView = {
        let label = UITextView()
        label.font = UIFont.init(name: "PingFang SC", size: 60)
        label.textAlignment = .center
        label.textColor = UIColor.black
        return label
    }()
    
    private let wordTextField: UITextField = {
        let textField = UITextField()
        textField.font = UIFont.init(name: "PingFang SC", size: 40)
        textField.textAlignment = .center
        textField.layer.cornerRadius = 10
        textField.layer.borderColor = UIColor.black.cgColor
        textField.layer.borderWidth = 2
        textField.textColor = UIColor.black
        textField.spellCheckingType = .no
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        return textField
    }()
    
    private let submitBtn: UIButton = {
        let btn = UIButton()
        btn.setTitle("提交", for: .normal)
        btn.layer.cornerRadius = 10
        btn.titleLabel?.font = UIFont.init(name: "PingFang SC", size: 40)
        btn.backgroundColor = UIColor.systemCyan
        btn.titleLabel?.textColor = UIColor.black
        return btn
    }()
    
    private let speakBtn: UIButton = {
        let btn = UIButton()
        btn.setTitle("朗读", for: .normal)
        btn.layer.cornerRadius = 10
        btn.titleLabel?.font = UIFont.init(name: "PingFang SC", size: 40)
        btn.backgroundColor = UIColor.systemCyan
        btn.titleLabel?.textColor = UIColor.black
        return btn
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.white
        let bgImgView = UIImageView(image: UIImage(named: "bg.jpeg"))
        view.addSubview(bgImgView)
        bgImgView.center = CGPointMake(view.bounds.width - bgImgView.bounds.width / 2, view.bounds.height - bgImgView.bounds.height / 2)
        
        let sqlitePath = sqliteURL.path
        print(sqlitePath)
        db = SQLiteConnect(path: sqlitePath)
        
        wordChineseLabel.frame = CGRectMake(0, view.frame.size.height / 2 - 300, view.frame.size.width, 200)
        view.addSubview(wordChineseLabel)
        
        wordTextField.frame = CGRectMake(100, view.frame.size.height / 2 - 200, view.frame.size.width / 2, 100)
        view.addSubview(wordTextField)
        
        submitBtn.frame = CGRectMake(CGRectGetMaxX(wordTextField.frame) + 60, view.frame.size.height / 2 - 200, view.frame.size.width / 8, 100)
        submitBtn.addTarget(self, action: #selector(submitWord(_:)), for: .touchUpInside)
        view.addSubview(submitBtn)
        
        speakBtn.frame = CGRectMake(CGRectGetMaxX(submitBtn.frame) + 60, view.frame.size.height / 2 - 200, view.frame.size.width / 8, 100)
        speakBtn.addTarget(self, action: #selector(speakWord(_:)), for: .touchUpInside)
        view.addSubview(speakBtn)
        
        if let mydb = db {
            var cond: String? = nil
            if mode.isAllGrade {
                cond = nil
            } else if mode.grade >= 0 && mode.lesson >= 0 {
                cond = "grade = \(mode.grade) and lesson = \(mode.lesson)"
            } else if mode.grade >= 0 {
                cond = "grade = \(mode.grade)"
            }
            let statement = mydb.fetch("words", cond: cond, order: "score ASC limit 30")
            while sqlite3_step(statement) == SQLITE_ROW{
                var word = Word()
                word.id = sqlite3_column_int(statement, 0)
                word.word = String(cString: sqlite3_column_text(statement, 1))
                word.chinese = String(cString: sqlite3_column_text(statement, 2))
                word.score = sqlite3_column_int(statement, 5)
                if let textPointer = sqlite3_column_text(statement, 6) {
                    word.symbol = String(cString: textPointer)
                }
                words.append(word)
            }
            currentWord = words.first ?? Word()
            wordChineseLabel.text = currentWord.chinese
            sqlite3_finalize(statement)
        }

    }
    
    @objc func speakWord(_ sender: UIControl) {
        let utterance = AVSpeechUtterance(string: currentWord.word)
            utterance.voice = AVSpeechSynthesisVoice(language: "en-UK")
            utterance.rate = 0.1 // 较慢的语速
            synthesizer.speak(utterance)
        }
    
    func removeTextInParentheses(_ str: String?) -> String {
        guard let string = str else {
            return ""
        }
        var result = ""
        var level = 0
        
        for char in string {
            if char == "(" {
                level += 1
                continue
            }
            
            if char == ")" {
                if level > 0 { level -= 1 }
                continue
            }
            
            if level == 0 && char != " " {
                result.append(char)
            }
        }
        
        return result
    }
    
    func filterLetters(_ input: String) -> String {
        return input.filter { char in
            char.isLetter
        }
    }
    
    @objc func submitWord(_ sender: UIControl) {
        guard let text = wordTextField.text else {
            return
        }
        
        if text.isEmpty {
            return
        }
        
        sender.isEnabled = false
        var score: Int32 = currentWord.score
        var isRight = false
        let str1 = removeTextInParentheses(text.lowercased())
        let str2 = removeTextInParentheses(currentWord.word.lowercased())
        if filterLetters(str1) == filterLetters(str2) {
            wordTextField.textColor = UIColor.systemGreen
            score += 1
            isRight = true
        } else {
            wordTextField.textColor = UIColor.systemRed
            wordChineseLabel.text = currentWord.word
            wordChineseLabel.textColor = UIColor.systemGreen
            score -= 1
        }
        
        if let mydb = db {
            let _ = mydb.update("words", cond: "id = \(currentWord.id)", rowInfo: ["score":"\(score)"])
        }
        
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + (isRight ? 1 : 5)) {
            sender.isEnabled = true
            self.currentIndex += 1
            if self.currentIndex > 30 || self.currentIndex >= self.words.count {
                self.wordChineseLabel.text = "🎉今日打卡完成🎉"
                return
            }
            self.currentWord = self.words[self.currentIndex]
            self.wordChineseLabel.text = self.currentWord.chinese
            self.wordChineseLabel.textColor = UIColor.black
            self.wordTextField.text = ""
            self.wordTextField.textColor = UIColor.black
        }
    }

}
