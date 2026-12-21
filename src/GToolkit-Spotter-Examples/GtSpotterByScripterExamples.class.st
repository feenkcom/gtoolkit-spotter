Class {
	#name : #GtSpotterByScripterExamples,
	#superclass : #Object,
	#category : #'GToolkit-Spotter-Examples-Examples'
}

{ #category : #asserting }
GtSpotterByScripterExamples >> assertSearchQuery: aQuery ghostVisible: isVisible in: aScripter [
	aScripter
		assertStep: [ :aStep | 
			aStep
				label: 'Check the query and whether the search hint is visible';
				// GtStreamingSpotterSearchField;
				value: [ :aField | aField text asString ] equals: aQuery;
				value: [ :aField | aField spotter currentStep searchQuery ] equals: aQuery;
				value: [ :aField | 
						((aField query // BrLabel)
							@ [ :aLabel | aLabel text asString = 'Search…' and: [ aLabel isVisible ] ])
							isNotEmpty ]
					equals: isVisible ]
]

{ #category : #accessing }
GtSpotterByScripterExamples >> defaultStepOnStart [
	<gtExample>
	<noTest>
	^ (GtSpotter on: GtWorldSpotterSearchStart new) steps anyOne
]

{ #category : #accessing }
GtSpotterByScripterExamples >> elementOnStart [
	<gtExample>
	<noTest>
	"used for documentation"
	^ self spotterElementOnStart elementWithoutParent
]

{ #category : #accessing }
GtSpotterByScripterExamples >> elementOnStartWithExceptionsInSearch [
	<gtExample>
	<noTest>
	"used for documentation"
	^ self spotterElementOnStartWithExceptionsInSearch elementWithoutParent
]

{ #category : #private }
GtSpotterByScripterExamples >> fireShortcut: aKeyCombination on: aField [
	| aBuffer |
	aBuffer := BlKeyboardBuffer new.
	aKeyCombination asBufferKeys
		do: [ :aKey | aBuffer add: (BlKeyDownEvent new key: aKey) ].
	BlEvent fireEvent: (BlShortcutEvent new buffer: aBuffer) target: aField
]

{ #category : #private }
GtSpotterByScripterExamples >> holdArrowKey: aKey visiting: someResultIndices in: aScripter usingClock: aFrameClock [
	| aResultsList aViewport |
	aResultsList := self resultsListIn: aScripter.
	aViewport := aResultsList childNamed: #scrollable.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: ('Hold {1} while checking the rendered selection' format: {aKey name});
				block: [ | aSpace aPreviousClock anInitialRepeatCount |
					aSpace := aScripter space.
					aPreviousClock := aScripter time.
					aSpace time: aFrameClock.
					aViewport scrollFlinger scroller time: aFrameClock.
					anInitialRepeatCount := self repeatedShortcutCountIn: aScripter.
					[ aSpace dispatchEvent: (BlKeyDownEvent new key: aKey).
					aScripter pulse.
					aFrameClock wait: BlKeyboardProcessor shortcutRepeatDelay.
					someResultIndices
						do: [ :anIndex | 
							| aRow |
							aScripter pulse.
							self assert: aResultsList selectedIndices equals: {anIndex}.
							self
								assert: (self isResultAt: anIndex fullyVisibleIn: aViewport)
								description: [ 'Selected result {1} should be visible while the key is held'
										format: {anIndex} ].
							aRow := aViewport layout childAtPosition: anIndex.
							self assert: (aRow states hasState: BlElementState selected).
							aFrameClock wait: BlKeyboardProcessor shortcutRepeatInterval ].
					self
						assert: (self repeatedShortcutCountIn: aScripter) - anInitialRepeatCount
						equals: someResultIndices size ]
						ensure: [ aSpace dispatchEvent: (BlKeyUpEvent new key: aKey).
							aSpace time: aPreviousClock.
							aViewport scrollFlinger scroller time: aPreviousClock ] ] ]
]

{ #category : #private }
GtSpotterByScripterExamples >> isResultAt: anIndex fullyVisibleIn: aViewport [
	| aRow |
	aRow := aViewport layout childAtPosition: anIndex.
	aRow ifNil: [ ^ false ].
	^ aRow isVisibleInSpace
		and: [ (aViewport bounds inSpace bounds asRectangle expandBy: 0 @ 0.5)
				containsRect: aRow bounds inSpace bounds asRectangle ]
]

{ #category : #private }
GtSpotterByScripterExamples >> navigateToResult: anIndex with: aKeyCombination in: aScripter [
	aScripter
		shortcutStep: [ :aStep | 
			aStep
				combination: aKeyCombination;
				onBreadthFirstChildOfClass: GtStreamingSpotterSearchField ].
	self waitForVisibleResult: anIndex in: aScripter
]

{ #category : #private }
GtSpotterByScripterExamples >> repeatedShortcutCountIn: aScripter [
	^ (aScripter events
		select: [ :anEvent | anEvent class = BlShortcutEvent and: [ anEvent isRepeated ] ])
		size
]

{ #category : #private }
GtSpotterByScripterExamples >> resultsListIn: aScripter [
	aScripter element
		currentStepElementDo: [ :aStep | ^ (aStep query // BrGroupedList) anyOne ]
]

{ #category : #private }
GtSpotterByScripterExamples >> sampleDownArrowToResult: anIndex in: aScripter withFrameLengths: someFrameLengths [
	| aResultsList aViewport aScrollDistance someScrollDistances hasBeenVisible recordFrame |
	aResultsList := self resultsListIn: aScripter.
	aViewport := aResultsList childNamed: #scrollable.
	aScrollDistance := 0.
	someScrollDistances := OrderedCollection with: aScrollDistance.
	hasBeenVisible := false.
	recordFrame := [ | isVisible |
		self assert: aResultsList selectedIndices equals: {anIndex}.
		(aViewport layout childAtPosition: anIndex)
			ifNotNil: [ :aRow | self assert: (aRow states hasState: BlElementState selected) ].
		isVisible := self isResultAt: anIndex fullyVisibleIn: aViewport.
		hasBeenVisible ifTrue: [ self assert: isVisible ].
		hasBeenVisible := isVisible.
		someScrollDistances add: aScrollDistance ].
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Sample the scroll as the selection moves down';
				onBreadthFirstChildOfClass: GtStreamingSpotterSearchField;
				block: [ :aField | 
					| aPreviousClock aFrameClock aScrollHandler |
					aPreviousClock := aScripter time.
					aFrameClock := BlTime simulated.
					aScripter space time: aFrameClock.
					aViewport scrollFlinger scroller time: aFrameClock.
					aScrollHandler := BlEventHandler
							on: BlElementScrolledEvent
							do: [ :anEvent | aScrollDistance := aScrollDistance + anEvent delta y ].
					[ aViewport addEventHandler: aScrollHandler.
					BlSpace simulateShortcut: BlKeyCombination arrowDown on: aField.
					aScripter pulse.
					recordFrame value.
					someFrameLengths
						do: [ :aFrameLength | 
							aFrameClock wait: aFrameLength.
							aScripter pulse.
							recordFrame value ].
					self assert: aViewport scrollState equals: #idle.
					self assert: hasBeenVisible ]
						ensure: [ aViewport removeEventHandler: aScrollHandler.
							aScripter space time: aPreviousClock.
							aViewport scrollFlinger scroller time: aPreviousClock ] ] ].
	^ someScrollDistances
]

{ #category : #accessing }
GtSpotterByScripterExamples >> scripter [
	<gtExample>
	<return: #BlScripter>
	^ BlScripter new
]

{ #category : #examples }
GtSpotterByScripterExamples >> spotterAnimatesClippedKeyboardSelection [
	<gtExample>
	<return: #BlScripter>
	| aScripter aViewport aRow someScrollDistances anInitialDistance aFinalDistance |
	aScripter := self spotterElementWithOverflowingResults.
	self
		navigateToResult: 3
		with: BlKeyCombination arrowDown
		in: aScripter.
	aViewport := (self resultsListIn: aScripter) childNamed: #scrollable.
	aRow := aViewport layout childAtPosition: 4.
	self assert: aRow isNotNil.
	self assert: (aRow isVisibleFullyInParent: aViewport) not.

	someScrollDistances := self
			sampleDownArrowToResult: 4
			in: aScripter
			withFrameLengths: (Array new: 12 withAll: 16 milliSeconds).
	anInitialDistance := someScrollDistances first.
	aFinalDistance := someScrollDistances last.
	self
		assert: (someScrollDistances asSet
				count: [ :aDistance | aDistance > anInitialDistance and: [ aDistance < aFinalDistance ] ])
				>= 2.
	^ aScripter
]

{ #category : #examples }
GtSpotterByScripterExamples >> spotterBreadcrumbItemBorderAppearsOnHover [
	<gtExample>
	<return: #BlScripter>
	| scripter breadcrumbItem |
	scripter := self spotterElementOnStart.
	breadcrumbItem := [ :aStep | 
		aStep
			// GtStreamingSpotterBreadcrumb;
			on: BrButton index: 1 ].
	scripter
		assertStep: [ :aStep | 
			aStep label: 'The breadcrumb has no border at rest'.
			breadcrumbItem value: aStep.
			aStep value: [ :aButton | aButton border ] equals: BlBorder empty ].
	scripter mouseMoveOverStep: breadcrumbItem.
	scripter
		assertStep: [ :aStep | 
			aStep label: 'Hovering the breadcrumb shows the theme hover border'.
			breadcrumbItem value: aStep.
			aStep
				value: [ :aButton | aButton border paint color ]
				equals: [ :aButton | aButton theme button hoveredBorderColor ] ].
	scripter mouseMoveOverStep: [ :aStep | aStep // GtStreamingSpotterSearchField ].
	scripter
		assertStep: [ :aStep | 
			aStep label: 'Moving away clears the breadcrumb border'.
			breadcrumbItem value: aStep.
			aStep value: [ :aButton | aButton border ] equals: BlBorder empty ].
	^ scripter
]

{ #category : #examples }
GtSpotterByScripterExamples >> spotterCancelsKeyboardScrollOnReversal [
	<gtExample>
	<return: #BlScripter>
	| aScripter aViewport anOffset |
	aScripter := self spotterElementWithOverflowingResults.
	self
		navigateToResult: 3
		with: BlKeyCombination arrowDown
		in: aScripter.
	aViewport := (self resultsListIn: aScripter) childNamed: #scrollable.
	anOffset := aViewport computeVerticalScrollOffset.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Reverse direction while the scroll is active';
				onBreadthFirstChildOfClass: GtStreamingSpotterSearchField;
				block: [ :aField | 
					self fireShortcut: BlKeyCombination arrowDown on: aField.
					aScripter pulse.
					self assert: aViewport scrollState equals: #settling.
					self fireShortcut: BlKeyCombination arrowUp on: aField ] ].
	self waitForVisibleResult: 3 in: aScripter.
	self assert: aViewport computeVerticalScrollOffset equals: anOffset.
	^ aScripter
]

{ #category : #examples }
GtSpotterByScripterExamples >> spotterCancelsKeyboardScrollOnSearchChange [
	<gtExample>
	<return: #BlScripter>
	| aScripter aResultsList aViewport |
	aScripter := self spotterElementWithOverflowingResults.
	#(3 4 5 6 8)
		do: [ :anIndex | 
			self
				navigateToResult: anIndex
				with: BlKeyCombination arrowDown
				in: aScripter ].
	aResultsList := self resultsListIn: aScripter.
	aViewport := aResultsList childNamed: #scrollable.
	self assert: aViewport computeVerticalScrollOffset > 0.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Change the search query while the scroll is active';
				onBreadthFirstChildOfClass: GtStreamingSpotterSearchField;
				block: [ :aField | 
					self fireShortcut: BlKeyCombination arrowDown on: aField.
					aScripter pulse.
					self assert: aViewport scrollState equals: #settling.
					aScripter element spotter currentStep searchQuery: '1'.
					self assert: aViewport scrollState equals: #idle ] ].
	aScripter wait
		forCondition: [ aResultsList maxSelectionIndex = 12
					and: [ aResultsList selectedItems anySatisfy: [ :each | each item = 1 ] ] ]
			pulseDuring: 2 seconds;
		play.
	self waitForVisibleResult: 2 in: aScripter.
	self assert: aViewport computeVerticalScrollOffset equals: 0.
	^ aScripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnCategorySample [
	<gtExample>
	<return: #BlScripter>
	^ self spotterElementOnStart: GtSpotterStartCategorySample new
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnCategorySampleActOnFirstCategory [
	<gtExample>
	<return: #BlScripter>
	| scripter actOnEvents actOn actOnHandler |
	scripter := self spotterElementOnCategorySample.

	actOnEvents := OrderedCollection new.
	actOnHandler := GtSpotterByScripterExamplesActOnHandler new
			actOnEvents: actOnEvents.

	scripter element spotter announcer weak
		when: GtSpotterCategoryActOn
		send: #onActed:
		to: actOnHandler.

	scripter mouseMoveOverStep: [ :s | s id: GtSpotterCategoryElementId index: 1 ].

	scripter
		mouseMoveOverStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 1;
				id: GtSpotterCategoryActOnButtonId ].

	scripter
		clickStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 1;
				id: GtSpotterCategoryActOnButtonId ].

	self assert: actOnEvents size equals: 1.

	actOn := actOnEvents first.

	self assert: actOn isActedUpon equals: true.
	self assert: actOn spotterSearch title equals: 'Send category items'.
	self assert: actOn spotterStep equals: scripter element spotter steps first.

	self assert: actOn rawCategory searchQuery equals: ''.

	self
		assert: actOn objectToSend class
		equals: GtSpotterStartCategorySample.
	self
		assert: actOn objectToSend items toArray wait
		equals: (0 to: 100).

	self assert: actOn toolToSend class equals: GtInspectorTool.
	self assert: actOn toolToSend object class equals: GtSpotterStartCategorySample.

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnCategorySampleActOnSecondCategory [
	<gtExample>
	<return: #BlScripter>
	| scripter actOnEvents actOn actOnHandler |
	scripter := self spotterElementOnCategorySample.

	actOnEvents := OrderedCollection new.
	actOnHandler := GtSpotterByScripterExamplesActOnHandler new
			actOnEvents: actOnEvents.

	scripter element spotter announcer weak
		when: GtSpotterCategoryActOn
		send: #onActed:
		to: actOnHandler.

	scripter mouseMoveOverStep: [ :s | s id: GtSpotterCategoryElementId index: 2 ].

	scripter
		mouseMoveOverStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 2;
				id: GtSpotterCategoryActOnButtonId ].

	scripter
		clickStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 2;
				id: GtSpotterCategoryActOnButtonId ].

	self assert: actOnEvents size equals: 1.

	actOn := actOnEvents first.

	self assert: actOn isActedUpon equals: true.
	self assert: actOn spotterSearch title equals: 'Send category tool items'.
	self assert: actOn spotterStep equals: scripter element spotter steps first.

	self assert: actOn rawCategory searchQuery equals: ''.

	self
		assert: actOn objectToSend class
		equals: GtSpotterCategory.
	self
		assert: actOn objectToSend items toArray wait
		equals: (0 to: 100).

	self assert: actOn toolToSend class equals: GtInspectorTool.
	self assert: actOn toolToSend object class equals: GtSpotterStartCategorySample.

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnCategorySampleDiveInFirstCategory [
	<gtExample>
	<return: #BlScripter>
	| scripter actOnEvents actOn actOnHandler |
	scripter := self spotterElementOnCategorySample.

	actOnEvents := OrderedCollection new.
	actOnHandler := GtSpotterByScripterExamplesActOnHandler new
			actOnEvents: actOnEvents.

	scripter element spotter announcer weak
		when: GtSpotterCategoryActOn
		send: #onActed:
		to: actOnHandler.

	scripter typeStep: [ :s | s text: '5' ].

	scripter mouseMoveOverStep: [ :s | s id: GtSpotterCategoryElementId index: 1 ].

	scripter
		mouseMoveOverStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 1;
				id: GtSpotterCategoryDiveInButtonId ].

	scripter
		clickStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 1;
				id: GtSpotterCategoryDiveInButtonId ].

	scripter typeStep: [ :s | s text: '7' ].

	scripter
		mouseMoveOverStep: [ :s | 
			s
				id: GtStreamingSpotterStepElementId index: 2;
				id: GtSpotterCategoryElementId index: 1 ].

	scripter
		mouseMoveOverStep: [ :s | 
			s
				id: GtStreamingSpotterStepElementId index: 2;
				id: GtSpotterCategoryElementId index: 1;
				id: GtSpotterCategoryActOnButtonId ].

	scripter
		clickStep: [ :s | 
			s
				id: GtStreamingSpotterStepElementId index: 2;
				id: GtSpotterCategoryElementId index: 1;
				id: GtSpotterCategoryActOnButtonId ].

	self assert: actOnEvents size equals: 1.

	actOn := actOnEvents first.

	self assert: actOn isActedUpon equals: true.
	self assert: actOn spotterSearch title equals: 'Send category items'.
	self assert: actOn spotterStep equals: scripter element spotter steps second.

	self assert: actOn rawCategory searchQuery equals: '7'.

	self assert: actOn objectToSend class equals: GtSpotterStartCategorySample.
	self assert: actOn objectToSend items toArray wait equals: #(57 75).

	self assert: actOn toolToSend class equals: GtInspectorTool.
	self assert: actOn toolToSend object class equals: GtSpotterStartCategorySample.

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnCategorySampleDiveInSecondCategory [
	<gtExample>
	<return: #BlScripter>
	| scripter actOnEvents actOn actOnHandler |
	scripter := self spotterElementOnCategorySample.

	actOnEvents := OrderedCollection new.
	actOnHandler := GtSpotterByScripterExamplesActOnHandler new
			actOnEvents: actOnEvents.

	scripter element spotter announcer weak
		when: GtSpotterCategoryActOn
		send: #onActed:
		to: actOnHandler.

	scripter typeStep: [ :s | s text: '5' ].

	scripter mouseMoveOverStep: [ :s | s id: GtSpotterCategoryElementId index: 2 ].

	scripter
		mouseMoveOverStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 2;
				id: GtSpotterCategoryDiveInButtonId ].

	scripter
		clickStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 2;
				id: GtSpotterCategoryDiveInButtonId ].

	scripter typeStep: [ :s | s text: '7' ].

	scripter
		mouseMoveOverStep: [ :s | 
			s
				id: GtStreamingSpotterStepElementId index: 2;
				id: GtSpotterCategoryElementId index: 1 ].

	scripter
		mouseMoveOverStep: [ :s | 
			s
				id: GtStreamingSpotterStepElementId index: 2;
				id: GtSpotterCategoryElementId index: 1;
				id: GtSpotterCategoryActOnButtonId ].

	scripter
		clickStep: [ :s | 
			s
				id: GtStreamingSpotterStepElementId index: 2;
				id: GtSpotterCategoryElementId index: 1;
				id: GtSpotterCategoryActOnButtonId ].

	self assert: actOnEvents size equals: 1.

	actOn := actOnEvents first.

	self assert: actOn isActedUpon equals: true.
	self assert: actOn spotterSearch title equals: 'Send category tool items'.
	self assert: actOn spotterStep equals: scripter element spotter steps second.

	self assert: actOn rawCategory searchQuery equals: '7'.

	self assert: actOn objectToSend class equals: GtSpotterCategory.
	self assert: actOn objectToSend items toArray wait equals: #(57 75).

	self assert: actOn toolToSend class equals: GtInspectorTool.
	self assert: actOn toolToSend object class equals: GtSpotterStartCategorySample.

	^ scripter
]

{ #category : #examples }
GtSpotterByScripterExamples >> spotterElementOnCategorySampleRestoresSearchQuery [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self spotterElementOnCategorySample.
	scripter typeStep: [ :aStep | aStep text: '5' ].
	scripter
		shortcutStep: [ :aStep | 
			aStep
				label: 'Dive into the selected category';
				combination: BlKeyCombination primaryShiftArrowRight ].
	self
		assertSearchQuery: ''
		ghostVisible: true
		in: scripter.
	scripter
		clickStep: [ :aStep | 
			aStep
				label: 'Return to the first step using the breadcrumb';
				// GtStreamingSpotterBreadcrumb;
				on: BrButton index: 1 ].
	self
		assertSearchQuery: '5'
		ghostVisible: false
		in: scripter.
	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStart [
	<gtExample>
	<return: #BlScripter>
	^ self spotterElementOnStart: GtWorldSpotterSearchStart new
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStart: aStartObject [
	<gtExample>
	| spotter spotterElement scripter |
	
	spotter := self spotterOnStart: aStartObject.
	spotterElement := GtStreamingSpotterElement new spotter: spotter.
	scripter := self scripter.
	scripter element: spotterElement.

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStartSample [
	<gtExample>
	<return: #BlScripter>
	^ self spotterElementOnStart: GtSpotterStartSample new
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStartSampleActOnFirstCandidate [
	<gtExample>
	<return: #BlScripter>
	| scripter actOnEvents actOn actOnHandler |
	scripter := self spotterElementOnStartSample.

	actOnEvents := OrderedCollection new.
	actOnHandler := GtSpotterByScripterExamplesActOnHandler new
			actOnEvents: actOnEvents.

	scripter element spotter announcer weak
		when: GtSpotterObjectActOn
		send: #onActed:
		to: actOnHandler.

	scripter mouseMoveOverStep: [ :s | s id: GtSpotterCandidateElementId index: 1 ].

	scripter
		mouseMoveOverStep: [ :s | 
			s
				id: GtSpotterCandidateElementId index: 1;
				id: GtSpotterCandidateActOnButtonId ].

	scripter
		clickStep: [ :s | 
			s
				id: GtSpotterCandidateElementId index: 1;
				id: GtSpotterCandidateActOnButtonId ].

	self assert: actOnEvents size equals: 1.

	actOn := actOnEvents first.

	self assert: actOn isActedUpon equals: true.
	self assert: actOn spotterSearch title equals: 'Priority 10'.
	self assert: actOn spotterStep equals: scripter element spotter steps first.
	self assert: actOn rawObject equals: 10.

	self
		assert: actOn objectToSend
		equals: {10.
				scripter element spotter steps first.
				actOn spotterSearch}.	"raw object"	"step"	"search"
	self assert: actOn toolToSend class equals: GtInspectorTool.
	self
		assert: actOn toolToSend object
		equals: {actOn spotterSearch.
				scripter element spotter steps first.
				10.
				{10.
					scripter element spotter steps first.
					actOn spotterSearch}}.	"search"	"step"	"raw object"	"object to send"

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStartSampleActOnFirstCategory [
	<gtExample>
	<return: #BlScripter>
	| scripter actOnEvents actOn actOnHandler |
	scripter := self spotterElementOnStartSample.

	actOnEvents := OrderedCollection new.
	actOnHandler := GtSpotterByScripterExamplesActOnHandler new
			actOnEvents: actOnEvents.

	scripter element spotter announcer weak
		when: GtSpotterCategoryActOn
		send: #onActed:
		to: actOnHandler.

	scripter mouseMoveOverStep: [ :s | s id: GtSpotterCategoryElementId index: 1 ].

	scripter
		mouseMoveOverStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 1;
				id: GtSpotterCategoryActOnButtonId ].

	scripter
		clickStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 1;
				id: GtSpotterCategoryActOnButtonId ].

	self assert: actOnEvents size equals: 1.

	actOn := actOnEvents first.

	self assert: actOn isActedUpon equals: true.
	self assert: actOn spotterSearch title equals: 'Priority 10'.
	self assert: actOn spotterStep equals: scripter element spotter steps first.

	self assert: actOn rawCategory searchQuery equals: ''.

	self
		assert: actOn objectToSend
		equals: {actOn rawCategory.
				scripter element spotter steps first.
				actOn spotterSearch}.	"raw category"	"step"	"search"

	self assert: actOn toolToSend class equals: GtInspectorTool.
	self
		assert: actOn toolToSend object
		equals: {actOn spotterSearch.
				scripter element spotter steps first.
				actOn rawCategory.
				{actOn rawCategory.
					scripter element spotter steps first.
					actOn spotterSearch}}.	"search"	"step"	"raw category"	"category to send"

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStartSampleActOnSecondCandidateWithDefaultObjectActOn [
	<gtExample>
	<return: #BlScripter>
	| scripter actOnEvents actOn actOnHandler |
	scripter := self spotterElementOnStartSample.

	actOnEvents := OrderedCollection new.
	actOnHandler := GtSpotterByScripterExamplesActOnHandler new
			actOnEvents: actOnEvents.

	scripter element spotter announcer weak
		when: GtSpotterObjectActOn
		send: #onActed:
		to: actOnHandler.

	scripter mouseMoveOverStep: [ :s | s id: GtSpotterCandidateElementId index: 2 ].

	scripter
		mouseMoveOverStep: [ :s | 
			s
				id: GtSpotterCandidateElementId index: 2;
				id: GtSpotterCandidateActOnButtonId ].

	scripter
		clickStep: [ :s | 
			s
				id: GtSpotterCandidateElementId index: 2;
				id: GtSpotterCandidateActOnButtonId ].

	self assert: actOnEvents size equals: 1.

	actOn := actOnEvents first.

	self assert: actOn isActedUpon equals: true.
	self assert: actOn spotterSearch title equals: 'Priority 20'.
	self assert: actOn spotterStep equals: scripter element spotter steps first.
	self assert: actOn rawObject equals: 20.
	self assert: actOn objectToSend equals: 20.
	self assert: actOn toolToSend class equals: GtInspectorTool.
	self assert: actOn toolToSend object equals: 20.

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStartSampleActOnSecondCategoryWithDefaultCategoryActOn [
	<gtExample>
	<return: #BlScripter>
	| scripter actOnEvents actOn actOnHandler |
	scripter := self spotterElementOnStartSample.

	actOnEvents := OrderedCollection new.
	actOnHandler := GtSpotterByScripterExamplesActOnHandler new
			actOnEvents: actOnEvents.

	scripter element spotter announcer weak
		when: GtSpotterCategoryActOn
		send: #onActed:
		to: actOnHandler.

	scripter mouseMoveOverStep: [ :s | s id: GtSpotterCategoryElementId index: 2 ].

	scripter
		mouseMoveOverStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 2;
				id: GtSpotterCategoryActOnButtonId ].

	scripter
		clickStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 2;
				id: GtSpotterCategoryActOnButtonId ].

	self assert: actOnEvents size equals: 1.

	actOn := actOnEvents first.

	self assert: actOn isActedUpon equals: true.
	self assert: actOn spotterSearch title equals: 'Priority 20'.
	self assert: actOn spotterStep equals: scripter element spotter steps first.
	self assert: actOn rawCategory searchQuery equals: ''.
	self assert: actOn objectToSend equals: actOn rawCategory.
	self assert: actOn toolToSend class equals: GtInspectorTool.
	self assert: actOn toolToSend object equals: actOn rawCategory.

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStartSampleCheckCandidates [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self spotterElementOnStartSample.

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCandidateElementId index: 1;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ] equals: '10' ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCandidateElementId index: 2;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ] equals: '20' ].

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStartSampleCheckCategories [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self spotterElementOnStartSample.

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 1;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ] equals: 'Priority 10 (1 / 1)' ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 2;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ] equals: 'Priority 20 (2 / 2)' ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 3;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ] equals: 'Priority 30 (3 / 3)' ].

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStartSampleCheckSelection [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self spotterElementOnStartSample.

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCandidateElementId index: 1;
				satisfies: [ :aCandidate | aCandidate states hasState: BlElementState selected ] ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCandidateElementId index: 1;
				value: [ :aCandidate | aCandidate background ]
					equals: [ :aCandidate | aCandidate theme item selectedColor asBlBackground ] ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCandidateElementId index: 2;
				satisfies: [ :aCandidate | (aCandidate states hasState: BlElementState selected) not ] ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCandidateElementId index: 2;
				value: [ :aCandidate | aCandidate background ]
					equals: [ :aCandidate | aCandidate theme item deselectedColor asBlBackground ] ].

	^ scripter
]

{ #category : #examples }
GtSpotterByScripterExamples >> spotterElementOnStartSearchHintFollowsQuery [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self spotterElementOnStartSample.
	self
		assertSearchQuery: ''
		ghostVisible: true
		in: scripter.
	scripter typeStep: [ :aStep | aStep text: '2' ].
	self
		assertSearchQuery: '2'
		ghostVisible: false
		in: scripter.
	scripter keyPressStep: [ :aStep | aStep key: BlKeyboardKey backspace ].
	self
		assertSearchQuery: ''
		ghostVisible: true
		in: scripter.
	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStartWithAPIHasPreview [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self spotterElementOnStart: GtSpotterStartWithAPI new.

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCandidateElementId index: 1;
				satisfies: [ :aCandidate | aCandidate states hasState: BlElementState selected ] ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterPreviewElementId index: 1;
				satisfies: [ :aPreviewElement | aPreviewElement children size = 2 ] ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterPreviewElementId index: 1;
				on: BrLabel index: 1;
				satisfies: [ :aLabel | aLabel text asString = 'true' ] ].

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStartWithExceptionInItemName [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self
			spotterElementOnStart: GtSpotterStartWithExceptionInItemName new.

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCandidateElementId index: 3;
				// GtSpotterBrokenSearchElementId;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ] equals: 'ZeroDivide' ].

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStartWithExceptionsInSearch [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self spotterElementOnStart: GtSpotterStartWithExceptionInSearch new.

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 1;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ] equals: 'Untitled (1 / 1)' ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterBrokenSearchElementId index: 1;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ]
					equals: [ AssertionFailure name asString , ': ' , GtSpotterStartWithExceptionInSearch name ] ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 2;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ]
					equals: 'Search with error (1 / 1)' ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterBrokenSearchElementId index: 2;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ]
					equals: [ AssertionFailure name asString , ': ' , GtSpotterStartWithExceptionInSearch name ] ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 3;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ]
					equals: 'Search without return (1 / 1)' ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterBrokenSearchElementId index: 3;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ]
					equals: [ GtSpotterSearchWrongReturnError name asString ] ].

	^ scripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterElementOnStartWithNilItems [
	<gtExample>
	<return: #BlScripter>
	| scripter |
	scripter := self spotterElementOnStart: GtSpotterStartWithNilItems new.

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterCategoryElementId index: 1;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ] equals: 'Nil items (1 / 1)' ].

	scripter
		assertStep: [ :s | 
			s
				id: GtSpotterBrokenSearchElementId index: 1;
				// BrLabel;
				value: [ :aLabel | aLabel text asString ]
					equals: '#asAsyncStream was sent to nil' ].

	^ scripter
]

{ #category : #examples }
GtSpotterByScripterExamples >> spotterElementWithOverflowingResults [
	<gtExample>
	<return: #BlScripter>
	| aScripter aResultsList |
	aScripter := self scripter.
	aScripter extent: 500 @ 175.
	aScripter
		element: (GtStreamingSpotterElement new
				spotter: (self spotterOnStart: GtSpotterStartCategorySample new)).
	aResultsList := self resultsListIn: aScripter.
	aScripter wait
		forCondition: [ aResultsList maxSelectionIndex = 12 ] pulseDuring: 2 seconds;
		play.
	^ aScripter
]

{ #category : #examples }
GtSpotterByScripterExamples >> spotterKeepsSelectionVisibleWhileArrowsRepeat [
	<gtExample>
	<return: #BlScripter>
	| aScripter aFrameClock |
	aScripter := self spotterElementWithOverflowingResults.
	aFrameClock := BlTime simulated.
	self
		holdArrowKey: BlKeyboardKey arrowDown
		visiting: #(4 5 6 8 9 10 11 12 12)
		in: aScripter
		usingClock: aFrameClock.
	self
		holdArrowKey: BlKeyboardKey arrowUp
		visiting: #(10 9 8 6 5 4 3 2 2)
		in: aScripter
		usingClock: aFrameClock.
	^ aScripter
]

{ #category : #accessing }
GtSpotterByScripterExamples >> spotterOnStart: aStartObject [
	<gtExample>

	^ GtSpotter on: aStartObject
]

{ #category : #examples }
GtSpotterByScripterExamples >> spotterRevealsVirtualizedKeyboardSelectionAfterDelayedFrame [
	<gtExample>
	<return: #BlScripter>
	| aScripter aResultsList aViewport someScrollDistances someFrameLengths |
	aScripter := self spotterElementWithOverflowingResults.
	aResultsList := self resultsListIn: aScripter.
	aViewport := aResultsList childNamed: #scrollable.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Place the selection below the viewport';
				block: [ aResultsList selectOne: 6 ] ].
	self assert: aViewport computeVerticalScrollOffset equals: 0.
	self assert: (aViewport layout childAtPosition: 8) isNil.

	someFrameLengths := {80 milliSeconds}
			, (Array new: 24 withAll: 16 milliSeconds).
	someScrollDistances := self
			sampleDownArrowToResult: 8
			in: aScripter
			withFrameLengths: someFrameLengths.
	self assert: someScrollDistances last > someScrollDistances first.
	someScrollDistances allButFirst
		with: someScrollDistances allButLast
		do: [ :aDistance :aPreviousDistance | self assert: aDistance >= aPreviousDistance ].
	^ aScripter
]

{ #category : #examples }
GtSpotterByScripterExamples >> spotterScrollsToKeyboardSelection [
	<gtExample>
	<return: #BlScripter>
	| aScripter aViewport aScrollStates anOffset |
	aScripter := self spotterElementWithOverflowingResults.
	aViewport := (self resultsListIn: aScripter) childNamed: #scrollable.
	aScrollStates := OrderedCollection new.
	aViewport
		when: BlInfiniteScrollChangedEvent
		do: [ :anEvent | aScrollStates add: anEvent scrollState ].
	anOffset := aViewport computeVerticalScrollOffset.
	self
		navigateToResult: 2
		with: BlKeyCombination arrowUp
		in: aScripter.
	self
		navigateToResult: 3
		with: BlKeyCombination arrowDown
		in: aScripter.
	self assert: aViewport computeVerticalScrollOffset equals: anOffset.
	self assert: (aScrollStates includes: #settling) not.

	#(4 5 6)
		do: [ :anIndex | 
			self
				navigateToResult: anIndex
				with: BlKeyCombination arrowDown
				in: aScripter ].
	self assert: (self isResultAt: 8 fullyVisibleIn: aViewport) not.
	anOffset := aViewport computeVerticalScrollOffset.
	aScrollStates removeAll.
	self
		navigateToResult: 8
		with: BlKeyCombination arrowDown
		in: aScripter.
	self assert: (aScrollStates includes: #settling).
	self assert: aViewport computeVerticalScrollOffset > anOffset.

	self
		navigateToResult: 6
		with: BlKeyCombination arrowUp
		in: aScripter.
	anOffset := aViewport computeVerticalScrollOffset.
	aScrollStates removeAll.
	self
		navigateToResult: 5
		with: BlKeyCombination arrowUp
		in: aScripter.
	self assert: (aScrollStates includes: #settling).
	self assert: aViewport computeVerticalScrollOffset < anOffset.
	^ aScripter
]

{ #category : #examples }
GtSpotterByScripterExamples >> spotterWheelInterruptsKeyboardScroll [
	<gtExample>
	<return: #BlScripter>
	| aScripter aResultsList aViewport anOffset |
	aScripter := self spotterElementWithOverflowingResults.
	#(3 4)
		do: [ :anIndex | 
			self
				navigateToResult: anIndex
				with: BlKeyCombination arrowDown
				in: aScripter ].
	aResultsList := self resultsListIn: aScripter.
	aViewport := aResultsList childNamed: #scrollable.
	anOffset := aViewport computeVerticalScrollOffset.
	self assert: anOffset > 0.
	aScripter
		doStep: [ :aStep | 
			aStep
				label: 'Scroll up with the wheel while the keyboard seeks a lower result';
				onBreadthFirstChildOfClass: GtStreamingSpotterSearchField;
				block: [ :aField | 
					7 timesRepeat: [ self fireShortcut: BlKeyCombination arrowDown on: aField ].
					aScripter pulse.
					self assert: aResultsList selectedIndices equals: #(12).
					self assert: aViewport smoothScroller isNotNil.
					BlSpace simulateMouseWheelOn: aViewport by: 0 @ 6.
					self assert: aViewport smoothScroller isNil ] ].
	aScripter wait
		forCondition: [ aViewport scrollState = #idle
					and: [ aViewport computeVerticalScrollOffset < anOffset ] ]
			pulseDuring: 2 seconds;
		label: 'Wait until the wheel scrolls toward the top';
		play.
	self assert: aResultsList selectedIndices equals: #(12).
	^ aScripter
]

{ #category : #private }
GtSpotterByScripterExamples >> waitForVisibleResult: anIndex in: aScripter [
	| aResultsList aViewport |
	aResultsList := self resultsListIn: aScripter.
	aViewport := aResultsList childNamed: #scrollable.
	aScripter wait
		forCondition: [ aResultsList selectedIndices = {anIndex}
					and: [ aViewport scrollState ~= #settling
							and: [ self isResultAt: anIndex fullyVisibleIn: aViewport ] ] ]
			pulseDuring: 2 seconds;
		label: ('Wait until selected result {1} is fully visible' format: {anIndex});
		play
]
