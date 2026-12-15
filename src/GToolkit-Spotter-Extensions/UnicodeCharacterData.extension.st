Extension { #name : #UnicodeCharacterData }

{ #category : #'*GToolkit-Spotter-Extensions' }
UnicodeCharacterData class >> gtSpotterUnicodeCharacterDatabaseFor: aSearch [
	<gtSearch>
	^ aSearch list
		priority: 10;
		title: 'Unicode character database';
		items: [ self database values sorted ];
		itemName: [ :each | each printString ];
		filterBySubstring
]
