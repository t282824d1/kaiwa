//
//  KaiwaMaeViewController.swift
//  HackathonApp
//
//  Created by 吉田陽太 on 2025/10/29.
//

import UIKit
import CoreBluetooth

class KaiwaMaeViewController: UIViewController, CBPeripheralDelegate, BLEManagerDelegate
{
    let bleManager = BLEManager.shared
    
    var centralManager: CBCentralManager?
    
    var peripheral: CBPeripheral?

    var characteristic: CBCharacteristic?

    override func viewDidLoad()
    {
        super.viewDidLoad()
        
        self.bleManager.delegate = self

        // Do any additional setup after loading the view.
    }
    
    
    @IBAction func kaiwaStartButton(_ sender: Any)
    {
        self.writeValue("nowTalkButton")
        print("すたーとぼたんおしたよ")
        
        performSegue(withIdentifier: "kaiwaStart", sender: nil)
    }
    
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
