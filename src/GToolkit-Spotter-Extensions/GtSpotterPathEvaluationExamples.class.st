"
I exemplify {{gtClass:GtResourcesUtilityPathExtractor}}.


"
Class {
	#name : #GtSpotterPathEvaluationExamples,
	#superclass : #Object,
	#category : #'GToolkit-Spotter-Extensions-Examples'
}

{ #category : #'examples - basic' }
GtSpotterPathEvaluationExamples >> basicExtractor [
	<gtExample>
	^ GtResourcesUtility
]

{ #category : #'examples - valid paths' }
GtSpotterPathEvaluationExamples >> permitedLongPath [
	<gtExample>
	<return: #RelativePath>
	| aString anExtranctor aPath |
	aString := self permitedLongPathString.
	anExtranctor := self basicExtractor.
	self assert: (anExtranctor spotterPathCanEvaluate: aString).
	aPath := anExtranctor spotterPathFrom: aString.
	self assert: aPath class equals: RelativePath.
	^ aPath
]

{ #category : #'examples - valid paths' }
GtSpotterPathEvaluationExamples >> permitedLongPathString [
	<gtExample>
	<return: #ByteString>
	^ 'Path * ''feenkcom'' / ''gtoolkit-inspector'' / ''doc'' / ''gt.png'''
]

{ #category : #'examples - valid paths' }
GtSpotterPathEvaluationExamples >> permitedShortPath [
	<gtExample>
	<return: #RelativePath>
	| aString anExtranctor aPath |
	aString := 'Path * '''''.
	anExtranctor := self basicExtractor.
	self assert: (anExtranctor spotterPathCanEvaluate: aString).
	aPath := anExtranctor spotterPathFrom: aString.
	self assert: aPath class equals: RelativePath.
	^ aPath
]

{ #category : #'examples - invalid code' }
GtSpotterPathEvaluationExamples >> unwantedBinarySender [
	<gtExample>
	<return: #ByteString>
	| aString anExtranctor aPath |
	aString := 'Path * ''feenkcom'' / ''gtoolkit-inspector'' / ''doc'' // ''gt.png'''.
	anExtranctor := self basicExtractor.
	self assert: (anExtranctor spotterPathCanEvaluate: aString) not.
	aPath := anExtranctor spotterPathFrom: aString.
	self assert: aPath isNil.
	^ aString
]

{ #category : #'examples - invalid code' }
GtSpotterPathEvaluationExamples >> unwantedGlobal [
	<gtExample>
	<return: #ByteString>
	| aString anExtranctor aPath |
	aString := 'Path * ''feenkcom'' / Object / ''doc'' / ''gt.png'''.
	anExtranctor := self basicExtractor.
	self assert: (anExtranctor spotterPathCanEvaluate: aString) not.
	aPath := anExtranctor spotterPathFrom: aString.
	self assert: aPath isNil.
	^ aString
]

{ #category : #'examples - invalid code' }
GtSpotterPathEvaluationExamples >> unwantedLiteralNumber [
	<gtExample>
	<return: #ByteString>
	| aString anExtranctor aPath |
	aString := 'Path * ''feenkcom'' / ''gtoolkit-inspector'' / ''doc'' / 42'.
	anExtranctor := self basicExtractor.
	self assert: (anExtranctor spotterPathCanEvaluate: aString) not.
	aPath := anExtranctor spotterPathFrom: aString.
	self assert: aPath isNil.
	^ aString
]

{ #category : #'examples - invalid code' }
GtSpotterPathEvaluationExamples >> unwantedMessage [
	<gtExample>
	<return: #ByteString>
	| aString anExtranctor aPath |
	aString := 'Path with: ''feenkcom'''.
	anExtranctor := self basicExtractor.
	self assert: (anExtranctor spotterPathCanEvaluate: aString) not.
	aPath := anExtranctor spotterPathFrom: aString.
	self assert: aPath isNil.
	^ aString
]

{ #category : #'examples - invalid code' }
GtSpotterPathEvaluationExamples >> unwantedUnarySender [
	<gtExample>
	<return: #ByteString>
	| aString anExtranctor aPath |
	aString := 'Path * ''feenkcom'' new / ''gtoolkit-inspector'' / ''doc'' / ''gt.png'''.
	anExtranctor := self basicExtractor.
	self assert: (anExtranctor spotterPathCanEvaluate: aString) not.
	aPath := anExtranctor spotterPathFrom: aString.
	self assert: aPath isNil.
	^ aString
]

{ #category : #'examples - invalid code' }
GtSpotterPathEvaluationExamples >> unwantedUnarySender2 [
	<gtExample>
	<return: #ByteString>
	| aString anExtranctor aPath |
	aString := self unwantedUnarySender2String.
	anExtranctor := self basicExtractor.
	self assert: (anExtranctor spotterPathCanEvaluate: aString) not.
	aPath := anExtranctor spotterPathFrom: aString.
	self assert: aPath isNil.
	^ aString
]

{ #category : #'examples - invalid code' }
GtSpotterPathEvaluationExamples >> unwantedUnarySender2String [
	<gtExample>
	<return: #ByteString>
	^ '(Path * ''feenkcom'') asFileReference'
]
