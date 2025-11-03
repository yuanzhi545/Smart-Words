//
//  WrongWordsViewController.swift
//  Smart Words
//
//  Created by 袁智 on 2025/8/9.
//

import SQLite3
import UIKit
import AVFoundation

class WrongCell: UITableViewCell {
    private let wordLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.init(name: "PingFang SC", size: 40)
        return label
    }()
    
    private let chineseLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.init(name: "PingFang SC", size: 30)
        return label
    }()
    
    private let countLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.init(name: "PingFang SC", size: 30)
        label.textColor = UIColor.systemRed
        return label
    }()
    
    private let speakerBtn: UIButton = {
        let image = UIImage(systemName: "speaker.wave.2")
        let btn = UIButton()
        btn.setImage(image, for: .normal)
        btn.isUserInteractionEnabled = false
        return btn
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(wordLabel)
        contentView.addSubview(chineseLabel)
        contentView.addSubview(countLabel)
        contentView.addSubview(speakerBtn)
    }
    
    func updateInfo(word: String, chinese: String, count: Int32) {
        wordLabel.text = word
        chineseLabel.text = chinese
        countLabel.text = "错误次数：\(-count)"
        wordLabel.sizeToFit()
        chineseLabel.sizeToFit()
        countLabel.sizeToFit()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        wordLabel.center = CGPointMake(wordLabel.bounds.width / 2 + 32, contentView.bounds.height / 2)
        speakerBtn.frame = CGRectMake(CGRectGetMaxX(wordLabel.frame), contentView.bounds.height / 2 - 20, 40, 40)
        countLabel.center = CGPointMake(contentView.bounds.width - countLabel.bounds.width / 2 - 32, contentView.bounds.height / 2)
        chineseLabel.center = CGPointMake(CGRectGetMaxX(speakerBtn.frame) + 32 + chineseLabel.bounds.width / 2, contentView.bounds.height / 2)
    }
}

class WrongWordsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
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
    
    private let tableView: UITableView = {
        let tableView = UITableView(frame: CGRectZero, style: .plain)
        tableView.register(WrongCell.self, forCellReuseIdentifier: "wrongcell")
        return tableView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.white
        
        let sqlitePath = sqliteURL.path
        print(sqlitePath)
        db = SQLiteConnect(path: sqlitePath)
        
        view.addSubview(tableView)
        tableView.frame = view.bounds
        tableView.dataSource = self
        tableView.delegate = self
        
        if let mydb = db {
            let cond: String = "score < 0"
            let statement = mydb.fetch("words", cond: cond, order: "score")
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
            sqlite3_finalize(statement)
        }
        tableView.reloadData()

    }
    
    @objc func speakWord(_ str: String) {
        let utterance = AVSpeechUtterance(string: str)
            utterance.voice = AVSpeechSynthesisVoice(language: "en-UK")
            utterance.rate = 0.1 // 较慢的语速
            synthesizer.speak(utterance)
        }
    
    // MARK: UITableViewDelegate
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return words.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: WrongCell = tableView.dequeueReusableCell(withIdentifier: "wrongcell", for: indexPath) as! WrongCell
        let word = words[indexPath.row]
        cell.updateInfo(word: word.word, chinese: word.chinese, count: word.score)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let word = words[indexPath.row]
        speakWord(word.word)
    }
}
