//
//  PairingViewController.swift
//  HackathonApp
//
//  Created by 吉田陽太 on 2025/10/28.
//

import UIKit
import CoreBluetooth

class PairingViewController: UIViewController, CBPeripheralDelegate, CBCentralManagerDelegate, UITableViewDelegate, UITableViewDataSource, BLEManagerDelegate
{

    let bleManager = BLEManager.shared
    
    var centralManager: CBCentralManager?
    
    var bleArray = [String]()
    var bleItems = [CBPeripheral]()
    var selectedPeripheral: CBPeripheral?
    
    @IBOutlet weak var pairingBtn: UIButton!
    
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var tableBack: UIView!
    
    override func viewDidLoad()
    {
        super.viewDidLoad()
        
        self.centralManager = CBCentralManager(delegate: self, queue: nil)
        
//        self.bleManager.delegate = self
        
//        BLEManager.shared.delegate = self
        
        self.tableView.rowHeight = 41
        
        self.tableBack.layer.cornerRadius = 10
        
        // Do any additional setup after loading the view.
        self.tableView.reloadData()
    }
    
    
    
    
    func bleManagerFoundPeripheral(bleManager: BLEManager, peripheral: CBPeripheral)
    {

        print("発見しました")

        
        
        if let peripheralName = peripheral.name, peripheral.name != nil
        {
            // 配列にデバイス名を入れる
            self.bleArray.append(peripheralName)
            // 配列にペリフェラルを入れる
            self.bleItems.append(peripheral)
            
            // テーブルビューを再読み込み
            self.tableView.reloadData()
        }
            
        
    }
    
    func centralManagerDidUpdateState(_ central: CBCentralManager)
    {
        switch (central.state)
        {
            case .poweredOn:
            
            // スキャン
            self.centralManager?.scanForPeripherals(withServices: nil, options: nil)
                break
            
            default:
            
                break
            
        }
    
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber)
    {
        print(peripheral.name)
        
        print(peripheral.identifier.uuidString)
        
        if let peripheralName = peripheral.name, peripheral.name != nil, !self.bleItems.contains(where: { $0 == peripheral })
        {
            // 配列にデバイス名を入れる
            self.bleArray.append(peripheralName)
            // 配列にペリフェラルを入れる
            self.bleItems.append(peripheral)
            
            // テーブルビューを再読み込み
            self.tableView.reloadData()
        }
    }
    
    override func viewWillAppear(_ animated: Bool)
    {
        super.viewDidAppear(false)
    }
    
    
    func numberOfSections(in tableView: UITableView) -> Int
    {
        return 1
    }
    
    // セルの数を設定
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return self.bleArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let identifier = "cell"
        
        var cell = tableView.dequeueReusableCell(withIdentifier: identifier)
        
        if (cell == nil)
        {
            cell = UITableViewCell(style: .default, reuseIdentifier: identifier)
        }
        
        
        // labelにテキストを設定
        if let label = cell?.contentView.viewWithTag(1) as? UILabel
        {
            label.text = self.bleArray[indexPath.row]
        }

        
        return cell!
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        
        self.selectedPeripheral = self.bleItems[indexPath.row]
        
        if let peripheralName = self.selectedPeripheral?.name, let peripheral = self.selectedPeripheral, 
            peripheralName == "BLETest"
//             peripheralName == "Latency"
        {
            self.bleManager.connect(peripheral: peripheral)
            
            //選択の色を解除する
            tableView.deselectRow(at: indexPath, animated: true)
            
            self.performSegue(withIdentifier: "kaiwa", sender: nil)
        }
        else
        {
            let alert = UIAlertController(title:
                                                "選択した端末と接続が できませんでした。",
                                          message: nil,
                                          preferredStyle: .alert,)
            
            let okAction = UIAlertAction(title: "接続に戻る", style: .default)
            
            alert.addAction(okAction)
            
            self.present(alert, animated: true)
            
            //選択の色を解除する
            tableView.deselectRow(at: indexPath, animated: true)
        }
    }
    
    @IBAction func pairingBtnAction(_ sender: Any)
    {
        
    }
    
    // 画面遷移する時に呼び出される
    override func prepare(for segue: UIStoryboardSegue, sender: Any?)
    {
        
        
        
        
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
