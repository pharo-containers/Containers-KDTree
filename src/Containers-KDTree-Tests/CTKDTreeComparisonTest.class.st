"
I check that the two k-d trees of this package, `CTKDTree` and `CTBalancedKDTree`, find the same nearest neighbours as the brute-force search of `CTStupidNN`.

"
Class {
	#name : 'CTKDTreeComparisonTest',
	#superclass : 'TestCase',
	#category : 'Containers-KDTree-Tests',
	#package : 'Containers-KDTree-Tests'
}

{ #category : 'private' }
CTKDTreeComparisonTest >> distancesFrom: aPoint of: neighbours [

	^ (neighbours collect: [ :each | self squaredDistanceFrom: aPoint to: each ]) asArray

]

{ #category : 'private' }
CTKDTreeComparisonTest >> squaredDistanceFrom: aPoint to: anotherPoint [

	^ (aPoint with: anotherPoint collect: [ :a :b | (a - b) squared ]) sum

]

{ #category : 'tests' }
CTKDTreeComparisonTest >> testSameNeighboursAsBruteForce [

	| random points dynamicTree balancedTree bruteForce query expected |
	random := Random seed: 42.
	points := (1 to: 500) collect: [ :i | (1 to: 3) collect: [ :j | random next ] ].
	dynamicTree := (CTKDTree new dimensions: 3) addAll: points; yourself.
	balancedTree := CTBalancedKDTree withAll: points.
	bruteForce := CTStupidNN withAll: points.
	20 timesRepeat: [
		query := (1 to: 3) collect: [ :j | random next ].
		expected := self distancesFrom: query of: (bruteForce nnSearch: query i: 5).
		self assert: (self distancesFrom: query of: (dynamicTree nearest: query k: 5)) equals: expected.
		self assert: (self distancesFrom: query of: (balancedTree nnSearch: query i: 5)) equals: expected.
		self
			assert: (self squaredDistanceFrom: query to: (dynamicTree nearest: query))
			equals: expected first ]

]

{ #category : 'tests' }
CTKDTreeComparisonTest >> testSixPointsNearestNeighbours [

	self
		assert: ((CTKDTree instanceSixPoints nearest: #( 9 2 ) k: 2) collect: [ :each | each asArray ]) asArray
		equals: #( #( 8 1 ) #( 7 2 ) ).
	self
		assert: ((CTBalancedKDTree instanceSixPoints nnSearch: #( 9 2 ) i: 2) collect: [ :each | each asArray ]) asArray
		equals: #( #( 8 1 ) #( 7 2 ) ).
	self
		assert: (CTIndexedKDTree instanceSixPoints nnSearch: #( 9 2 ) i: 2)
		equals: #( #( 5 2.0 ) #( 6 4.0 ) )

]
