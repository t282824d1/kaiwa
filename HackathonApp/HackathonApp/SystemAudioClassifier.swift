//
//  SystemAudioClassifier.swift
//  SoundAnalysisSample
//
//  Created by ISHIGO Yusuke on 2023/03/12.
//

import UIKit
import AVFoundation
import SoundAnalysis
import Combine

class SystemAudioClassifier: NSObject
{
	let subject = PassthroughSubject<Bool, Never>()
	var detectionCancellable: AnyCancellable?
	
	let audioEngine = AVAudioEngine()
	var inputFormat: AVAudioFormat!
	var analyzer: SNAudioStreamAnalyzer!
    
//    var isSpeech: Bool = true
    
    var intevalCount = 0
	
	var detectionObserver: DetectionObserver!
	
	override init()
	{
        
        
		self.detectionObserver = DetectionObserver(label: "speech", subject: self.subject)
		super.init()
		
		self.setupAnalyze()
		self.startAnalyze()
        
        
	}
		
	func setupAnalyze()
	{
		let session = AVAudioSession.sharedInstance()
		// デフォルトだとカーディオイドに変換されてしまうので変更する
		try? session.setCategory(.record, mode: .measurement)
		try? session.setActive(true)

		self.inputFormat = self.audioEngine.inputNode.inputFormat(forBus: 0)
		try? self.audioEngine.start()

		// マイクストリームから音を入力
		self.analyzer = SNAudioStreamAnalyzer(format: self.inputFormat)
		
		// ビルトインの音声分類器を使用する
		if let request = try? SNClassifySoundRequest(classifierIdentifier: .version1)
		{
			// 解析時間
			request.windowDuration = CMTimeMakeWithSeconds(0.5, preferredTimescale: 48_000)
			// 解析時間の重なり具合（通常は0.5程度）
			request.overlapFactor = 0.9
			
			try? self.analyzer.add(request, withObserver: self.detectionObserver)
		}
	}
		
	func startAnalyze()
	{
		self.audioEngine.inputNode.installTap(onBus: 0, bufferSize: 8192, format: self.inputFormat) { buffer, time in
			DispatchQueue.global().async {
				self.analyzer.analyze(buffer, atAudioFramePosition: time.sampleTime)
			}
		}
		
		self.detectionCancellable = self.subject.receive(on: DispatchQueue.main).sink(receiveValue: { isDetect in
			
			if (isDetect)
			{
                
                self.intevalCount = 8
			}
		})
	}
}
