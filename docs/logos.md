# The organisations' logos

[site/public/img/logos/](../site/public/img/logos) has a small square icon for 187 of the 197 organisations in [data/organisations.json](../data/organisations.json). The site puts one beside an organisation's name in lists and on its own page, and beside a link to its website, to show whose site it is.

**They aren't open.** Each is the symbol from the organisation's own logo, and belongs to the organisation. The MIT licence and the Open Database License don't cover them.

The first ten were taken from the organisations' own websites on 28 December 2026: [Cadw](https://cadw.gov.wales/), [Churches Conservation Trust](https://www.visitchurches.org.uk/), [Department for Communities](https://www.communities-ni.gov.uk/), [English Heritage](https://www.english-heritage.org.uk/), [Friends of Friendless Churches](https://friendsoffriendlesschurches.org.uk/), [Historic Environment Scotland](https://www.historicenvironment.scot/), [Historic Royal Palaces](https://www.hrp.org.uk/), [Landmark Trust](https://www.landmarktrust.org.uk/), [National Trust](https://www.nationaltrust.org.uk/) and [National Trust for Scotland](https://www.nts.org.uk/). The words beside the symbol were left out and the space around it made square. The symbols weren't redrawn. The Landmark Trust's logo is a square with its name in, so that is all there, with the letters cut out of it.

The other 177 were added on 30 December 2026. Each is the symbol from the organisation's logo, or the icon that its website gives to browsers. 47 of them came through Google's favicon service, because the website didn't answer us or had nothing larger.

- 44 are the organisation's own vector drawing, cut down to the symbol. Where the website only had it in white or black, it has the colour of the website's icon.
- 133 are traced by a program from a picture, because there was no vector drawing that we could use. A coat of arms has fewer colours and less detail than the real one. They are made to be seen at 20 to 28 pixels, so don't use them larger.

These 10 have no icon, because we found no symbol that is theirs and can be read when it is small: Avoncroft Museum, Gainsborough's House Society, Glasgow City Council, Italian Chapel Preservation Committee, Kensington and Chelsea Council, Scottish Storytelling Centre, Somerset House Trust, Spitalfields Historic Buildings Trust, Tamworth Borough Council and Whittington Castle Preservation Trust.

To add one, save it as `<id>.svg`, with the organisation's `id` from `data/organisations.json` and a square `viewBox`. Leave the space round it transparent. Add its `id` to [site/worker/logos.js](../site/worker/logos.js) too, in alphabetical order. A link without an icon is shown without one.
