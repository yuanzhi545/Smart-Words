//
//  WordsManager.swift
//  Smart Words
//
//  Created by 袁智 on 2025/8/2.
//

import Foundation
struct Word {
    public var id: Int32 = 0
    public var word: String = ""
    public var chinese: String = ""
    public var sentence: String = ""
    public var score: Int32 = 0
    
    public var sentenceChinese: String = ""
    
    // 音标
    public var symbol: String = ""
    
    // 三单
    public var singular: String = ""
    
    // 复数
    public var plural: String = ""
    
    // 动名词
    public var actionName: String = ""
}

class database {
    
}


class WordsManager {
    public func getWord(mode: SmartMode) {
        
    }
}
