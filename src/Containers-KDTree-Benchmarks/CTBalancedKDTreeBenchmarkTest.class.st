"
I check that `CTBalancedKDTreeBenchmark` runs and reports all its benchmarks. Imported from PolyMath (`PMKDTreeTest>>testBenchmark`).

"
Class {
	#name : 'CTBalancedKDTreeBenchmarkTest',
	#superclass : 'TestCase',
	#category : 'Containers-KDTree-Benchmarks',
	#package : 'Containers-KDTree-Benchmarks'
}

{ #category : 'tests' }
CTBalancedKDTreeBenchmarkTest >> testBenchmark [
	| aStream s |
	aStream := ReadWriteStream with: ''.
	(CTBalancedKDTreeBenchmark fastRun: 1 with: Array) printOn: aStream.
	s := aStream contents.
	self assert: (s allRangesOfSubstring: 'Benchmark') size equals: 5.
	aStream := ReadWriteStream with: ''.
	(CTBalancedKDTreeBenchmark run: 1 with: OrderedCollection) printOn: aStream.
	s := aStream contents.
	self assert: (s allRangesOfSubstring: 'Benchmark') size equals: 7
]
