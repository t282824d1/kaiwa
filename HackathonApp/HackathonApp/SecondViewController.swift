//
//  SecondViewController.swift
//  HackathonApp
//
//  Created by 吉田陽太 on 2025/10/25.
//


import UIKit
import CoreBluetooth

class SecondViewController: UIViewController, CBPeripheralDelegate, BLEManagerDelegate
{
    let audioClassifier = SystemAudioClassifier()
    
    let bleManager = BLEManager.shared
    
    var centralManager: CBCentralManager?
    
    var peripheral: CBPeripheral?

    var characteristic: CBCharacteristic?
    
    var timer:Timer?
    
    var fanSpin:Timer?
    
    var fanSpeed = 0
    
    var count = 0
    
    var isFanSpin:Bool = false
    
    @IBOutlet weak var label: UILabel!
    
    @IBOutlet weak var fanImage: UIImageView!
    
    var num = 0
    
    
    
    override func viewDidLoad()
    {
        super.viewDidLoad()

        // centralManagerのデリゲートを設定
//        self.centralManager = CBCentralManager(delegate: self, queue: nil)
        
        self.bleManager.delegate = self
        
//        BLEManager.shared.delegate = self

        
        // １秒ごとにtimeAction関数を呼ぶ
        self.timer = Timer.scheduledTimer(
            timeInterval: 1.0,
            target: self,
            selector: #selector(SecondViewController.timeAction),
            userInfo: nil,
            repeats: true)
        
        // ファンの回転
        self.fanSpin = Timer.scheduledTimer(
            timeInterval: 0.01,
            target: self,
            selector: #selector(SecondViewController.fanSpinAction),
            userInfo: nil,
            repeats: true)
    }
    
    @objc func timeAction()
    {
        self.count += 1
        guard let labelText = self.label.text else { return }
        
        self.label.text = labelText + "・"
        
        if (self.count % 4 == 0)
        {
            self.label.text = "回話中"
        }
        
        if ((6 <= self.audioClassifier.intevalCount || self.audioClassifier.intevalCount <= 8) && !self.isFanSpin)
        {
            self.isFanSpin = true
            print(audioClassifier.intevalCount)
            print(self.isFanSpin.description + "です")
            self.writeValue("nowTalk")
        }
        
        if (self.audioClassifier.intevalCount > 0)
        {
            print(self.audioClassifier.intevalCount)
            self.audioClassifier.intevalCount -= 1
        }
        
        if (self.audioClassifier.intevalCount <= 5 && self.isFanSpin)
        {
            print(self.audioClassifier.intevalCount)
            self.isFanSpin = false
            print(self.isFanSpin.description + "です")
            self.writeValue("stopTalk")
            print("stopTalk")
        }
    }
    
    @objc func fanSpinAction()
    {
        let radians = 1 * CGFloat.pi / 180
        self.fanImage.transform = self.fanImage.transform.rotated(by: radians)
    }
    
    
    @IBAction func backBtnAction(_ sender: Any)
    {
//        self.writeValue("stopTalkButton")
//        print("すとっぷぼたんおしたよ")
        
        
        self.dismiss(animated: true, completion: nil)
    }
    
    override func viewDidDisappear(_ animated: Bool)
    {
        self.timer?.invalidate()
        
        self.writeValue("stopTalk")
        self.writeValue("stopTalkButton")
    }
//
//    @IBAction func btnAction(_ sender: Any)
//    {
//        self.num += 1
//        
//        
//    
//        
//        if let data = self.num.description.data(using: .utf8), let characteristic = BLEManager.shared.characteristic
//        {
//            BLEManager.shared.connectedPeripheral?.writeValue(data, for: characteristic, type: .withResponse)
//        }
//    }
    
//    @IBAction func disConnectBtn(_ sender: Any)
//    {
//        BLEManager.shared.disconnectPeripheral()
//        
//        let alert = UIAlertController(title:
//                                            "接続が切断されました。",
//                                      message: nil,
//                                      preferredStyle: .alert)
//        
//        let okAction = UIAlertAction(title: "回話を終了", style: .default, handler:
//        {
//            //ボタンが押された時の処理
//            (action: UIAlertAction) -> Void in
//            
//            self.presentingViewController?.presentingViewController?.dismiss(animated: true, completion: nil)
//
//        })
//        
//        alert.addAction(okAction)
//        
//        self.present(alert, animated: true)
//    }
    
    func bleManagerDidDisconnectPeripheral(bleManager:BLEManager)
    {
//        BLEManager.shared.disconnectPeripheral()

        let alert = UIAlertController(title:
                                            "接続が切断されました。",
                                      message: nil,
                                      preferredStyle: .alert)

        let okAction = UIAlertAction(title: "回話を終了", style: .default, handler:
        {
            //ボタンが押された時の処理
            (action: UIAlertAction) -> Void in

            self.presentingViewController?.presentingViewController?.dismiss(animated: true, completion: nil)
        })

        alert.addAction(okAction)

        self.present(alert, animated: true)
    }
    
    
    func writeValue(_ str:String)
    {
        if let data = str.data(using: .utf8), let characteristic = self.bleManager.characteristic
        {
            self.bleManager.connectedPeripheral?.writeValue(data, for: characteristic, type: .withResponse)
        }
    }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
