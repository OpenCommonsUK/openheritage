# The organisations' logos

[site/public/img/logos/](../site/public/img/logos) has a small square icon for ten of the bodies in [data/organisations.json](../data/organisations.json). The map and the pages of places without a model put one beside a link to that body's website, to show whose site it is.

**They aren't open.** Each is the symbol from the organisation's own logo, and belongs to the organisation. The MIT licence and the Open Database License don't cover them.

They were taken from the organisations' own websites on 28 December 2026: [Cadw](https://cadw.gov.wales/), [Churches Conservation Trust](https://www.visitchurches.org.uk/), [Department for Communities](https://www.communities-ni.gov.uk/), [English Heritage](https://www.english-heritage.org.uk/), [Friends of Friendless Churches](https://friendsoffriendlesschurches.org.uk/), [Historic Environment Scotland](https://www.historicenvironment.scot/), [Historic Royal Palaces](https://www.hrp.org.uk/), [Landmark Trust](https://www.landmarktrust.org.uk/), [National Trust](https://www.nationaltrust.org.uk/) and [National Trust for Scotland](https://www.nts.org.uk/). The words beside the symbol were left out and the space around it made square. The symbols weren't redrawn. The Landmark Trust's logo is a square with its name in, so that is all there, with the letters cut out of it.

To add one, save it as `<id>.svg`, with the organisation's `id` from `data/organisations.json` and a square `viewBox`. Leave the background and any gaps transparent, because an icon can be on white or on blue. They are 18 pixels wide on the map, in their own colours on white and in white on blue. Add its `id` to `LOGOS` in [site/worker/pages.js](../site/worker/pages.js) too. A link without an icon is shown without one.
