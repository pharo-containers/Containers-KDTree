Class {
	#name : 'CTKDTreeVMProfilerRunner',
	#superclass : 'Object',
	#instVars : [
		'benchmarkClass',
		'executionTime',
		'allocatedBytes',
		'gcTime'
	],
	#category : 'Containers-KDTree-Benchmarks',
	#package : 'Containers-KDTree-Benchmarks'
}

{ #category : 'accessing' }
CTKDTreeVMProfilerRunner >> benchmarkClass: aClass [
	benchmarkClass := aClass
]

{ #category : 'export' }
CTKDTreeVMProfilerRunner >> exportToJson [
	| dict fileRef |
	dict := Dictionary new.
	dict at: 'benchmark' put: benchmarkClass name asString.
	dict at: 'executionTime_us' put: executionTime.
	dict at: 'allocatedBytes' put: allocatedBytes.
	dict at: 'gcTime_ms' put: gcTime.
	
	fileRef := 'rebench-metrics.json' asFileReference.
	
	fileRef writeStreamDo: [ :stream | 
		stream setToEnd.
		STONJSON put: dict onStream: stream.
		stream cr.
	].
]

{ #category : 'running' }
CTKDTreeVMProfilerRunner >> run [
	| startBytes startGC startTime endBytes endGC endTime instance |
	
	instance := benchmarkClass new.
	
	instance setUp.
	
	startBytes := Smalltalk vm parameterAt: 34.
	startGC := Smalltalk vm parameterAt: 7.
	startTime := Time primUTCMicrosecondsClock.
	
	instance run.
	
	endTime := Time primUTCMicrosecondsClock.
	endBytes := Smalltalk vm parameterAt: 34.
	endGC := Smalltalk vm parameterAt: 7.
	
	executionTime := endTime - startTime.
	allocatedBytes := endBytes - startBytes.
	gcTime := endGC - startGC.
	
	self exportToJson.
]
