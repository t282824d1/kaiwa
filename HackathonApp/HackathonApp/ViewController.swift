//
//  ViewController.swift
//  BLESample
//
//  Created by 吉田陽太 on 2025/04/12.
//

import UIKit

class ViewController: UIViewController
{
    
    var timer:Timer?
    
    var count:Int = 0
    
    override func viewDidLoad()
    {
        super.viewDidLoad()
        
        // タップしたときにtapActionを呼び出す準備
//        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(ViewController.tapAction))
//        self.view.addGestureRecognizer(tapGesture)
        
        // １秒ごとにtimeAction関数を呼ぶ
        self.timer = Timer.scheduledTimer(
            timeInterval: 1.0,
            target: self,
            selector: #selector(SecondViewController.timeAction),
            userInfo: nil,
            repeats: true)
    }
    
    
    @objc func timeAction()
    {
        self.count += 1
        
        if (self.count >= 5)
        {
            self.performSegue(withIdentifier: "pairing", sender: nil)
        }
    }
    
//    @objc func tapAction()
//    {
//        print("タップされたよ")
//        self.performSegue(withIdentifier: "pairing", sender: nil)
//    }
    
    

}



