"
you can set the sequenceableCollection class of the vectors. default is FloatArray ( eg when using run: ), which is the fastest for nnSearches (because of its use of primitives), although the building of the tree is slower than with other collection types. 
example:
CTBalancedKDTreeBenchmark run: 5 with: OrderedCollection . 	""Print it""

"
Class {
	#name : 'CTBalancedKDTreeBenchmark',
	#superclass : 'SMarkSuite',
	#instVars : [
		'rand',
		'bTree',
		'aTree',
		'r',
		'collType',
		'm'
	],
	#category : 'Containers-KDTree-Benchmarks',
	#package : 'Containers-KDTree-Benchmarks'
}

{ #category : 'defaults' }
CTBalancedKDTreeBenchmark class >> defaultProblemSize [
"the number of nearest neighbour searches in a given tree"
	^ 20
]

{ #category : 'benchmarking' }
CTBalancedKDTreeBenchmark class >> fastRun: nIterations with: aSequentalCollectionClass [
"omits the slow StupidNNSearch, that generally isnt interesting"
|b|
(b:=self new)
	selectedBenchmarks:
		{ #benchBuildTree1Dim. #benchBuildTree4Dim. #benchSearchTree1Dim. #benchSearchTree4Dim};
	collType: aSequentalCollectionClass .
^self defaultRunner execute: b with: nIterations.
]

{ #category : 'benchmarking' }
CTBalancedKDTreeBenchmark class >> run: nIterations with: aSequentalCollectionClass [
|b|
(b:=self new) collType: aSequentalCollectionClass .
^self defaultRunner execute: b with: nIterations.
]

{ #category : 'benchmarking' }
CTBalancedKDTreeBenchmark >> benchBuildAndSearchStupidNN1Dim [
	| n s |
	s := CTStupidNN withAll: r.
	1 to: self class defaultProblemSize do: [ :v |
		n := 1.0 / v.
		s nnSearch: (collType with: n) i: 10 ]
]

{ #category : 'benchmarking' }
CTBalancedKDTreeBenchmark >> benchBuildAndSearchStupidNN4Dim [
	| n s |
	s := CTStupidNN withAll: m.
	1 to: self class defaultProblemSize do: [ :v |
		n := 1.0 / v.
		s
			nnSearch:
				(collType
					with: n
					with: n
					with: n
					with: n)
			i: 10 ]
]

{ #category : 'benchmarking' }
CTBalancedKDTreeBenchmark >> benchBuildTree1Dim [
	bTree :=CTIndexedKDTree withAll: r
]

{ #category : 'benchmarking' }
CTBalancedKDTreeBenchmark >> benchBuildTree4Dim [
	aTree :=CTIndexedKDTree withAll: m
]

{ #category : 'benchmarking' }
CTBalancedKDTreeBenchmark >> benchSearchTree1Dim [
	| n |
	1 to: self class defaultProblemSize do: [ :v |
		n := 1.0 / v.
		bTree nnSearch: (collType with: n) i: 10 ]
]

{ #category : 'benchmarking' }
CTBalancedKDTreeBenchmark >> benchSearchTree4Dim [
	| n |
	1 to: self class defaultProblemSize do: [ :v |
		n := 1.0 / v.
		aTree
			nnSearch:
				(collType
					with: n
					with: n
					with: n
					with: n)
			i: 10 ]
]

{ #category : 'accessing' }
CTBalancedKDTreeBenchmark >> collType: aSequencableCollectionClass [
	^ collType := aSequencableCollectionClass
]

{ #category : 'initialization' }
CTBalancedKDTreeBenchmark >> initialize [
	super initialize.
	collType := Float32Array.
	rand := Random new
]

{ #category : 'running' }
CTBalancedKDTreeBenchmark >> instanceVariablesToPreserve [
	^ #(runner collType rand)
]

{ #category : 'accessing' }
CTBalancedKDTreeBenchmark >> selectedBenchmarks: aCollectionOfSymbols [
	selectedBenchmarks := IdentitySet newFrom: aCollectionOfSymbols
]

{ #category : 'running' }
CTBalancedKDTreeBenchmark >> setUp [
	r := (rand next: 2000) asOrderedCollection collect: [ :n | collType with: n ].
	m := (1 to: 2000) asOrderedCollection collect: [ :n | collType newFrom: (rand next: 4) ].
	aTree := CTIndexedKDTree withAll: m.
	bTree := CTIndexedKDTree withAll: r
]
