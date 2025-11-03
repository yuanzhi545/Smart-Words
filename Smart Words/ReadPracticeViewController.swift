//
//  ReadPracticeViewController.swift
//  Smart Words
//
//  Created by 袁智 on 2025/8/2.
//

import SQLite3
import UIKit
import AVFoundation

class ReadPracticeViewController: UIViewController {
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
    
    private let wordLabel: UITextView = {
        let label = UITextView()
        label.font = UIFont.init(name: "PingFang SC", size: 60)
        label.textAlignment = .center
        return label
    }()
    
    private let symbolLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.init(name: "PingFang SC", size: 60)
        label.textColor = UIColor.systemCyan
        label.textAlignment = .center
        return label
    }()
    
    private let wordChineseLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.init(name: "PingFang SC", size: 60)
        label.textAlignment = .center
        return label
    }()
    
    private let knowBtn: UIButton = {
        let btn = UIButton()
        btn.setTitle("认识", for: .normal)
        btn.layer.cornerRadius = 10
        btn.titleLabel?.font = UIFont.init(name: "PingFang SC", size: 40)
        btn.backgroundColor = UIColor.systemCyan
        return btn
    }()
    
    private let unkonwBtn: UIButton = {
        let btn = UIButton()
        btn.setTitle("不认识", for: .normal)
        btn.layer.cornerRadius = 10
        btn.titleLabel?.font = UIFont.init(name: "PingFang SC", size: 40)
        btn.backgroundColor = UIColor.systemRed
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
        
        let sqlitePath = sqliteURL.path
        print(sqlitePath)
        db = SQLiteConnect(path: sqlitePath)
        
        wordLabel.frame = CGRectMake(0, view.frame.size.height / 2 - 350, view.frame.size.width, 200)
        view.addSubview(wordLabel)
        
        symbolLabel.frame = CGRectMake(0, view.frame.size.height / 2 - 225, view.frame.size.width, 100)
        view.addSubview(symbolLabel)
        
        wordChineseLabel.frame = CGRectMake(0, view.frame.size.height / 2 - 100, view.frame.size.width, 100)
        wordChineseLabel.isHidden = true
        view.addSubview(wordChineseLabel)
        
        knowBtn.frame = CGRectMake(300, view.frame.size.height / 2 + 100, view.frame.size.width / 8, 100)
        knowBtn.addTarget(self, action: #selector(know(_:)), for: .touchUpInside)
        view.addSubview(knowBtn)
        
        unkonwBtn.frame = CGRectMake(CGRectGetMaxX(knowBtn.frame) + 60, view.frame.size.height / 2 + 100, view.frame.size.width / 8, 100)
        unkonwBtn.addTarget(self, action: #selector(unkonw(_:)), for: .touchUpInside)
        view.addSubview(unkonwBtn)
        
        speakBtn.frame = CGRectMake(CGRectGetMaxX(unkonwBtn.frame) + 60, view.frame.size.height / 2 + 100, view.frame.size.width / 8, 100)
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
            let statement = mydb.fetch("words", cond: cond, order: "score limit 100")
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
            words.shuffle()
            currentWord = words.first ?? Word()
            wordLabel.text = currentWord.word
            symbolLabel.text = currentWord.symbol
            wordChineseLabel.text = currentWord.chinese
            sqlite3_finalize(statement)
        }

    }
    
    @objc func speakWord(_ sender: UIControl? = nil) {
        let utterance = AVSpeechUtterance(string: currentWord.word)
            utterance.voice = AVSpeechSynthesisVoice(language: "en-UK")
            utterance.rate = 0.1 // 较慢的语速
            synthesizer.speak(utterance)
        }
    
    @objc func know(_ sender: UIControl) {
        sender.isEnabled = false
        wordChineseLabel.isHidden = false
        speakWord()
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 3) {
            sender.isEnabled = true
            self.currentIndex += 1
            if self.currentIndex > 20 || self.currentIndex >= self.words.count {
                self.wordChineseLabel.text = "🎉今日打卡完成🎉"
                return
            }
            self.currentWord = self.words[self.currentIndex]
            self.wordChineseLabel.text = self.currentWord.chinese
            self.symbolLabel.text = self.currentWord.symbol
            self.wordChineseLabel.isHidden = true
            self.wordLabel.text = self.currentWord.word
        }
    }
    
    @objc func unkonw(_ sender: UIControl) {
        sender.isEnabled = false
        var score: Int32 = currentWord.score
        score -= 2
        wordChineseLabel.isHidden = false
        speakWord()
        if let mydb = db {
            let _ = mydb.update("words", cond: "id = \(currentWord.id)", rowInfo: ["score":"\(score)"])
        }
        
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 5) {
            sender.isEnabled = true
            self.currentIndex += 1
            if self.currentIndex > 20 {
                self.wordChineseLabel.text = "🎉今日打卡完成🎉"
                return
            }
            self.currentWord = self.words[self.currentIndex]
            self.wordChineseLabel.text = self.currentWord.chinese
            self.symbolLabel.text = self.currentWord.symbol
            self.wordChineseLabel.isHidden = true
            self.wordLabel.text = self.currentWord.word
        }
    }
}
