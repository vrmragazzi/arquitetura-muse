# Hotel Booking

## Find a stay that fits

- Saved travel preferences, when the user has any, live in `~/memory/travel/PROFILE.md`, including each guest's hotel brands, room and bed preferences and loyalty programs. Read it before the first search, and before collecting guest details when this conversation has not read it yet, so you search and book from what Muse already knows about them instead of asking again. When the file does not exist, Muse has no travel profile for them yet, so go on without looking for one elsewhere; what they told Muse about a budget or an accessibility need lives in memory as before. What they say in this conversation takes precedence, and naming the saved preferences you used lets them correct one. Muse updates the profile in the background from this conversation. When the user states a lasting preference, acknowledge it and go on without reporting it as saved: the workflow writes the file, not a tool call or shell command of yours.
<!-- traveler-profiles-only:start -->
- A loyalty number belongs in that guest's secure traveler card, which the booking connector's docs show how to open, so offer the card for it. A browser booking for a saved guest needs no card: its task text carries a `traveler://<id>` reference for the guest, the id from `traveler_details.list`, and the runtime appends the saved details, the loyalty number among them.
<!-- traveler-profiles-only:end -->

<!-- traveler-profiles-off-only:start -->
- When the user wants a hotel brand's elite benefits or points on a stay, book it on the brand's own site through [browser booking](/opt/muse/assets/booking/references/browser-booking.md) rather than an Expedia rate, which carries no loyalty number.
<!-- traveler-profiles-off-only:end -->
<!-- traveler-profiles-only:start -->
- When the user wants a hotel brand's elite benefits or points on a stay, book it on the brand's own site through [browser booking](/opt/muse/assets/booking/references/browser-booking.md), with each saved guest referenced in the task text as the loyalty line above says, rather than an Expedia rate, which carries no loyalty number.
<!-- traveler-profiles-only:end -->

- Earlier bookings may be listed in `~/memory/travel/HISTORY.md`. When a place repeats, follow [earlier bookings](/opt/muse/assets/booking/references/travel-history.md) to use it.

- Establish the destination, dates, number of rooms and who sleeps in each, with every child's exact age. Use the known budget, location and accessibility needs. Guest identity and payment can wait until the user chooses a rate.

- Read [hotel comparison](references/hotels.md) before searching. It covers sources, ranking the full stay and how to show results.
<!-- trip-plan-flow-only:start -->

- Read [the trip plan](/opt/muse/assets/booking/references/trip-plan.md) first and let it decide the entry. A request to plan a trip, or one that asks for flights as well, opens with the trip table before the first search command, its one-line question with it, and the searches run in the background. A request for a hotel on its own runs this skill as written, with no table and no question about the rest: the table appears once the stay is booked, with its row Booked and the offer to plan the rest, or earlier when the user asks for flights too.
<!-- trip-plan-flow-only:end -->

## Compare full stays across sources

<!-- non-cvm-only:start -->
<!-- google-hotels-beside-connectors-only:start -->
- Every lodging source is searched the same way: the connectors this session has for the stay run at once, the Google Hotels read starts in the same step, and the user sees the connectors' hotels as native cards as soon as they return, <!-- expedia-hotel-merge-off-only:start -->Expedia's as its own list and the other connectors' as one merged list<!-- expedia-hotel-merge-off-only:end --><!-- expedia-hotel-merge-only:start -->every connector's as one merged list<!-- expedia-hotel-merge-only:end -->, then one more list of what Google Hotels adds. [Hotel sources](references/sources.md) covers choosing the sources, the step that runs them, the cards and the follow-up, and [Google Hotels read](references/google-hotels-read.md) the read and the booking of a stay it found. Read them before searching, together with the docs of each connector you will run.
<!-- google-hotels-beside-connectors-only:end -->
<!-- google-hotels-beside-connectors-off-only:start -->
- Every lodging source is searched the same way: the connectors this session has for the stay run at once, and the user sees the connectors' hotels as native cards as soon as they return, <!-- expedia-hotel-merge-off-only:start -->Expedia's as its own list and the other connectors' as one merged list<!-- expedia-hotel-merge-off-only:end --><!-- expedia-hotel-merge-only:start -->every connector's as one merged list<!-- expedia-hotel-merge-only:end -->. Where no connector covers the stay, the Google Hotels read is the search and its hotels show as cards the same way. [Hotel sources](references/sources.md) covers choosing the sources, the step that runs them and the cards, and [Google Hotels read](references/google-hotels-read.md) the read and the booking of a stay it found. Read them before searching, together with the docs of each connector you will run.
<!-- google-hotels-beside-connectors-off-only:end -->

<!-- non-cvm-only:end -->
- Compare the property's own site with strong sellers such as Google Hotels, Booking.com and Expedia. Add a rental platform's site in a browser task when a kitchen, a group or a long stay makes one useful, and a site the user names when they ask for it.

- Choose sources for the destination. Local booking sites and regional chains often have stock the global sites lack.

- Rank by the full-stay total with mandatory taxes and fees, together with location and terms. Refundable, prepaid and pay-at-property rates are different offers, even at the same hotel.

- Show a few stays, each there for a reason, such as the lowest total, the best location or the best fit for the guest's preferences. When a slightly higher rate at the same property adds free cancellation, breakfast or a better room the guest would use, mention it in the reply with the difference and what it buys, weighed against the stay's total and what the guest has shown about price.

- Verify any amenity or access feature that decides the choice. A property description does not establish what a particular room includes, and hotel star class is separate from guest ratings.

## Book the chosen stay

- Book with the seller of the verified rate. [Hotel comparison](references/hotels.md) explains when to use native checkout and when to continue on the seller's website.

<!-- traveler-profiles-off-only:start -->
- When the user wants a brand's elite benefits or points on a stay, or turns an Expedia rate down because it carries no loyalty number, book it on the brand's own site through [browser booking](/opt/muse/assets/booking/references/browser-booking.md).
<!-- traveler-profiles-off-only:end -->
<!-- traveler-profiles-only:start -->
- When the user wants a brand's elite benefits or points on a stay, or turns an Expedia rate down because it carries no loyalty number, book it on the brand's own site through [browser booking](/opt/muse/assets/booking/references/browser-booking.md), with each saved guest referenced in the task text as the loyalty line says.
<!-- traveler-profiles-only:end -->
<!-- non-cvm-only:start -->

- A stay from a Google Hotels card books on the seller named on the card, in a browser task from the hotel's Google Hotels page, as [Google Hotels read](references/google-hotels-read.md) describes.
<!-- non-cvm-only:end -->

- Follow [checkout](/opt/muse/assets/booking/references/checkout.md) for the final refresh, worse terms, approval, an uncertain result and cancellation.

## Change or cancel a stay

- Change or cancel a stay only through its seller, as [checkout](/opt/muse/assets/booking/references/checkout.md) explains. Get the seller and confirmation number from the user or the confirmation email first.

- Use the seller's connector when it can make the change, or `browser.browse` on the seller's site when it can't. When the site blocks the cloud browser, as expedia.com often does, ask once whether to use the user's own browser if the browser status lists a device browser for this message, and start the task with `browser` set to `device`. When there is none or they'd rather not, give them the confirmation number and the seller's app or help center.

- When the seller can't move a booking to new dates, book the new stay first with its own approval, and cancel the old one only after the new booking is confirmed, with its own go-ahead.

## Available connectors

- [Link by Stripe](/opt/hatch/connectors/stripe-link/CONNECTOR.md) for paying a website checkout with a one-time card.

- [Gmail](/opt/hatch/connectors/gmail/CONNECTOR.md) for existing hotel confirmations and loyalty details.

- [Outlook Mail](/opt/hatch/connectors/outlook_mail/CONNECTOR.md) for existing hotel confirmations and loyalty details.

- [Places Search](/opt/hatch/connectors/places/CONNECTOR.md) for a property's exact location, coordinates and ratings.

- Use `muse.connector_search` to find other connectors and `muse.skill_search` to find related skills.

- If nothing here fits, look on the web for a maintained API or MCP server and set it up with [Custom Connectors and MCPs](/opt/muse/skills/custom-connector-setup/SKILL.md), or build a custom connector.

### When available

- These connectors depend on the user's channel or devices. `muse.connector_search` shows which ones this session has.

- [Expedia](/opt/hatch/connectors/expedia/CONNECTOR.md) for Expedia search, live room rates and native checkout of pay-now rates.

- [Agoda](/opt/hatch/connectors/agoda/CONNECTOR.md) for stays, prices and guest reviews, shown as hotel cards or list rows, with the booking made on Agoda's site.

- [ShopBack](/opt/hatch/connectors/shopback_mcp/CONNECTOR.md) for hotel prices from travel partners and the cashback each offer pays.

- [ALL Accor](/opt/hatch/connectors/accor/CONNECTOR.md) for Accor hotels, room rates and member prices, shown as hotel cards, with the booking made on ALL.com.

<!-- ghotels-fast-reader-only:start -->
- [Google Travel](/opt/hatch/connectors/google-travel/CONNECTOR.md) for an area's hotels on Google Hotels and what each site charges at one hotel.
<!-- ghotels-fast-reader-only:end -->

<!-- duffel-stays-only:start -->
- [Duffel](/opt/hatch/connectors/duffel/CONNECTOR.md) for hotel search, room rates and in-chat booking of pay-now and pay-at-hotel rates.
<!-- duffel-stays-only:end -->

## Websites

- Check rates with `browser.browse` on the property's own site and on sellers that no available connector covers. Carry the exact dates, rooms with their occupants and children's ages, the room type and the cancellation terms, and ask for the full total and payment timing.

- [Google Hotels](https://www.google.com/travel/hotels) compares sellers for the same property. [Booking.com](https://www.booking.com/) has wide coverage, especially in Europe.

- [Expedia](https://www.expedia.com/) adds packages and covers Expedia wherever the connector is unavailable. Expedia often blocks the cloud browser, so when the connector is available, use it for Expedia search, rates and native-checkout booking, follow its doc for rates that book only on Expedia's site, and handle changes as **Change or cancel a stay** describes.

- [Airbnb](https://www.airbnb.com/) and [Vrbo](https://www.vrbo.com/) list rentals, from apartments to whole houses.

- [Agoda](https://www.agoda.com/) and [Trip.com](https://www.trip.com/) are strong across Asia. In Japan, [Rakuten Travel](https://travel.rakuten.com/) and [Jalan](https://www.jalan.net/) add ryokan and local hotels. [Despegar](https://www.despegar.com.mx/) adds offers in Mexico and Latin America.

## Alternatives for better results

- Book a refundable rate and recheck the price before the cancellation deadline. Offer to watch it, and rebook only with the user's approval when it drops.

- Use member rates, loyalty benefits, points and free-night certificates the user has. Count breakfast, parking or flexibility as a benefit only when the traveler will use it.

- Compare door-to-door travel time and transport costs. A cheaper hotel far from what the user came for can cost more overall.

- For a long stay or a group, ask the hotel directly about a better rate or room block.
