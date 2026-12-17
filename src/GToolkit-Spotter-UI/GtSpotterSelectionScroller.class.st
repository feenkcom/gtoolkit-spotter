Class {
	#name : #GtSpotterSelectionScroller,
	#superclass : #BlInfiniteLinearSmoothScroller,
	#category : #'GToolkit-Spotter-UI-Elements'
}

{ #category : #initialization }
GtSpotterSelectionScroller >> initialize [
	super initialize.	"The flinger must keep the same pixel scroller when a seek hands off to the final reveal."
	linearInterpolator := decelerateInterpolator
]

{ #category : #scrolling }
GtSpotterSelectionScroller >> millisecondsPerInch [
	^ 75 milliSeconds
]

{ #category : #scrolling }
GtSpotterSelectionScroller >> onScrollBy: aPoint [
	self isRunning ifFalse: [ ^ self ].
	targetElement := self childAtPosition: self targetPosition.
	super onScrollBy: aPoint
]

{ #category : #scrolling }
GtSpotterSelectionScroller >> onTargetFound: anElement action: aScrollingAction [
	| aDistance aDuration |
	aDistance := (self calculateDeltaYToMakeVisible: anElement snap: SnapToAny)
			negated.
	aDistance isZero ifTrue: [ ^ infiniteElement scrollFlinger stop ].

	aDuration := (self calculateTimeForDeceleration: aDistance abs)
			max: 100 milliSeconds.
	aScrollingAction
		update: 0 @ aDistance
		duration: aDuration
		interpolator: decelerateInterpolator
]

{ #category : #scrolling }
GtSpotterSelectionScroller >> targetSeekScrollDistance [
	^ self layout height / (2 * self targetSeekExtraScrollRatio) max: 1
]
