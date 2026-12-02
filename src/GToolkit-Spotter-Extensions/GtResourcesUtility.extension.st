Extension { #name : #GtResourcesUtility }

{ #category : #'*GToolkit-Spotter-Extensions' }
GtResourcesUtility >> spotterForPathResourcesFor: aStep [
	<gtSearch>
	^ aStep listProcessor
		title: 'Resource from Path object';
		priority: 1;
		itemName: #basename;
		wantsToDisplayOnEmptyQuery: false;
		filter: GtNullFilter item: [ :aFilter :aContext | 
			(aContext textTrimmed beginsWith: 'Path') ifTrue: [
				| aPath |
				aPath := self class spotterPathFrom: aContext textTrimmed.
				aPath ifNotNil: [ 
					| aFile |
					aFile := self resourceAtPath: aPath.
					aFile exists ifTrue: [ aFilter value: aFile ] ] ] ]
]

{ #category : #'*GToolkit-Spotter-Extensions' }
GtResourcesUtility >> spotterForStringResourcesFor: aStep [
	<gtSearch>
	^ aStep listProcessor
		title: 'Resource from file or directory name';
		priority: 2;
		itemName: #basename;
		wantsToDisplayOnEmptyQuery: false;
		filter: GtNullFilter item: [ :aFilter :aContext | 
			| aFile |
			aContext textTrimmed ifNotEmpty: [ :aText |
				aFile := self resourceAtPath: aContext textTrimmed.
				aFilter value: aFile ] ]
]

{ #category : #'*GToolkit-Spotter-Extensions' }
GtResourcesUtility class >> spotterPathCanEvaluate: aString [
	<return: #Boolean>
	| anAst |
	anAst := RBParser 
		parseExpression: aString
		onError: [ :theString :aPosition | ^ false ].
	(anAst allVariables allSatisfy: [ :eachNode | eachNode name = Path name ]) ifFalse: [ ^ false ].
	(anAst sentMessages allSatisfy: [ :eachSymbol | #(* /) includes: eachSymbol ]) ifFalse: [ ^ false ].
	anAst superMessages ifNotEmpty: [ ^ false ].
	anAst selfMessages ifNotEmpty: [ ^ false ].
	(anAst allChildren select: [ :eachNode | 
		eachNode isLiteralNode and: [ eachNode value isString not ] ]) ifNotEmpty: [ ^ false ].
	^ true
]

{ #category : #'*GToolkit-Spotter-Extensions' }
GtResourcesUtility class >> spotterPathEvaluate: aString [
	<return: #Path>
	^ [ 
		| aPath |
		aPath := self compiler 
			source: aString;
			receiver: nil;
			requestor: self;
			failBlock: [ nil ];
			evaluate.
		(aPath isKindOf: Path)
			ifTrue: [ aPath ]
			ifFalse: [ nil ].
	] on: Error do: [ :anException | nil ]
]

{ #category : #'*GToolkit-Spotter-Extensions' }
GtResourcesUtility class >> spotterPathFrom: aString [
	<return: #Path>
	(self spotterPathCanEvaluate: aString) ifFalse: [ ^ nil ].
	^ self spotterPathEvaluate: aString
]
