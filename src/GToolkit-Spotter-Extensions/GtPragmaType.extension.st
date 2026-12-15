Extension { #name : #GtPragmaType }

{ #category : #'*GToolkit-Spotter-Extensions' }
GtPragmaType >> gtSpotterPragmasFor: aSearch [
	<gtSearch>
	^ aSearch list
		priority: 40;
		title: 'Pragmas';
		items: [ self pragmas ];
		itemName: [ :pragma | pragma method printString , ' ' , pragma asString ];
		filterBySubstring
]

{ #category : #'*GToolkit-Spotter-Extensions' }
GtPragmaType >> gtSpotterUsersFor: aSearch [
	<gtSearch>

	^ aSearch list
		priority: 50;
		title: 'Users';
		items: [ self users ];
		filterBySubstring
]
