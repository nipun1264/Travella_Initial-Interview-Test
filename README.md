I used ChangeNotifier with Provider because the screen has one clear state owner: autocomplete suggestions, the active SSE subscription, and streamed results. Starting a new search cancels the previous subscription so results cannot mix.

The search endpoint is read as an SSE stream and each item frame is added to the list as it arrives. I included loading, empty, error/retry, and completed states.

I kept filters intentionally basic: dates, guests, and a manual price range. Images use Flutter’s standard network image widget, and pagination is not implemented.

With more time, I would add image caching, load-more support from pagination.next, more widget tests around search states, and more polished filtering controls.
