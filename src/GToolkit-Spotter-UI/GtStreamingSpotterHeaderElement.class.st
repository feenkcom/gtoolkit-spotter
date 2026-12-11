Class {
	#name : #GtStreamingSpotterHeaderElement,
	#superclass : #BrVerticalPane,
	#traits : 'TGtWithSpotter',
	#classTraits : 'TGtWithSpotter classTrait',
	#instVars : [
		'searchField',
		'breadcrumb',
		'debugToolbar',
		'debugButton'
	],
	#category : #'GToolkit-Spotter-UI-Elements'
}

{ #category : #initialization }
GtStreamingSpotterHeaderElement >> initialize [
	super initialize.

	self
		hMatchParent;
		vFitContent;
		background: self theme default contentBackground;
		padding: (BlInsets
				top: 4
				left: 12
				bottom: 8
				right: 12).

	breadcrumb := GtStreamingSpotterBreadcrumb new.
	searchField := GtStreamingSpotterSearchField new
			vFitContent;
			hMatchParent.
	debugButton := BrButton new
			aptitude: BrGlamorousButtonWithIconCircularAptitude - BrGlamorousButtonExteriorAptitude
					+ BrGlamorousButtonFlatExteriorAptitude;
			beSmallSize;
			icon: BrGlamorousVectorIcons driller;
			label: 'Drill into Spotter';
			constraintsDo: [ :c | 
				c ignoreByLayout.
				c ignored horizontal alignRight.
				c ignored vertical alignCenter ];
			action: [ :aButton | GtInspector openOn: spotter from: aButton ].

	self
		addChildren: {BrFrame new
					hMatchParent;
					vFitContent;
					addChildren: {breadcrumb.
							debugButton}.
				searchField}
]

{ #category : #'api - spotter' }
GtStreamingSpotterHeaderElement >> onDebugModeChanged [
	spotter isDebugMode
		ifTrue: [ debugButton visibility: BlVisibility visible ]
		ifFalse: [ debugButton visibility: BlVisibility gone ]
]

{ #category : #'api - spotter' }
GtStreamingSpotterHeaderElement >> onSpotterChanged [
	"Is sent when a new spotter is assigned to the receiver.
	Note: #onSpotterChanged is sent before #subscribeToSpotter
	which means that if you perform any operation that triggers an announcement it will be ignored because the receiver
	didn't get a chance to subscribe to any announcement. Override #onPostSpotterChanged if you
	wish to perform an operation that requires an announcement, but keep in mind that this is not the most efficient way"
	<generatedFrom: #'TGtRobocoderWithObjectTraitTemplate>>#onObjectChangedTemplate'>
	
	searchField spotter: spotter.
	breadcrumb spotter: spotter.
	self onDebugModeChanged
]

{ #category : #accessing }
GtStreamingSpotterHeaderElement >> searchField [
	^ searchField
]

{ #category : #'api - spotter' }
GtStreamingSpotterHeaderElement >> subscribeToSpotter [
	"Is sent after a new spotter is assigned to the receiver.
	It is required to unsubscribe from the previously subscribed objects by implementing
	#unsubscribeFromSpotter if the receiver subscribes to them"
	<modelSubscriber: #spotter>
	<generatedFrom: #'TGtRobocoderWithObjectTraitTemplate>>#subscribeToObjectTemplate'>
	
	spotter when: GtSpotterDebugModeChanged send: #onDebugModeChanged to: self.
]

{ #category : #'api - spotter' }
GtStreamingSpotterHeaderElement >> unsubscribeFromSpotter [
	"Is sent before a new spotter is assigned to the receiver.
	Objects that subscribe to spotter are required to implement this method."
	<modelUnsubscriber: #spotter>
	<generatedFrom: #'TGtRobocoderWithObjectTraitTemplate>>#unsubscribeFromObjectTemplate'>
	
	spotter unsubscribe: self
]
