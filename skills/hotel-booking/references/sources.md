# Search every hotel source

<!-- non-cvm-only:start -->
- Use this guide for a stay request once the destination, dates, rooms and guests are settled, as [hotel comparison](hotels.md) describes. It covers choosing the sources, the step that runs them, the connectors' cards and the Google Hotels follow-up.

## Plan the sources

- Confirm the lodging connectors this session has with one `muse.connector_search` for hotels, and read each one's doc before running it. Choose from them for this stay:
  - every lodging connector that covers the destination and the stay: Expedia in the United States and Puerto Rico, Duffel's hotel stays where its doc lists them, Agoda wherever it is available, and ALL Accor for Accor's hotels. A connector that covers part of the request, such as Agoda for one room of a multi-room stay, still runs for that part.
<!-- google-hotels-beside-connectors-only:start -->
  - the Google Hotels read beside them, whatever they are, as [Google Hotels read](google-hotels-read.md) describes. It lists hotels and sellers no connector has, the property's own site among them, and the connectors' cards show as soon as they return, so it delays nothing. Leave it out only when the user asked for one connector's results alone, when the stay has more than one room, or when no browser is available.
<!-- google-hotels-beside-connectors-only:end -->
<!-- google-hotels-beside-connectors-off-only:start -->
  - the Google Hotels read, as [Google Hotels read](google-hotels-read.md) describes, only where no connector covers the stay: none of this session's lodging connectors searches the destination, or every one that ran returned nothing or failed. Where a connector covers the stay, its cards are the search, and Google Hotels stays out of it unless the user asks for it. Leave the read out as well when the stay has more than one room or when no browser is available.
<!-- google-hotels-beside-connectors-off-only:end -->

- Settle the stay's currency before searching: the currency the user named, else the currency of the country they book from. Every source that takes a currency gets it, and totals are compared only in it.

- Give every source the same stay: the destination as the user named it, check-in and check-out, each room's adults and each child's exact age.

## Run the sources at once

- Run the chosen connector searches in one `exec` call, each in the background into its own file with a `timeout` of 75 seconds, then `wait`, so the slowest source bounds the wait once. Each source's search command, flags and output file come from its connector doc, and the pattern is the same for all of them. Write the files into one directory for the stay under `~/workspace/travel/`, created first with `mkdir -p`: the cards, the comparison and the booking read them in later turns, and `/tmp` can lose them between turns.
<!-- trip-plan-flow-only:start -->
- With the trip flow in play (the trip table posted for this trip, as [the trip plan](/opt/muse/assets/booking/references/trip-plan.md) describes), run those searches as one `exec` with `background: true` instead, each into its own file with the same `timeout`, then `wait` inside that command: the runtime hands you the result as a handoff when it finishes, so poll nothing and end the turn once the table's stay row reads Searching. A hotel request on its own has no table yet and runs the searches as above.
<!-- trip-plan-flow-only:end -->

<!-- google-hotels-beside-connectors-only:start -->
- Start the Google Hotels browser task in that same step, so nothing waits for it.
<!-- google-hotels-beside-connectors-only:end -->
<!-- google-hotels-beside-connectors-off-only:start -->
- Where no connector covers the stay, the Google Hotels browser task is the search: start it in this step. Where one does, the step runs the connectors alone.
<!-- google-hotels-beside-connectors-off-only:end -->

```sh
mkdir -p ~/workspace/travel/lisbon
timeout 75 FIRST_SOURCE_SEARCH_COMMAND > ~/workspace/travel/lisbon/lisbon-first.json 2> ~/workspace/travel/lisbon/lisbon-first.txt &
timeout 75 SECOND_SOURCE_SEARCH_COMMAND > ~/workspace/travel/lisbon/lisbon-second.json 2> ~/workspace/travel/lisbon/lisbon-second.txt &
wait
```

- One search per source per request. A source that fails, times out, is rate limited or finds nothing is left out and noted in the reply, and that one attempt is its share of the search: a retry loop, a changed query to get around a limit, or its website in place of a refused call would spend the user's time on a source that has answered. Each source's own docs say how its failures read.

- Keep every source file, and the merged file below, unchanged until the cards exist: the cards read the connector files through the merged file, and the comparison reads them as saved.

## Show the connectors' cards

- Read the files with one `hotels list` call rather than by hand: `/opt/hatch/bin/hotels list --source expedia=~/workspace/travel/nyc/nyc-expedia.json --source agoda=~/workspace/travel/nyc/nyc-agoda.json` prints one line per hotel from each file, with its id, stay total, cancellation, room, address, stars and rating, in the file's order. Pick the cards from those lines.

<!-- expedia-hotel-merge-off-only:start -->
- Expedia's hotels are their own card list: show its qualifying hotels as native hotel cards with `travel.create_hotel_results_widget` from its unchanged search file, as its doc describes, with up to four `hotel_ids` chosen for this stay, each hotel there for a reason, as [hotel comparison](hotels.md) ranks them. Where Expedia is available it is the lodging connector, so its list is the search's.

<!-- expedia-hotel-merge-off-only:end -->
- <!-- expedia-hotel-merge-off-only:start -->The other connectors' hotels share one card list. When two or more of them returned qualifying hotels<!-- expedia-hotel-merge-off-only:end --><!-- expedia-hotel-merge-only:start -->The connectors' hotels share one card list, Expedia's among them. When two or more connectors returned qualifying hotels<!-- expedia-hotel-merge-only:end -->, merge their unchanged files with `hotels merge`, naming each by its connector id, with the stay's currency, and write the merged file with `--out`; add `--free-cancellation` when the user asked for free cancellation, so an offer that is free to cancel stands for a hotel over a cheaper one that isn't. When one connector alone returned hotels, in one file, show its own file as its doc describes, since its own list keeps that connector's See all and there is nothing to merge. Its several files for the stay merge as below:

```sh
/opt/hatch/bin/hotels merge --source duffel=~/workspace/travel/lisbon/lisbon-duffel.json --source agoda=~/workspace/travel/lisbon/lisbon-agoda.json --currency EUR --out ~/workspace/travel/lisbon/lisbon-hotels.json
```

- A connector with several files for this stay from one request (a hotel the user named priced on its own, beside the area search) is one source: pass each file under its id, the file for the hotel the user named first, beside the other connectors' files or alone, as `--source agoda=~/workspace/travel/lisbon/lisbon-agoda-ritz.json --source agoda=~/workspace/travel/lisbon/lisbon-agoda.json`. The list holds each hotel once, from the first file that has it, so the dedicated search's offer stands for the hotel the user asked about. A fresh search of the same stay replaces the earlier file instead of joining it.

- A hotel that more than one connector sells appears once in the merged list: the offer that books in chat stands for it when it costs about the same (at most the larger of 15 in the stay's currency or 3% more than the cheapest), else the cheapest, and the other connector's offer is under `also`. `lines` rank the hotels cheapest first in the stay's currency and say where each books; a total in another currency is flagged, never converted. Choose up to four hotels for this stay from those lines, as [hotel comparison](hotels.md) ranks them, and show them as one card list with `travel.create_hotel_results_widget`: `path` the merged file, `hotel_ids` their `hotel_id` values, the standing offer's, since an `also` offer's id shows the same card with the standing offer's terms (the tool's answer says so under `hotels_replaced`). The tool's answer lists each card's connector, for your follow-ups, and whether it books in chat or on the seller's site. When it answers that a connector's hotels can't be cards, it names the reason: merge the other connectors' files without that connector, and show its hotels the way its doc gives for that reason, such as Agoda's rows as hotel rows in `widget.create_list_widget`.

- When no hotel meets a limit the user set, such as a nightly budget, still show the closest few as cards from the connector that came nearest, and say in the paragraph that none met the limit and by how much the closest misses it. The user asked to see what the search found, and the cards are where they compare and book. A text list of links is for a client without cards.

- Create the lists in the main conversation and reply with one message: the lists first, then one short paragraph that recommends a stay and says why it fits this user, with the main tradeoff of one or two alternatives in a clause each. Don't introduce a list by its connector or name a connector in the message, whatever the list: Expedia's, a merged list, or one connector's list shown from its own file. The cards carry their own branding where a provider is named, and the user compares and books from the cards. The connector ids in the tool's `hotels_shown` answer are for your own follow-ups, not for the reply. Where it matters to the recommendation, say that a stay books here in chat or on the seller's site, as that answer's `books` says, without naming the connector. Notes the sources' docs require, such as a failed source or hotels left out, follow in the same message.
<!-- trip-plan-flow-only:start -->

- With the trip flow in play, the trip table opens that message, its stay row at Options with your suggestion, then the hotel cards, then the paragraph last. When the user picks, the table is posted again first, its row Picked with the hotel, its dates and price, your acknowledgement under it, and the same message asks whether to go on to the flights or book the hotel now, or, when both are picked, to book both now before the rates move. A tap on a hotel card's Book row is a booking request, not a pick: start the booking and leave that question out. A booking the user chooses runs in the background behind its approval card, and the next question with chips waits for the approval's decision, because the standalone web and Mac clients send no chat text while the card waits. The order is the one the user set: when the flight was asked for before the stay and is not yet picked or skipped, hold the cards, keep the stay row Searching with a next step that says it waits for the flight, and show them when that flight is settled; when the stay was asked for first, show the cards first and the flights take their turn after ([the trip plan](/opt/muse/assets/booking/references/trip-plan.md)). A stay the user asked for on its own waits for nothing. A stay asked for on its own has no table until its booking completes: then the confirmation reply opens with the trip's first table, the stay Booked with the reference, and asks once whether to find the flights ([the trip plan](/opt/muse/assets/booking/references/trip-plan.md), "After a direct booking").
<!-- trip-plan-flow-only:end -->
<!-- google-hotels-beside-connectors-only:start -->

- Let the user know, in whatever words fit, that Google Hotels is still being checked and that a message follows only when it finds a lower total for a shown hotel or a hotel worth adding.
<!-- google-hotels-beside-connectors-only:end -->
<!-- google-hotels-beside-connectors-off-only:start -->

- Where the Google Hotels read was the search, its cards are the list. Google Hotels stays out of the reply otherwise, unless the user asks for it.
<!-- google-hotels-beside-connectors-off-only:end -->

- Text before the lists splits the answer into separate messages. Before a slow search, follow the chat's acknowledgment guidance. When no reaction is available, a short note before the search starts does the same job.

## When Google Hotels reports

- Save the report, run `hotels compare` with every connector file behind a card list (the connectors' own files, not the merged file), and show its cards as one more list, as [Google Hotels read](google-hotels-read.md) describes. When the user chooses a stay before the read reports, go ahead with their choice. When the read then reports a lower total for that same hotel before they approve, bring it up in a sentence so they can choose.
<!-- non-cvm-only:end -->
