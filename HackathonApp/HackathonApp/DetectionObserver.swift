//
//  DetectionObserver.swift
//  SoundAnalysisSample
//
//  Created by ISHIGO Yusuke on 2023/03/12.
//

import UIKit
import SoundAnalysis
import Combine

class DetectionObserver: NSObject, SNResultsObserving
{
	private let subject: PassthroughSubject<Bool, Never>
	private var label: String
	
	init(label: String, subject: PassthroughSubject<Bool, Never>)
	{
		self.subject = subject
		self.label = label
	}
	
	func request(_ request: SNRequest, didProduce result: SNResult)
	{
		if let result = result as? SNClassificationResult,
		   let classification = result.classification(forIdentifier: self.label)
		{
			if (classification.confidence > 0.5)
			{
				self.subject.send(true)
			}
			else
			{
				self.subject.send(false)
			}
		}
	}
}
