//
//  SmartButton.swift
//  Smart Words
//
//  Created by 袁智 on 2025/7/31.
//

import UIKit

class SmartButton: UIControl {
    public var title: String = "" {
        didSet {
            titleLabel.text = title
        }
    }
    
    private let backgroundLayer: CAGradientLayer = {
        let gradientLayer = CAGradientLayer()
        gradientLayer.cornerRadius = 10
        gradientLayer.colors = [UIColor.white.cgColor, UIColor.white.cgColor]
        gradientLayer.startPoint = CGPointMake(0, 0)
        gradientLayer.endPoint = CGPointMake(1, 0)
        return gradientLayer
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.init(name: "PingFang SC", size: 18)
        label.textAlignment = .center
        label.textColor = UIColor(red: 1, green: 0x7F / 255.0, blue: 0x50 / 255.0, alpha: 1)
        return label
    }()
    
    public override var isSelected: Bool {
        didSet {
            if isSelected {
                backgroundLayer.colors = [UIColor(red: 1, green: 0x63 / 255.0, blue: 0x48 / 255.0, alpha: 1).cgColor,
                                          UIColor(red: 1, green: 0xA5 / 255.0, blue: 0x2 / 255.0, alpha: 1).cgColor]
                titleLabel.textColor = UIColor.white
            } else {
                backgroundLayer.colors = [UIColor.white.cgColor, UIColor.white.cgColor]
                titleLabel.textColor = UIColor(red: 1, green: 0x7F / 255.0, blue: 0x50 / 255.0, alpha: 1)
            }
        }
    }
    
    init(_ title: String) {
        super.init(frame: CGRectMake(0, 0, 250, 50))
        backgroundColor = UIColor.clear
        layer.cornerRadius = 10
        layer.borderWidth = 1
        layer.borderColor = UIColor(red: 1, green: 0x63 / 255.0, blue: 0x48 / 255.0, alpha: 1).cgColor
        layer.shadowColor = UIColor(red: 1, green: 127 / 255.0, blue: 80 / 255.0, alpha: 1).cgColor
        layer.shadowOpacity = 0.5
        layer.shadowRadius = 30
        
        layer.addSublayer(backgroundLayer)
        backgroundLayer.frame = bounds
        
        titleLabel.frame = bounds
        titleLabel.text = title
        addSubview(titleLabel)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    

}
