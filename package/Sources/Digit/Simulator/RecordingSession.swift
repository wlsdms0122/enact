//
//  RecordingSession.swift
//  Digit
//
//  Created by JSilver on 11/13/26.
//

import Foundation

/// The methods of `XCTDaemonRecordingSession`, a class of Xcode's, called through the Objective-C
/// runtime.
@objc protocol RecordingSession {
    var daemonProxy: NSObject { get }
    
    @objc(setDelegate:callbackQueue:logDelegate:)
    func setDelegate(_ delegate: AnyObject?, callbackQueue: DispatchQueue, logDelegate: AnyObject?)
    
    @objc(startRecordingProcessID:configuration:completion:)
    func startRecording(process: Int32, configuration: AnyObject?, completion: @escaping (Bool) -> Void)
    
    func stopRecording()
    func invalidate()
}
